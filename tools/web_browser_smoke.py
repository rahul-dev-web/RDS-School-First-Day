#!/usr/bin/env python3
"""Real Chromium smoke test for the exported Godot Web build and Bridge startup."""
from __future__ import annotations
import argparse
import json
import threading
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from playwright.sync_api import sync_playwright, TimeoutError as PlaywrightTimeoutError

BRIDGE_HOOK = r'''
(() => {
  window.__rdsBridgeInitialized = false;
  window.__rdsBridgeMessages = [];
  window.__rdsBridgeInstrumentedInstances = 0;

  function instrumentPlatform(platform) {
    if (!platform || (typeof platform !== 'object' && typeof platform !== 'function')) return;
    if (platform.__rdsSmokeWrapped) return;
    const original = platform.sendMessage;
    if (typeof original !== 'function') return;
    try {
      Object.defineProperty(platform, '__rdsSmokeWrapped', { value: true, configurable: true });
      Object.defineProperty(platform, 'sendMessage', {
        configurable: true,
        writable: true,
        value: function(message, ...rest) {
          window.__rdsBridgeMessages.push(String(message));
          return original.call(this, message, ...rest);
        }
      });
      window.__rdsBridgeInstrumentedInstances += 1;
    } catch (error) {
      window.__rdsBridgeInstrumentationError = String(error);
    }
  }

  function instrumentBridge(value) {
    if (!value || typeof value.initialize !== 'function' || value.__rdsSmokeWrapped) return;
    Object.defineProperty(value, '__rdsSmokeWrapped', { value: true, configurable: true });
    const bridgePrototype = Object.getPrototypeOf(value);
    const descriptor = bridgePrototype && Object.getOwnPropertyDescriptor(bridgePrototype, 'platform');
    if (descriptor && typeof descriptor.get === 'function' && !descriptor.get.__rdsSmokeWrapped) {
      const originalGetter = descriptor.get;
      const wrappedGetter = function() {
        const platform = originalGetter.call(this);
        instrumentPlatform(platform);
        return platform;
      };
      Object.defineProperty(wrappedGetter, '__rdsSmokeWrapped', { value: true });
      Object.defineProperty(bridgePrototype, 'platform', {
        configurable: descriptor.configurable,
        enumerable: descriptor.enumerable,
        get: wrappedGetter,
        set: descriptor.set
      });
    }
    const initialize = value.initialize.bind(value);
    value.initialize = (...args) => initialize(...args).then((result) => {
      window.__rdsBridgeInitialized = true;
      instrumentPlatform(value.platform);
      return result;
    });
  }

  let bridgeInstance;
  Object.defineProperty(window, 'bridge', {
    configurable: true,
    get() { return bridgeInstance; },
    set(value) {
      bridgeInstance = value;
      instrumentBridge(value);
    },
  });
})();
'''

class QuietHandler(SimpleHTTPRequestHandler):
    def log_message(self, fmt: str, *args: object) -> None:
        pass

