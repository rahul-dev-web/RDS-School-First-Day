# RDS School — First Day

A standalone, single-player third-person school-life chapter built for Playgama HTML5/WebGL.

> **Project boundary:** This repository is independent from the original RDS School Life Game. Original RDS Notion pages, Blender masters, GLBs, Godot projects and databases are read-only references. Do not copy over or edit originals.

## Current production status

**Batch 1 — P0 Foundation:** implementation scaffold prepared; automated validation is configured. Local Godot editor import, Web export and Playgama sandbox checks must be recorded from an actual machine/browser run before P0 is marked fully verified.

## Locked technical baseline

| Area | Baseline |
| --- | --- |
| Engine | Godot 4.8-stable |
| Script | GDScript |
| Renderer | Compatibility / WebGL 2 |
| Web build | Single-threaded Web export first |
| Platform SDK | Playgama Bridge for Godot 4, v2.5.0 (vendored and pinned) |
| 3D authoring | Blender 5.3.x |
| Interchange | glTF 2.0 / GLB |
| Visual target | Art-directed modern mid-poly 3D; not primitive low-poly |

Godot 4.9 is a development build at this baseline date; this project intentionally pins the supported 4.8 stable release rather than a dev build.

## Repository layout

- `godot/` — the independent Godot project, scenes, scripts and pinned Bridge add-on.
- `blender/` — new character, environment and prop source files.
- `exports/glb/` — validated game-ready GLB files.
- `exports/web/` — local Web exports (generated; not committed).
- `builds/playgama/` — QA-ready archives and release evidence.
- `references/` — approved copies/notes only; never original master files.
- `docs/` — production, art-direction, technical and batch documentation.
- `tools/` — repeatable validation helpers.

## Open the project

1. Install **Godot 4.8-stable Standard** and its matching export templates. Do not use the .NET build.
2. Clone this repository.
3. Open `godot/project.godot` in Godot Project Manager.
4. Let the editor complete the first import. In **Project → Project Settings → Plugins**, confirm **Bridge** is enabled.
5. Run the main scene (F6/F5). The current scene is a technical foundation check, not the first gameplay level.
6. Run `python tools/validate_project.py` from the repository root.

The Bridge add-on is pinned at `godot/addons/playgama_bridge/`. Its official MIT license and source attribution are retained with the vendored files.

## Web export

A Web preset is included at `godot/export_presets.cfg`. It points the custom HTML shell to:

`res://addons/playgama_bridge/template/index.html`

Install the matching Godot 4.8 export templates before exporting. Keep thread support disabled for the first platform proof. Export to `exports/web/index.html`, then test the exact generated build in a local HTTP server and the Playgama QA/sandbox flow. A successful editor launch is not evidence of a successful Web export.

## Visual quality standard

The target is **modern, art-directed mid-poly**: deliberate silhouettes, correct proportions, controlled bevels, clean topology, good UVs, restrained PBR materials, readable faces and a coherent Indian-school / Chhattisgarh-inspired palette. Do not replace finished art with primitive cubes or noisy flat-shaded geometry to save time. See [Art Direction](docs/ART_DIRECTION.md).

## Batch execution

All phases P0–P10 are divided into six verifiable production batches in [Batch Roadmap](docs/BATCH_ROADMAP.md). Work is executed one batch at a time. Each batch is split into focused 20-minute work units with a file-level outcome and evidence.

## Non-goals for the first chapter

No open-world city, multiplayer, full-school simulation, combat, complex backend or disruptive mid-chapter advertising. The first chapter remains a focused 5–8 minute first-day experience.

## License

Game-specific project content has no public reuse license assigned yet. The vendored Playgama Bridge add-on retains its own MIT license; see `godot/addons/playgama_bridge/LICENSE` and [Third-party notices](docs/THIRD_PARTY_NOTICES.md).
