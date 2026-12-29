# Production batches — P0 to P10

The eleven Notion phases are grouped into six delivery batches. A batch is complete only when its exit criteria and evidence pass; a Git push alone is not runtime proof.

| Batch | Phases | Delivery focus | Exit condition |
|---|---|---|---|
| B1 — Foundation | P0 | Standalone repository, Godot foundation, pinned Bridge, CI, art bible and technical spike | Project opens/runs; Web export and Bridge browser smoke test recorded |
| B2 — Playable space and player | P1 + P2 | Compact city route, school gate/campus/classroom greybox, player, camera, desktop and touch controls | Complete route traversable without blocking defects on desktop and touch |
| B3 — Interaction and chapter | P3 + P4 | Interactables, dialogue, NPC states, story flags and first-day sequence | Full first-day chapter finishable and replayable using approved story order |
| B4 — Hero characters | P5 | Rahul, Prakash, Prajjwal, Uday, guard and teacher models, UVs, rigs and animations | Required characters import correctly and pass key-pose/animation checks |
| B5 — Environment art and feel | P6 + P7 | Modern mid-poly campus, city, classroom and props; materials, audio, UI and transitions | No placeholder assets on release path; visual and interaction QA passed |
| B6 — Platform release | P8 + P9 + P10 | Bridge storage/analytics/lifecycle, performance, device QA, package and qualification | Save/reload, performance, QA self-check and current platform qualification pass |

## B1 — Foundation (P0)

### Work units

| Unit | Objective | Deliverable | Status |
|---|---|---|---|
| B1.01 | Establish project boundary and conventions | Root README, ignores, directory ownership | Implemented |
| B1.02 | Pin engine/rendering/Web baseline | Godot 4.8 project and Web preset | Implemented |
| B1.03 | Pin official platform SDK | Bridge v2.5.0 source dependency and licence | Implemented; clone setup required |
| B1.04 | Add foundation scene and service boundary | Boot renderer test and PlatformService | Implemented; runtime pending |
| B1.05 | Lock quality standard | Modern mid-poly art bible and asset acceptance checklist | Implemented |
| B1.06 | Add repeatable validation | Structural validator and GitHub Actions workflow | Implemented; CI pending |
| B1.07 | Complete real Web proof | Export template install, local browser and Playgama sandbox | Pending local/platform test |

### Batch acceptance

- [ ] Godot 4.8-stable Standard opens and imports the project without parse errors.
- [ ] The Bridge v2.5.0 submodule resolves at the pinned commit; plugin is enabled.
- [ ] Foundation scene runs with Compatibility renderer and displays Bridge status.
- [ ] Structural validation passes and CI headless import/boot passes.
- [ ] Matching 4.8 export templates are installed and Web export succeeds.
- [ ] Exact Web build loads in a browser over HTTP; Bridge initializes in platform context.
- [ ] The original RDS project, databases, Blender masters, GLBs and original test project remain untouched.

## Batch execution rules

- Work in sequence. Do not start a later batch while a blocking exit criterion remains open.
- Split implementation into focused 20-minute units. Each unit records objective, exact files/assets, visible result and evidence.
- Do not use the time box to justify unfinished or low-quality work; split further and finish each unit correctly.
- Record engine patch, device/browser, commit/build ID and results for manual tests.
- New assets are authored in this repository. Original RDS material remains read-only; copy first if an approved derivative is necessary.
- Art quality is required at creation time, not deferred to a later polish pass.