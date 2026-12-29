# P0 technical foundation and smoke-test record

## Purpose

Prove the standalone project setup before production greybox or detailed art. Baseline: Godot 4.8-stable Standard, GDScript, Compatibility renderer / WebGL 2, single-threaded Web export first and official Playgama Bridge for Godot 4 v2.5.0.

## Implemented source foundation

- [x] Independent Godot project under godot/.
- [x] Godot 4.8 feature baseline and Compatibility renderer for desktop, mobile and Web.
- [x] Web export preset points to the official Bridge HTML shell; thread support is disabled.
- [x] Bridge is a project AutoLoad before PlatformService and its order is enforced by the validator.
- [x] Official Playgama Bridge v2.5.0 source bundled at the exact release commit; MIT licence retained.
- [x] Bridge enabled as an editor plugin.
- [x] Project-owned PlatformService wrapper checks platform, device, storage and analytics modules and dispatches the first game_ready platform message.
- [x] Foundation renderer scene displays a small material/geometry test rig and Bridge state.
- [x] Repository validator, desktop/mobile browser smoke harness and GitHub Actions pipeline configured.
- [x] Modern mid-poly art contract defined before environment production.

## Latest automated verification — PASS

GitHub Actions run: https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52588689018

- Structural job: passed. Required project files, Godot/renderer/Bridge pins, AutoLoad order, generated-output ignore rules and browser-test tooling validated.
- Godot job: passed on Godot 4.8.stable.official.6b1d9928d. The editor imported the project, the foundation scene started headlessly, and the actual Web export completed.
- Matching Godot 4.8 Web export templates were downloaded and SHA-256 verified before export.
- Playwright 1.66.1 + Chromium ran the exported build over localhost HTTP in two viewports: desktop 1280×720 and mobile viewport 390×844.
- Both browser profiles returned HTTP 200 for the page and the runtime files `index.js`, `playgama-bridge.js`, `index.wasm` and `index.pck`.
- Both profiles reported `bridge_initialized=true`, `bridge_engine=godot-4`, `web_feature=true` and `game_ready_dispatch=true`; both created a correctly sized canvas with WebGL 2.0 and had zero uncaught page errors.
- Screenshots were generated for both viewport profiles and the exact exported Web ZIP was uploaded with the CI artifact.
- The SDK bundle was compared against the official upstream v2.5.0 tree: all 76 bundled upstream text-file blob hashes matched.

## What the browser pass proves — and does not prove

The Chromium test proves that the exported Web runtime loads and renders, the official Bridge JavaScript SDK initializes, and the Godot-side PlatformService calls its `game_ready` adapter. The `game_ready_dispatch` marker is emitted after the Godot call returns; it is not a receipt from Playgama's production host. The test runs in a local standalone browser context, not inside Playgama's hosted environment.

## Remaining manual/platform proof

1. Open the project in Godot Editor on the target Dell Latitude 5490 and visually inspect the foundation scene, scale, overlay and Bridge status.
2. Test the exported ZIP in a real Chrome/Edge browser on the target laptop, then on a real Android phone. The CI mobile profile uses a mobile viewport and touch emulation; it is not a physical-device test.
3. Upload the exact ZIP to the Playgama Developer Cabinet and run the hosted QA Tool/preview. Confirm host initialization, `game_ready` lifecycle, orientation and no host-console errors.

## Evidence status

| Check | Evidence | Status |
|---|---|---|
| Repo structure and dependency | Git tree and Python validator | PASS |
| Godot import/parse and foundation startup | GitHub Actions headless editor/runtime log | PASS |
| Godot 4.8 Web export | Matching template checksum + export log | PASS |
| Desktop browser render and Bridge init | Chromium 1280×720, runtime assets HTTP 200, WebGL 2, zero page errors | PASS |
| Mobile viewport browser render and Bridge init | Chromium 390×844 with touch emulation, runtime assets HTTP 200, WebGL 2, zero page errors | PASS; physical device still pending |
| Godot `game_ready` adapter dispatch | Runtime log marker in both browser profiles | PASS; host receipt not yet proven |
| Target laptop visual review | Local Godot Editor/browser check | Pending |
| Real Android device | Physical browser check | Pending |
| Playgama-hosted initialization and QA | Exact ZIP in Developer Cabinet QA Tool | Pending |

P0 source implementation, automated import/boot, Web export and local Chromium smoke tests are delivered. Keep formal P0 open until target-device review and Playgama-hosted QA pass.