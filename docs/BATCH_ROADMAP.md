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

User confirmed on 30 Dec 2026 that the Playgama-hosted check and physical desktop/Android tests were completed successfully. This is recorded as a user-reported PASS; screenshots/device details were not attached to the repository. Earlier GitHub run #40 remains the last independently recorded CI evidence.

| Unit | Objective | Deliverable | Status |
|---|---|---|---|
| B1.01 | Establish project boundary and conventions | README, ignores, directory ownership | Complete |
| B1.02 | Pin engine/rendering/Web baseline | Godot 4.8 project and Web preset | Complete |
| B1.03 | Pin official platform SDK | Bridge v2.5.0 source, upstream commit and MIT licence | Complete; 76/76 source hashes matched |
| B1.04 | Add foundation scene and service boundary | Renderer smoke test and PlatformService | Complete |
| B1.05 | Lock quality standard | Modern mid-poly art bible and asset checklist | Complete |
| B1.06 | Add repeatable validation | Structural validator and GitHub Actions | Complete |
| B1.07 | Complete real Web proof | Web export, visible desktop/mobile scene, Bridge dispatch | Complete in CI |
| B1.08 | External acceptance | Playgama QA Tool + Dell laptop + physical Android test | User-confirmed PASS, 30 Dec 2026 |

## B2 — Playable space and player (in progress)

### B2.01 — Connected route and player locomotion vertical slice

- Created a compact connected route: city approach, school entrance/gate, central-ground courtyard, covered Block A corridor and Class 10-B shell.
- Added a CharacterBody3D player with capsule collision/navigation proxy, third-person SpringArm camera, camera-relative walking, jog, turn-to-move, mouse look, camera pitch clamp and Escape-to-release behavior.
- Kept the greybox separate from the P0 foundation test scene and made the playable route the project main scene. The P0 Bridge readiness and game_ready markers are retained in the route scene.
- Geometry uses the project's shared art-direction palette and is clearly identified as greybox proxy geometry, not final mid-poly art.

| Unit | Objective | Deliverable | Status |
|---|---|---|---|
| B2.01 | Connected city-to-classroom greybox and desktop locomotion | Scenes/World/greybox_route.tscn, route builder, Player scene/controller | Implemented; awaiting CI runtime validation |
| B2.02 | Touch joystick, camera swipe and touch-safe mobile controls | Player input adapter + HUD | Next |
| B2.03 | Route traversal and collision refinement | Doors/aisles, wall avoidance, bounds and checkpoint positions | Planned |
| B2.04 | Full route landmarks and proportion review | Route scale, landmarks, campus/classroom spatial pass | Planned |

## Batch execution rules

- Execute in order; do not start a later batch while a blocking exit criterion from the current batch remains open.
- Split implementation into focused 20-minute work units. Each unit records objective, exact files/assets, visible result and evidence.
- Do not use the time limit to justify unfinished or low-quality work; split further and finish each unit properly.
- Record engine patch, device/browser, commit/build ID and result for manual tests.
- New assets are authored in this repository. Original RDS material remains read-only; copy first only when an approved derivative is required.
- Art quality is required at creation time, not deferred to a later polish pass.
