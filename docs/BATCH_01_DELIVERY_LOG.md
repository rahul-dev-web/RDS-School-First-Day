# Batch 1 delivery log — P0 Foundation

## Source delivered

- Independent Godot 4.8-stable Standard project, GDScript configuration, Compatibility renderer and Web export preset.
- Bridge AutoLoad is explicitly first, followed by PlatformService; the validator checks this order.
- Foundation smoke-test scene, warm material palette and project-owned PlatformService boundary.
- Official Playgama Bridge for Godot 4 v2.5.0 source bundled at the expected Godot add-on path. Exact source commit: 6dd0eb2b031ec0b4886598e00b3063a919a8db5b.
- All 76 upstream Bridge text-file blob hashes match the official v2.5.0 source tree. The upstream MIT licence is retained.
- Production folder layout, setup instructions, six-batch roadmap, art bible, technical spike record, structural validator, Chromium browser QA harness and GitHub Actions workflow.
- Modern mid-poly acceptance rules and initial geometry/texture budgets are set before detailed asset production.

## Latest automated result

GitHub Actions run 52588689018 completed successfully: https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52588689018
- Structural validation: PASS.
- Godot 4.8 editor import/plugin initialization: PASS.
- Foundation scene headless startup: PASS.
- Matching Godot 4.8 Web templates downloaded with checksum verification: PASS.
- Actual Web export using the Web preset: PASS.
- Chromium Desktop 1280×720: page, JS, Bridge JS, WASM and PCK returned HTTP 200; Bridge initialized; Godot Web feature true; `game_ready` dispatch marker true; WebGL 2; zero uncaught page errors: PASS.
- Chromium Mobile viewport 390×844 with touch emulation: same checks passed: PASS.
- Two screenshots and exact Web ZIP uploaded in artifact `rds-school-first-day-p0-browser-qa` (7-day retention).
- Official Bridge v2.5.0 source pin: 76/76 upstream text-file hashes matched.

## Not yet closed

- Visual inspection of the foundation scene on the target Dell laptop.
- Physical-device browser verification on a real Android phone. The CI mobile test is viewport/touch emulation, not a physical device.
- Playgama-hosted preview/QA of the exact ZIP, including platform-side Bridge initialization and lifecycle receipt.

These are explicit target-device/platform acceptance checks, not future visual polish. Do not claim Playgama-hosted QA passed on the basis of local Chromium CI.

## Next batch

Batch 2 groups P1 + P2: scale-correct first-day route greybox, player controller, third-person camera, collision and desktop/touch controls. Batch 2 begins after the remaining P0 target-device and Playgama-hosted checks are recorded.