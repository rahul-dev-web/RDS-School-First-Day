# P0 technical foundation and smoke-test record

## Purpose

Prove the standalone project setup before production greybox or detailed art. Baseline: Godot 4.8-stable Standard, GDScript, Compatibility renderer / WebGL 2, single-threaded Web export first and official Playgama Bridge for Godot 4 v2.5.0.

## Implemented source foundation

- [x] Independent Godot 4.8 project using GDScript and Compatibility renderer.
- [x] Explicit Bridge AutoLoad before PlatformService; validator checks both presence and order.
- [x] Official Playgama Bridge v2.5.0 source bundled at exact upstream release commit; MIT licence retained.
- [x] All 76 bundled upstream Bridge text-file blob hashes match the official v2.5.0 source tree.
- [x] Project-owned PlatformService wrapper checks platform/device/storage/analytics and dispatches `game_ready`.
- [x] Project-owned custom Web shell completes Bridge loading progress to 100% after `Engine.startGame()` resolves. This removes the official SDK loading overlay without modifying vendored Bridge files.
- [x] Responsive P0 smoke scene: `Camera3D.KEEP_WIDTH` preserves portrait framing, and compact mobile title/status/footer text fits the 390×844 viewport.
- [x] Art-directed mid-poly quality contract, project structure, setup guide, six-batch roadmap and 20-minute work protocol.
- [x] Structural validator and CI coverage for Godot import, headless boot, Web export and browser evidence.

## Latest fully green automated run — PASS

GitHub Actions run: https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52591398295

- Structural validation: PASS.
- Godot 4.8 editor import, plugin initialization and headless scene startup: PASS.
- Matching Godot 4.8 no-thread export templates downloaded and SHA-256 verified: PASS.
- Actual Web export via the project-owned shell: PASS.
- Browser QA used Playwright 1.66.1 and runner Chromium over localhost HTTP. Both desktop and mobile viewport profiles completed successfully.
- Desktop 1280×720: HTML, `index.js`, `playgama-bridge.js`, `index.wasm` and `index.pck` returned HTTP 200; Bridge initialized as `godot-4`; Godot Web feature and `game_ready` adapter dispatch markers were true; WebGL 2 active; SDK `#loading-overlay` absent; visible canvas matched viewport; zero uncaught page errors.
- Mobile viewport 390×844 with touch emulation: the same startup/Bridge/WebGL/asset/error checks passed; SDK `#loading-overlay` absent; responsive camera and compact status/footer layout kept the smoke scene visible.
- Both final desktop and mobile screenshots were reviewed: the visible renderer rig, heading, Bridge status and footer are shown; no loading-logo overlay remained.
- Exact Web ZIP plus both screenshots uploaded as the GitHub Actions artifact. Artifact: `rds-school-first-day-p0-browser-qa`, ID `18174951127`, approximately 9.96 MB, 7-day retention.

## Scope of the browser proof

The local Chromium test verifies the exported Godot Web build, Bridge JavaScript initialization, the Godot-side `game_ready` adapter invocation, visible scene presentation after Bridge loader dismissal, viewport sizing, WebGL 2, runtime asset delivery and absence of uncaught browser errors. The `game_ready` marker is emitted after the Godot call returns; it is not proof that a Playgama production host received a lifecycle receipt. The mobile test is viewport/touch emulation, not a physical Android phone test.

## Remaining P0 gates

1. Open the project in Godot Editor on the target Dell Latitude 5490 and review the renderer scene and output on the actual hardware.
2. Run the exact exported ZIP in Chrome/Edge on the target laptop and on a physical Android phone; verify touch controls/browser behavior on-device.
3. Upload the exact ZIP to Playgama Developer Cabinet and run the hosted QA Tool/preview. Confirm host-side Bridge initialization, lifecycle receipt, orientation, inputs and no host-console errors.

## Evidence status

| Check | Evidence | Status |
|---|---|---|
| Repo structure and dependency pin | GitHub Actions structural validator | PASS |
| Godot import/parse and foundation startup | Godot 4.8 headless editor/runtime job | PASS |
| Godot 4.8 Web export | Template checksum + actual export log | PASS |
| Bridge loading overlay dismissal | Real Web build: `#loading-overlay` absent after startup | PASS |
| Desktop visual/browser smoke | Chromium 1280×720 screenshot, WebGL 2, assets HTTP 200, zero errors | PASS |
| Mobile viewport visual/browser smoke | Chromium 390×844 touch emulation, scene visible, responsive overlay, WebGL 2, zero errors | PASS; physical device pending |
| Godot `game_ready` adapter dispatch | Runtime marker in both browser profiles | PASS; host receipt unverified |
| Target laptop physical review | Local editor/browser test | Pending |
| Real Android device | Physical browser test | Pending |
| Playgama-hosted initialization and QA | Exact ZIP in Developer Cabinet QA Tool | Pending |

P0 source implementation, Godot import/boot, Web export, Bridge initialization, loader dismissal and visible desktop/mobile viewport browser smoke tests are delivered. Keep Batch 1 formally open until target-device and Playgama-hosted QA gates pass.