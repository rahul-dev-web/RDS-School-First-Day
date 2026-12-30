# Production batches — P0 to P10

The eleven Notion phases are grouped into six delivery batches. A batch is complete only when its exit criteria and evidence pass; a Git push alone is not runtime proof.

| Batch | Phases | Delivery focus | Exit condition |
|---|---|---|---|
| B1 — Foundation | P0 | Standalone repository, Godot foundation, official Bridge, CI, art bible and technical spike | Project imports/runs; Web export and desktop/mobile smoke tests; user-confirmed hosted QA and physical-device tests |
| B2 — Playable space and player | P1 + P2 | Compact city route, school gate/campus/classroom greybox, player, camera, desktop and touch controls | Complete route is traversable without blocking defects on desktop and touch |
| B3 — Interaction and chapter | P3 + P4 | Interactables, dialogue, NPC states, story flags and first-day chapter flow | Full first-day chapter finishable and replayable |
| B4 — Hero characters | P5 | Rahul, Prakash, Prajjwal, Uday, guard and teacher models, UVs, rigs and animation | Characters import correctly and pass key-pose/animation checks |
| B5 — Environment art and feel | P6 + P7 | Mid-poly campus, city, classroom, props, materials, audio, UI and transitions | No placeholder art on release path; visual and interaction QA passed |
| B6 — Platform release | P8 + P9 + P10 | Bridge storage/analytics/lifecycle, profiling, QA, package and qualification | Save/reload, performance, lifecycle, QA and current qualification requirements pass |

## B1 — Foundation (P0)

User confirmed on 30 Dec 2026 that the Playgama-hosted check and physical desktop/Android tests were completed successfully. This is a user-reported PASS; the latest independent CI evidence before Batch 2 is run #40.

## B2 — Playable space and player (in progress)

### B2.01 — Connected route + desktop locomotion

Implemented on main in [commit 9cd9df3](https://github.com/rahul-dev-web/RDS-School-First-Day/commit/9cd9df3603289248c65e849fa417dad5074b6d17). A connected city approach, school gate, courtyard, Block A corridor and Class 10-B shell are assembled from clearly temporary greybox geometry. A CharacterBody3D player supports keyboard movement, walk/jog, mouse camera look and a SpringArm third-person camera. The P0 Bridge status and Web game_ready dispatch markers are retained. CI run #42 is still pending at the time of this update.

### B2.02 — Touch controls

Added a mobile-only virtual joystick, independent right-side camera drag, and hold-to-run button. Desktop keyboard/mouse controls remain available; narrow web/mobile viewports and touch-capable devices display the touch UI. The joystick has a deadzone and radial clamp; the camera drag accumulates per-frame deltas; releasing a touch resets the relevant input state. The Web smoke harness now asserts that the touch layer is hidden in the desktop viewport and enabled in the mobile viewport. A source review also corrected the mobile HUD helper from the stale “TOUCH INPUT NEXT UNIT” placeholder to explicit movement, camera-swipe and run instructions. This is a copy/UI correction only; runtime validation remains pending because the latest GitHub Actions jobs are still queued. A second layout review found the mobile help and Bridge status labels sitting in the bottom touch-control area. They have now been moved into a compact top safe band; desktop positioning is unchanged. This is a source/UI correction awaiting the queued Godot and browser validation. A follow-up found that landscape phones (844×390) use the wide-screen branch even though touch controls are active. Another input review found that app/window backgrounding could leave a held joystick or jog state active if the platform skipped the individual touch-release callback. Touch state is now cleared on application focus loss, window focus loss and mobile app pause; the structural validator requires those reset paths. The HUD now keys placement and instructions off touch capability, and browser smoke adds a dedicated landscape profile with a runtime HUD-mode assertion.

| Unit | Objective | Status |
|---|---|---|
| B2.01 | Connected city-to-classroom greybox and desktop locomotion | Implemented; CI run #42 pending |
| B2.02 | Touch joystick, camera swipe and touch jog | Implemented; Web lifecycle and orientation smoke assertions added; CI pending |
| B2.03 | Route traversal, collision refinement, camera/aisle bounds | Next after CI passes |
| B2.04 | Route landmarks and scale/proportion review | Planned |

**Scope note:** Greybox primitives and the capsule player proxy are navigation/test geometry, not final mid-poly art. No player animation, bicycle control or final environment art is claimed in Batch 2 yet.

## 20-minute work-unit record

- B2.01 — connected route and keyboard/mouse player locomotion; commit 9cd9df3.
- B2.02 — mobile virtual joystick, right-side camera swipe, hold-to-run; current commit records source and awaits CI.
- Next: resolve all CI/parser/runtime failures before expanding the route or adding content.

## Batch execution rules

- Execute in order; do not mark a work unit verified until its CI/runtime evidence is green.
- Split implementation into focused 20-minute units. Record objective, exact files/assets, visible result and verification evidence.
- Never use the time limit to justify unfinished or lower-quality work.
- Record engine patch, device/browser, commit/build ID and result for manual tests.
- New assets remain in this spin-off repository; original RDS source files and masters are read-only.
- Modern mid-poly quality is required at asset creation time, not deferred to later polish.
