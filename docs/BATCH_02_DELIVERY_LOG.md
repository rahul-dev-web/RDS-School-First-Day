# Batch 2 delivery log — RDS School First Day

## B2.01 — Connected greybox + desktop locomotion

Implemented on main: [commit 9cd9df3](https://github.com/rahul-dev-web/RDS-School-First-Day/commit/9cd9df3603289248c65e849fa417dad5074b6d17).

Route: compressed city approach → school entrance/gate → courtyard → covered Block A corridor → Class 10-B shell. Player: CharacterBody3D, capsule collision/proxy, SpringArm third-person camera, keyboard movement, walk/jog, camera-relative direction, mouse look, pitch clamp and Escape release. Bridge-ready and Web game_ready smoke markers retained.

## B2.02 — Mobile touch controls

**Status:** Implemented; automated validation pending.

**Files**
- godot/Scripts/UI/touch_controls.gd
- godot/Scripts/Player/player_controller.gd
- godot/Scripts/World/greybox_route.gd
- tools/validate_project.py
- docs/BATCH_ROADMAP.md

**Implemented**
- Mobile-only left virtual joystick with fixed base, radial movement, deadzone and clamp.
- Right-side independent camera swipe; touch deltas are consumed once per physics frame and passed through pitch limits.
- Hold-to-run touch control.
- Multiple touch IDs are tracked independently for movement, camera and jog, so two-finger movement/look is supported.
- All touch state resets on release. Desktop keyboard/mouse path remains separate.
- Touch layer is hidden/ignored on desktop-sized non-touch browser windows; touch-capable devices show controls.
- Existing P0 Bridge startup markers continue to run in the main scene.
- Added a runtime touch-enabled marker; Chromium smoke checks assert the desktop profile hides the touch HUD and the mobile profile enables it.

**Not claimed:** no successful CI/runtime/browser result yet; this source is awaiting Godot 4.8 validation. The player is still a capsule proxy and there is no final animation or bicycle control.

### B2.02 source-review follow-up — mobile HUD guidance

A review of the current mobile layout found that the compact HUD still said “TOUCH INPUT NEXT UNIT”, which was stale after touch controls had been implemented. The helper now reads “LEFT STICK MOVE · SWIPE LOOK · HOLD RUN”. This is a copy/UI correction; it does not change input handling or claim a runtime pass. GitHub Actions runs #42 and #43–#46 were still queued at the latest check, with both jobs in #46 queued and no steps started. Godot import, Web export and browser smoke remain unverified until CI runs.

**Next:** after green CI, B2.03 route traversal/collision refinement and camera/aisle bounds.


### B2.02 source-review follow-up — compact HUD layout collision

The 390×844 mobile layout placed the helper copy at the bottom edge, where it overlapped the joystick's “MOVE” caption and competed with touch targets. Moved the compact HUD title, help line and Bridge status into a three-line top safe band; desktop HUD placement remains unchanged. This is a layout-only correction and does not change touch-input behavior.

**File changed:** `godot/Scripts/World/greybox_route.gd`.

**Validation:** source-level layout review only. Godot import, headless boot, Web export and browser visual inspection remain pending because Actions runs #42–#47 are still queued with no steps started. No runtime PASS is claimed.
