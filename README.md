# RDS School — First Day

A standalone, single-player third-person school-life chapter built for Playgama HTML5/WebGL.

> **Project boundary:** This repository is independent from the original RDS School Life Game. Original RDS Notion pages, Blender masters, GLBs, Godot projects and databases are read-only references. Do not edit or overwrite originals.

## Current production status

**Batch 1 — P0 Foundation:** source foundation, dependency pin, art direction, repository validation and CI are implemented. Godot runtime, Web export and Playgama sandbox checks must still be evidenced on an actual runner/device before P0 is marked fully verified.

## Locked technical baseline

| Area | Baseline |
| --- | --- |
| Engine | Godot 4.8-stable Standard |
| Script | GDScript |
| Renderer | Compatibility / WebGL 2 |
| Web build | Single-threaded Web export first |
| Platform SDK | Official Playgama Bridge for Godot 4, v2.5.0 pinned commit |
| 3D authoring | Blender 5.3.x |
| Interchange | glTF 2.0 / GLB |
| Visual target | Art-directed modern mid-poly 3D; not primitive low-poly |

## Repository layout

- godot/ — independent Godot project, scenes, scripts and pinned Bridge submodule.
- blender/ — new character, environment and prop source files.
- exports/glb/ — validated game-ready GLBs.
- exports/web/ — generated Web exports (not committed).
- builds/playgama/ — QA archives and release evidence.
- references/ — approved reference copies/notes only; original masters remain read-only.
- docs/ — production, art-direction, technical and batch documentation.
- tools/ — repeatable validation helpers.

## Clone and open

1. Install Godot 4.8-stable Standard (not .NET).
2. Clone with the official SDK submodule: git clone --recurse-submodules https://github.com/rahul-dev-web/RDS-School-First-Day.git
3. If it was cloned without submodules, run git submodule update --init --recursive from the repository root.
4. Open godot/project.godot in Godot Project Manager and let the first import finish.
5. In Project → Project Settings → Plugins, confirm Bridge is enabled.
6. Run the main scene (F5). The current scene is a renderer/platform foundation check, not the first gameplay level.
7. Run python tools/validate_project.py from the repository root.

The Bridge dependency is pinned to upstream release v2.5.0, commit 6dd0eb2b031ec0b4886598e00b3063a919a8db5b, at godot/addons/playgama_bridge/. Its MIT licence remains in the submodule.

## Web export

A Web preset is included at godot/export_presets.cfg. It uses the official Bridge shell at res://addons/playgama_bridge/template/index.html.

Install matching Godot 4.8 export templates before exporting. Thread support is disabled for the first platform proof. Export to exports/web/index.html, serve the folder over local HTTP (not file://), and test the exact archive in Playgama QA/sandbox. A successful editor launch is not evidence of a successful Web export.

## Visual quality standard

The target is **modern, art-directed mid-poly**: deliberate silhouettes, correct proportions, controlled bevels, clean topology, good UVs, restrained PBR materials, readable faces and a coherent Indian-school / Chhattisgarh-inspired palette. Do not replace final art with primitive cubes or noisy flat-shaded geometry to save time. See docs/ART_DIRECTION.md.

## Batch execution

All phases P0–P10 are divided into six verifiable production batches in docs/BATCH_ROADMAP.md. Work is executed one batch at a time. Each batch is split into focused 20-minute work units with a file-level outcome and evidence.

## Non-goals for the first chapter

No open-world city, multiplayer, full-school simulation, combat, complex backend or disruptive mid-chapter advertising. The first chapter remains a focused 5–8 minute first-day experience.

## License

Game-specific project content has no public reuse licence assigned yet. The official Playgama Bridge dependency retains its MIT licence. See docs/THIRD_PARTY_NOTICES.md.