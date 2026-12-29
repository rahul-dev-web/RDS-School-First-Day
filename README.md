# RDS School — First Day

A standalone, single-player third-person school-life chapter built for Playgama HTML5/WebGL.

> **Project boundary:** This repository is independent from the original RDS School Life Game. Original RDS Notion pages, Blender masters, GLBs, Godot projects and databases are read-only references. Do not edit or overwrite originals.

## Current production status

**Batch 1 — P0 Foundation:** source foundation, official SDK pin, modern mid-poly art direction, structural validation, Godot 4.8 import/boot, actual Web export, and visible-scene Chromium desktop/mobile smoke tests have passed GitHub Actions. The Playgama loading overlay is correctly dismissed by the project-owned Web shell. Physical-device review and Playgama-hosted QA remain open.

## Locked technical baseline

| Area | Baseline |
| --- | --- |
| Engine | Godot 4.8-stable Standard |
| Script | GDScript |
| Renderer | Compatibility / WebGL 2 |
| Web build | Single-threaded Web export first |
| Platform SDK | Official Playgama Bridge for Godot 4, v2.5.0 source pinned |
| 3D authoring | Blender 5.3.x |
| Interchange | glTF 2.0 / GLB |
| Visual target | Art-directed modern mid-poly 3D; not primitive low-poly |

## Repository layout

- godot/ — independent Godot project, scenes, scripts and bundled official Bridge add-on.
- godot/Templates/ — project-owned Web export shell that completes the Bridge loading progress after scene startup.
- blender/ — new character, environment and prop sources.
- exports/glb/ — validated game-ready GLBs.
- exports/web/ — local Web exports (generated; not committed).
- builds/playgama/ — QA archives and release evidence.
- references/ — approved copies/notes only; original masters remain read-only.
- docs/ — production, art-direction, technical and batch documentation.
- tools/ — repeatable validation helpers.

## Open the project

1. Install Godot 4.8-stable Standard (not .NET).
2. Clone this repository normally; the official Bridge add-on source is already included under godot/addons/playgama_bridge/.
3. Open godot/project.godot in Godot Project Manager and let the first import finish.
4. In Project → Project Settings → Plugins, confirm Bridge is enabled.
5. Run the main scene (F5). It is a renderer/platform foundation check, not the first gameplay level.
6. Run python tools/validate_project.py from the repository root.

## Web export and browser proof

The Web preset is at godot/export_presets.cfg and uses the project-owned shell `res://Templates/playgama_web_shell.html`. That shell is based on the official Bridge v2.5.0 HTML shell, with one project-owned addition: after Engine.startGame resolves, it sends Bridge loading progress to 100% so the SDK's loading overlay is removed. The upstream Bridge source remains unchanged.

Godot 4.8-stable Web export and Chromium smoke tests passed in GitHub Actions at desktop 1280×720 and mobile viewport 390×844. Both tests confirm the visible P0 scene after `#loading-overlay` is removed, Bridge initialization, Godot-side `game_ready` dispatch, WebGL 2, HTTP 200 responses for runtime assets and no uncaught page errors. The boot scene uses responsive camera framing and a compact portrait status label.

These CI browser checks are not physical-device or Playgama-hosted QA. The mobile profile uses viewport/touch emulation; it is not a real Android phone test. The local browser's `game_ready` dispatch marker confirms the Godot adapter call, not a receipt from Playgama's production host. Test the exact ZIP on a real laptop/phone and in the Playgama Developer Cabinet QA Tool before release.

Latest fully green CI run: https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52592035705

QA artifact (exact Web ZIP + desktop/mobile screenshots; 7-day retention): https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52592035705/artifacts/18175395915 (artifact ID `18175395915`; expires 5 January 2027 at 19:03:46 UTC).

## Visual quality standard

The target is **modern, art-directed mid-poly**: deliberate silhouettes, correct proportions, controlled bevels, clean topology, good UVs, restrained PBR materials, readable faces and a coherent Indian-school / Chhattisgarh-inspired palette. Do not replace final art with primitive cubes or noisy flat-shaded geometry to save time. See docs/ART_DIRECTION.md.

## Batch execution

All phases P0–P10 are divided into six verifiable production batches in docs/BATCH_ROADMAP.md. Work is executed one batch at a time, split into focused 20-minute units with file-level outcomes and evidence.

## Non-goals for the first chapter

No open-world city, multiplayer, full-school simulation, combat, complex backend or disruptive mid-chapter advertising. The first chapter remains a focused 5–8 minute first-day experience.

## License

Game-specific project content has no public reuse licence assigned yet. The official Playgama Bridge dependency retains its MIT licence; see docs/THIRD_PARTY_NOTICES.md and godot/addons/playgama_bridge/LICENSE.