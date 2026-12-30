# Batch 2 delivery log — RDS School First Day

## Work unit B2.01 — Connected greybox + player locomotion

**Status:** Implemented; automated Godot/Web validation pending.

**Objective:** Replace the P0-only main scene with the first connected route and a controllable third-person player, while preserving the P0 Bridge lifecycle smoke markers.

**Files changed**
- godot/Scenes/World/greybox_route.tscn
- godot/Scripts/World/greybox_route.gd
- godot/Scenes/Characters/Player/player.tscn
- godot/Scripts/Player/player_controller.gd
- godot/project.godot
- tools/validate_project.py
- docs/BATCH_ROADMAP.md

**Implemented**
- Continuous greybox route from a compressed city approach through school gate, courtyard, covered corridor and Class 10-B shell.
- Player CharacterBody3D with capsule collision and a clearly temporary navigation proxy.
- Camera-relative WASD/arrow movement, walk/jog speeds, acceleration/braking, gravity, turn-to-move, mouse look, pitch limits and Escape-to-release.
- Third-person camera uses a SpringArm3D for wall collision.
- Shared palette/material cache for greybox pieces; static collision on walkable geometry and blocking structures.
- Main scene switched to the connected greybox route; the original P0 renderer-only boot scene remains available at Scenes/Boot/boot.tscn.
- Bridge status refresh and web game_ready dispatch marker preserved so current smoke tests continue to observe project startup.

**Not claimed**
- This is greybox proxy geometry, not the approved final mid-poly models.
- Mobile touch movement/camera controls are not implemented in this unit.
- No route, collision or movement runtime claim is made until the Godot 4.8 CI import/boot/export/browser tests return green.

**Next unit:** B2.02 — implement mobile virtual joystick and right-side touch camera swipe, then test both desktop and touch input paths.
