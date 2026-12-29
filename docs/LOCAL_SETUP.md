# Local setup — Windows

## Required tools

- Godot 4.8-stable Standard (not .NET) and matching export templates.
- Git for Windows.
- Python 3.10+ for the repository validator.
- Blender 5.3.x for new art production; not required to run the P0 foundation scene.

## Clone and open

1. Clone https://github.com/rahul-dev-web/RDS-School-First-Day.git with submodules enabled: git clone --recurse-submodules https://github.com/rahul-dev-web/RDS-School-First-Day.git
2. If already cloned without submodules, run git submodule update --init --recursive from the repository root.
3. Open Godot Project Manager and import godot/project.godot.
4. Let the first filesystem scan/import finish.
5. Open Project > Project Settings > Plugins and confirm Bridge is enabled.
6. Press F5 to run the foundation scene. It is a renderer/SDK check, not the chapter greybox.

## Validate the repository

From PowerShell in the repository root run: python tools/validate_project.py

## Install Web export templates

1. In Godot choose Editor > Manage Export Templates.
2. Install templates matching Godot 4.8-stable exactly.
3. Open Project > Export and select Web.
4. Confirm Custom HTML Shell is res://addons/playgama_bridge/template/index.html.
5. Keep Thread Support disabled for the first platform proof.
6. Export; the preset targets exports/web/index.html.

If the Web preset is unavailable, confirm the Standard 4.8 templates were installed. Do not switch to a development build to work around a missing template.

## Browser smoke test

After export, start a local HTTP server from exports/web using: python -m http.server 8000

Open http://localhost:8000/ in Chrome or Edge. Do not open the generated build through file://. A localhost run alone does not prove Playgama platform SDK initialization; test the exact archive in the platform QA/sandbox too.

## Save hygiene

- Keep .godot caches and generated Web exports out of Git.
- Store new Blender sources in blender/characters, blender/environment or blender/props.
- Store validated GLBs under exports/glb.
- Never save or export over an original RDS asset.