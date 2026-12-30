#!/usr/bin/env python3
"""Real Chromium smoke test for the exported Godot Web build and Bridge startup."""
from __future__ import annotations
import argparse
import json
import os
import shutil
import threading
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from playwright.sync_api import sync_playwright, TimeoutError as PlaywrightTimeoutError

BRIDGE_HOOK = r'''
(() => {
  window.__rdsBridgeInitialized = false;
  window.__rdsWebFeature = false;
  window.__rdsGameReadyDispatch = false;
  window.__rdsTouchControlsEnabled = null;
  window.__rdsTouchHudTopBand = null;
  window.__rdsWebVisibilityHandlerRegistered = false;
  window.__rdsWebVisibilityReset = false;
  window.__rdsGodotLogs = [];

  for (const method of ['log', 'info', 'debug']) {
    const original = console[method].bind(console);
    console[method] = (...args) => {
      const line = args.map(value => {
        try { return typeof value === 'string' ? value : JSON.stringify(value); }
        catch (_) { return String(value); }
      }).join(' ');
      if (line.includes('P0_WEB_FEATURE=true')) window.__rdsWebFeature = true;
      if (line.includes('P0_GAME_READY_DISPATCH=true')) window.__rdsGameReadyDispatch = true;
      if (line.includes('P2_TOUCH_CONTROLS_ENABLED=true')) window.__rdsTouchControlsEnabled = true;
      if (line.includes('P2_TOUCH_CONTROLS_ENABLED=false')) window.__rdsTouchControlsEnabled = false;
      if (line.includes('P2_TOUCH_HUD_TOP_BAND=true')) window.__rdsTouchHudTopBand = true;
      if (line.includes('P2_TOUCH_HUD_TOP_BAND=false')) window.__rdsTouchHudTopBand = false;
      if (line.includes('P2_WEB_VISIBILITY_HANDLER_REGISTERED=true')) window.__rdsWebVisibilityHandlerRegistered = true;
      if (line.includes('P2_WEB_VISIBILITY_RESET=true')) window.__rdsWebVisibilityReset = true;
      if (line.includes('P0_') || line.includes('P2_')) window.__rdsGodotLogs.push(line);
      return original(...args);
    };
  }

  let bridgeInstance;
  Object.defineProperty(window, 'bridge', {
    configurable: true,
    get() { return bridgeInstance; },
    set(value) {
      bridgeInstance = value;
      if (!value || typeof value.initialize !== 'function' || value.__rdsSmokeWrapped) return;
      Object.defineProperty(value, '__rdsSmokeWrapped', { value: true, configurable: true });
      const initialize = value.initialize.bind(value);
      value.initialize = (...args) => initialize(...args).then((result) => {
        window.__rdsBridgeInitialized = true;
        return result;
      });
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
        page.wait_for_function("window.__rdsGameReadyDispatch === true", timeout=30_000)
        page.wait_for_function("window.__rdsTouchControlsEnabled !== null", timeout=30_000)
        page.wait_for_function("window.__rdsTouchHudTopBand !== null", timeout=30_000)
        page.wait_for_function("window.__rdsWebVisibilityHandlerRegistered === true", timeout=30_000)
        # Simulate a hidden browser tab and require the retained GDScript callback to reset touch state.
        page.evaluate("""() => {
          Object.defineProperty(document, 'hidden', { configurable: true, get: () => true });
          document.dispatchEvent(new Event('visibilitychange'));
        }""")
        page.wait_for_function("window.__rdsWebVisibilityReset === true", timeout=10_000)
        # Wait for the SDK-owned loading overlay to finish its hide animation.
        page.wait_for_function("document.getElementById('loading-overlay') === null", timeout=15_000)

        state = page.evaluate("""() => ({
          title: document.title,
          bridgeEngine: window.bridge && window.bridge.engine,
          bridgeReady: window.__rdsBridgeInitialized,
          webFeature: window.__rdsWebFeature,
          gameReadyDispatch: window.__rdsGameReadyDispatch,
          touchControlsEnabled: window.__rdsTouchControlsEnabled,
          touchHudTopBand: window.__rdsTouchHudTopBand,
          webVisibilityHandlerRegistered: window.__rdsWebVisibilityHandlerRegistered,
          webVisibilityReset: window.__rdsWebVisibilityReset,
          godotLogs: window.__rdsGodotLogs,
          bridgeLoadingOverlayPresent: !!document.getElementById('loading-overlay'),
          htmlStatus: (() => {
            const node = document.getElementById('status');
            if (!node) return null;
            const style = getComputedStyle(node);
            const splash = document.getElementById('status-splash');
            return {
              visibility: style.visibility,
              display: style.display,
              opacity: style.opacity,
              zIndex: style.zIndex,
              splashSrc: splash ? splash.currentSrc || splash.src : null,
              text: node.innerText
            };
          })(),
          visibleImages: Array.from(document.images).map(img => ({
            src: img.currentSrc || img.src,
            visible: !!(img.offsetWidth || img.offsetHeight || img.getClientRects().length)
          })),
          bodyChildren: Array.from(document.body.children).map(node => ({
            tag: node.tagName,
            id: node.id,
            className: typeof node.className === 'string' ? node.className : '',
            visibility: getComputedStyle(node).visibility,
            display: getComputedStyle(node).display
          })),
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
        if not state['webFeature']:
            raise RuntimeError(f'{name}: Godot Web feature tag was not active')
        if not state['gameReadyDispatch']:
            raise RuntimeError(f'{name}: Godot did not confirm game_ready dispatch')
        if state['touchControlsEnabled'] is not mobile:
            touch_state = state['touchControlsEnabled']
            raise RuntimeError(f"{name}: touch controls enabled={touch_state}, expected {mobile}")
        if state['touchHudTopBand'] is not mobile:
            hud_state = state['touchHudTopBand']
            raise RuntimeError(f"{name}: touch HUD top-band={hud_state}, expected {mobile}")
        if not state['webVisibilityHandlerRegistered']:
            raise RuntimeError(f'{name}: browser visibility handler was not registered')
        if not state['webVisibilityReset']:
            raise RuntimeError(f'{name}: hidden-tab event did not clear touch state')
        if state['bridgeLoadingOverlayPresent']:
            raise RuntimeError(f'{name}: Bridge loading overlay remained after Godot startup completed')
        if not state['canvas']['cssWidth'] or not state['canvas']['cssHeight']:
            raise RuntimeError(f'{name}: canvas has an empty CSS display rectangle')
        if page_errors:
            raise RuntimeError(f'{name}: uncaught browser errors: {page_errors}')
        page.wait_for_timeout(450)
        screenshot = artifacts / f'p0-{name.lower().replace(" ", "-")}.png'
        page.screenshot(path=str(screenshot), full_page=True)
        return {
            'profile': name,
            'url_status': response.status,
            'bridge_initialized': state['bridgeReady'],
            'bridge_engine': state['bridgeEngine'],
            'web_feature': state['webFeature'],
            'game_ready_dispatch': state['gameReadyDispatch'],
            'touch_controls_enabled': state['touchControlsEnabled'],
            'touch_hud_top_band': state['touchHudTopBand'],
            'web_visibility_handler_registered': state['webVisibilityHandlerRegistered'],
            'web_visibility_reset': state['webVisibilityReset'],
            'godot_logs': state['godotLogs'],
            'bridge_loading_overlay_present': state['bridgeLoadingOverlayPresent'],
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
            chromium_executable = (
                os.environ.get('P0_CHROMIUM_EXECUTABLE')
                or shutil.which('chromium')
                or shutil.which('chromium-browser')
            )
            if not chromium_executable:
                raise RuntimeError('System Chromium was not found on the GitHub Actions runner')
            browser = playwright.chromium.launch(
                headless=True,
                executable_path=chromium_executable,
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
            results.append(run_profile(browser, base_url, 'Mobile portrait 390x844', {'width': 390, 'height': 844}, True, args.artifact_dir))
            results.append(run_profile(browser, base_url, 'Mobile landscape 844x390', {'width': 844, 'height': 390}, True, args.artifact_dir))
            browser.close()
    finally:
        server.shutdown()
        server.server_close()
    print('P0 WEB BROWSER SMOKE: PASS')
    print(json.dumps(results, indent=2))
    return 0

if __name__ == '__main__':
    raise SystemExit(main())