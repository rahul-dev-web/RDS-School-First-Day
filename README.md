# RDS School — First Day

A standalone, single-player third-person school-life chapter built for Playgama HTML5/WebGL.

> **Project boundary:** This repository is independent from the original RDS School Life Game. Original RDS Notion pages, Blender masters, GLBs, Godot projects and databases are read-only references. Do not edit or overwrite originals.

## Current production status

**Batch 1 — P0 Foundation:** the independent source foundation, official SDK pin, modern mid-poly art direction, structural validation, Godot 4.8 headless import/boot, actual Web export and Chromium desktop/mobile browser smoke tests have passed GitHub Actions. Target-device review and Playgama-hosted QA remain open.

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

A Web preset is included at godot/export_presets.cfg and points at the official Bridge HTML shell: res://addons/playgama_bridge/template/index.html. Godot 4.8-stable Web export and automated Chromium smoke tests at 1280×720 and 390×844 passed in GitHub Actions. The tests confirm Bridge initialization and Godot-side `game_ready` dispatch, WebGL 2 canvas startup and no uncaught page errors.

These CI browser checks are not physical-device or Playgama-hosted QA. For a local build, install matching 4.8-stable export templates, export to exports/web/index.html and serve the folder over HTTP (not file://). Then test the exact ZIP on the target laptop, a real Android phone and Playgama's hosted QA Tool.

## Visual quality standard

The target is **modern, art-directed mid-poly**: deliberate silhouettes, correct proportions, controlled bevels, clean topology, good UVs, restrained PBR materials, readable faces and a coherent Indian-school / Chhattisgarh-inspired palette. Do not replace final art with primitive cubes or noisy flat-shaded geometry to save time. See docs/ART_DIRECTION.md.

## Batch execution

All phases P0–P10 are divided into six verifiable production batches in docs/BATCH_ROADMAP.md. Work is executed one batch at a time, split into focused 20-minute units with file-level outcomes and evidence.

## Non-goals for the first chapter

No open-world city, multiplayer, full-school simulation, combat, complex backend or disruptive mid-chapter advertising. The first chapter remains a focused 5–8 minute first-day experience.

## License

Game-specific project content has no public reuse licence assigned yet. The official Playgama Bridge dependency retains its MIT licence; see docs/THIRD_PARTY_NOTICES.md and godot/addons/playgama_bridge/LICENSE.