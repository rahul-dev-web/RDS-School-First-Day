# P0 Acceptance Matrix — RDS School First Day

**Purpose:** Close the external P0 acceptance gates for the exact Godot Web archive before Batch 2 (P1 + P2) begins.

**Current implementation boundary:** The visible P0 scene is a technical renderer / Bridge test rig. It is not the gameplay greybox, player controller or finished art. Do not judge missing gameplay features as P0 regressions; record renderer, startup, loading, layout and platform-host behavior only.

## Build identity

| Field | Expected value |
|---|---|
| Repository | `rahul-dev-web/RDS-School-First-Day` |
| Branch | `main` |
| Latest verified CI | Run #40 — [52594587461](https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52594587461) |
| CI artifact | [rds-school-first-day-p0-browser-qa — 18175189796](https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52594587461/artifacts/18175189796) |
| Expected ZIP SHA-256 | `43f09b2655e57e5c1556b719a1eff947beaed345a39bd86a44ea9fb98e07aaba` |
| Archive root | `index.html` must be at the ZIP root, not inside an extra enclosing folder |
| Expected runtime files | `index.html`, `index.js`, `index.wasm`, `index.pck`, Bridge JS/config and remaining export resources |

**Archive identity is a hard check:** the Playgama dashboard upload is not yet independently verified against the SHA-256 above. Before sign-off, confirm the uploaded archive is this build (or re-upload the exact artifact if uncertain). Do not test an older ZIP and attribute its result to the latest CI run.

## Gate A — Playgama Developer Console / QA Tool

- [ ] The game draft exists in the Developer Console.
- [ ] The uploaded archive/build validation finishes successfully.
- [ ] The QA Tool opens the selected uploaded build.
- [ ] First launch reaches the actual game canvas; no permanent splash/loading overlay or blank screen.
- [ ] Playgama-hosted context initializes the official Bridge as the Godot 4 integration.
- [ ] The host-side ready/lifecycle acknowledgement is observable or explicitly reported by the QA Tool. A local browser `game_ready` dispatch alone does not satisfy this check.
- [ ] Mobile presentation uses the expected portrait-oriented layout and fits the viewport.
- [ ] Reopening/reloading the preview produces a clean start without a stuck loader or uncaught runtime error.
- [ ] Any console/network errors, failed assets, blocked requests or QA warnings are captured.
- [ ] Changes remain saved as a draft. Do not submit for review, qualification or publishing during this P0 pass.

**Evidence to record:** date/time, selected build/archive, QA Tool result/status, host Bridge/lifecycle evidence, desktop and mobile screenshots, and any console/network errors.

## Gate B — Physical desktop target

**Target:** Dell Latitude 5490, Windows 11, Chrome or Edge.

- [ ] Open the same Playgama QA Tool build that passed Gate A.
- [ ] Confirm the page reaches the canvas and the Bridge status is ready.
- [ ] Inspect at normal browser zoom; verify no clipped status/footer, blank canvas or permanent loader.
- [ ] Resize between windowed and maximized/fullscreen presentation; confirm canvas remains visible.
- [ ] Reload twice; confirm startup remains repeatable.
- [ ] Record browser version, viewport/resolution and any stutter, freeze, rendering defect or console error.

CI's Chromium desktop profile is not a substitute for this physical-device gate.

## Gate C — Physical Android target

**Target:** Vivo Y20G, Android 13, Chrome.

- [ ] Open the same Playgama QA Tool build in Chrome.
- [ ] Verify first load completes and the canvas is visible.
- [ ] Confirm portrait layout fits the usable display; no clipped status/footer or persistent loading overlay.
- [ ] Tap the visible game area and any available QA Tool interaction controls; confirm there is no browser freeze or blocked touch layer. Do not expect player movement: the current P0 scene is not gameplay yet.
- [ ] Reopen/reload the preview and check startup again.
- [ ] Rotate the device once and record actual orientation behavior; do not treat rotation as a pass unless it matches the expected Playgama/project configuration.
- [ ] Record Chrome version, device orientation, screenshots/video and any freeze, black screen, overflow or error.

CI's 390×844 touch-emulated viewport is not a physical Android test.

## Result record

For each gate, record:

| Field | Value |
|---|---|
| Test date/time (IST) | |
| Device / OS | |
| Browser + version | |
| Playgama archive/build identifier | |
| ZIP SHA-256 confirmed | Yes / No |
| Result | PASS / FAIL / BLOCKED |
| Evidence links / screenshots | |
| Error text / console details | |
| Follow-up required | |

## P0 closure rule

P0 closes only when Gates A, B and C all have recorded PASS results against the exact intended archive, and any blocking error has been fixed and re-tested. A green GitHub CI run, a successful archive upload, or a local Bridge dispatch does not independently close the hosted/device gates.

**Batch 2 remains blocked** until the P0 closure rule is met. This matrix is a test aid, not a substitute for performing the tests.
