# Project structure and ownership

RDS-School-First-Day/

- .github/workflows/ — repository validation and CI.
- blender/characters/ — new character Blender sources.
- blender/environment/ — new environment Blender sources.
- blender/props/ — new props and furniture sources.
- builds/playgama/ — QA archives and release evidence.
- docs/ — production, art direction, technical and batch notes.
- exports/glb/ — validated game-ready GLBs.
- exports/web/ — generated Web output (ignored by Git).
- godot/addons/playgama_bridge/ — pinned official Bridge submodule.
- godot/Scenes/ — boot, world, character, UI and interactable scenes.
- godot/Scripts/ — project-owned gameplay and platform code.
- godot/Data/ — dialogue, chapter and character data.
- references/ — approved copies/notes only; originals remain read-only.
- tools/ — repeatable project validation helpers.

## Naming

- Root production folders use lower case; Godot resource folders use PascalCase by role.
- Scenes and scripts use snake_case.
- Assets use domain_asset_variant, e.g. school_gate_main.glb.
- Materials use MAT_family_variant; animations use ANIM_character_clip.

## Source of truth

This repository is the source of truth for the Playgama spin-off. Original RDS School Notion pages/databases, Blender masters, source GLBs and the original Godot test project are read-only references. All new spin-off work belongs here.