def run_profile(browser, base_url: str, name: str, viewport: dict, mobile: bool, artifacts: Path) -> dict:
    context = browser.new_context(
        viewport=viewport,
        device_scale_factor=1,
        is_mobile=mobile,
        has_touch=mobile,
        ignore_https_errors=True,
    )
    page = context.new_page()
    page.set_default_timeout(90_000)
    page.add_init_script(BRIDGE_HOOK)
    page_errors: list[str] = []
    console_messages: list[str] = []
    responses: dict[str, int] = {}
    page.on('pageerror', lambda error: page_errors.append(str(error)))
    page.on('console', lambda message: console_messages.append(f'{message.type}: {message.text}') if message.type in {'log', 'warning', 'error'} else None)
    page.on('response', lambda response: responses.__setitem__(Path(response.url.split('?')[0]).name, response.status) if Path(response.url.split('?')[0]).name in {'index.js', 'index.wasm', 'index.pck', 'playgama-bridge.js'} else None)
    try:
        response = page.goto(base_url, wait_until='domcontentloaded', timeout=60_000)
        if response is None or response.status >= 400:
            raise RuntimeError(f'{name}: HTML entry failed to load (status={getattr(response, "status", None)})')
        page.wait_for_function('window.__rdsBridgeInitialized === true', timeout=60_000)
        page.wait_for_function("""() => {
          const canvas = document.querySelector('#canvas');
          return !!canvas && canvas.width > 0 && canvas.height > 0;
        }""", timeout=90_000)
        try:
            page.wait_for_function("window.__rdsBridgeMessages.includes('game_ready')", timeout=15_000)
        except PlaywrightTimeoutError:
            diagnostic = page.evaluate("""() => {
              const platform = window.bridge && window.bridge.platform;
              return {
                bridgePresent: !!window.bridge,
                bridgeEngine: window.bridge && window.bridge.engine,
                bridgeInitialized: window.__rdsBridgeInitialized,
                bridgeKeys: window.bridge ? Object.keys(window.bridge) : [],
                bridgePrototypeKeys: window.bridge ? Object.getOwnPropertyNames(Object.getPrototypeOf(window.bridge)) : [],
                bridgePlatformDescriptor: window.bridge ? Object.getOwnPropertyDescriptor(Object.getPrototypeOf(window.bridge), 'platform') : null,
                platformType: typeof platform,
                platformKeys: platform ? Object.keys(platform) : [],
                platformPrototypeKeys: platform ? Object.getOwnPropertyNames(Object.getPrototypeOf(platform)) : [],
                sendMessageType: platform ? typeof platform.sendMessage : 'no platform',
                sendMessageOwnDescriptor: platform ? Object.getOwnPropertyDescriptor(platform, 'sendMessage') : null,
                sendMessagePrototypeDescriptor: platform ? Object.getOwnPropertyDescriptor(Object.getPrototypeOf(platform), 'sendMessage') : null,
                instrumentedInstances: window.__rdsBridgeInstrumentedInstances,
                instrumentationError: window.__rdsBridgeInstrumentationError || null,
                messagesObserved: window.__rdsBridgeMessages,
                pageTitle: document.title,
                bridgeLabel: document.body.innerText.slice(-300)
              };
            }""")
            diagnostic['godot_console_messages'] = [m for m in console_messages if 'P0_' in m or 'Godot' in m or 'ERROR' in m]
            print('P0_BRIDGE_DIAGNOSTIC=' + json.dumps(diagnostic, indent=2))
            raise RuntimeError('Browser reached the scene but did not observe the game_ready platform message')
        state = page.evaluate("""() => ({
          title: document.title,
          bridgeEngine: window.bridge && window.bridge.engine,
          bridgeReady: window.__rdsBridgeInitialized,
          bridgeMessages: window.__rdsBridgeMessages,
          canvas: {
            width: document.querySelector('#canvas').width,
            height: document.querySelector('#canvas').height,
            cssWidth: Math.round(document.querySelector('#canvas').getBoundingClientRect().width),
            cssHeight: Math.round(document.querySelector('#canvas').getBoundingClientRect().height)
          },
          webgl: (() => {
            const c = document.querySelector('#canvas');
            const gl = c.getContext('webgl2') || c.getContext('webgl');
            return gl ? gl.getParameter(gl.VERSION) : null;
          })()
        })""")
        if state['bridgeEngine'] != 'godot-4':
            raise RuntimeError(f'{name}: Bridge engine marker is not godot-4: {state["bridgeEngine"]!r}')
        if 'game_ready' not in state['bridgeMessages']:
            raise RuntimeError(f'{name}: Playgama game_ready message was not observed')
        if not state['canvas']['cssWidth'] or not state['canvas']['cssHeight']:
            raise RuntimeError(f'{name}: canvas has an empty CSS display rectangle')
        if page_errors:
            raise RuntimeError(f'{name}: uncaught browser errors: {page_errors}')
        screenshot = artifacts / f'p0-{name.lower().replace(" ", "-")}.png'
        page.screenshot(path=str(screenshot), full_page=True)
        return {
            'profile': name,
            'url_status': response.status,
            'bridge_initialized': state['bridgeReady'],
            'bridge_engine': state['bridgeEngine'],
            'messages': state['bridgeMessages'],
            'canvas': state['canvas'],
            'webgl': state['webgl'],
            'runtime_assets': responses,
            'page_errors': page_errors,
            'screenshot': str(screenshot),
            'result': 'PASS',
        }
    except Exception:
        try:
            artifacts.mkdir(parents=True, exist_ok=True)
            page.screenshot(path=str(artifacts / f'p0-{name.lower().replace(" ", "-")}-failure.png'), full_page=True)
        except Exception:
            pass
        raise
    finally:
        context.close()

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument('--directory', type=Path, required=True)
    parser.add_argument('--artifact-dir', type=Path, default=Path('artifacts/p0-browser'))
    args = parser.parse_args()
    web_dir = args.directory.resolve()
    if not (web_dir / 'index.html').is_file():
        raise SystemExit(f'Missing Web export entry: {web_dir / "index.html"}')
    if not (web_dir / 'index.wasm').is_file() or not (web_dir / 'index.pck').is_file():
        raise SystemExit('Web export is incomplete: index.wasm/index.pck missing')
    args.artifact_dir.mkdir(parents=True, exist_ok=True)
    handler = partial(QuietHandler, directory=str(web_dir))
    server = ThreadingHTTPServer(('127.0.0.1', 0), handler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    base_url = f'http://127.0.0.1:{server.server_address[1]}/'
    results = []
    try:
        with sync_playwright() as playwright:
            browser = playwright.chromium.launch(
                headless=True,
                args=[
                    '--enable-webgl',
                    '--ignore-gpu-blocklist',
                    '--use-gl=angle',
                    '--use-angle=swiftshader',
                    '--enable-unsafe-swiftshader',
                    '--disable-dev-shm-usage',
                ],
            )
            results.append(run_profile(browser, base_url, 'Desktop 1280x720', {'width': 1280, 'height': 720}, False, args.artifact_dir))
            results.append(run_profile(browser, base_url, 'Mobile 390x844', {'width': 390, 'height': 844}, True, args.artifact_dir))
            browser.close()
    finally:
        server.shutdown()
        server.server_close()
    print('P0 WEB BROWSER SMOKE: PASS')
    print(json.dumps(results, indent=2))
    return 0

if __name__ == '__main__':
    raise SystemExit(main())