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


### B2.02 source-review follow-up — mobile landscape HUD mode

A responsive-layout gap remained in landscape orientation: an 844×390 touch viewport was classified as non-compact by width, so the help and Bridge labels could fall back to the bottom control zone and display keyboard/mouse instructions while touch controls were active. The HUD now detects touch UI independently of compact sizing, keeps touch instructions and Bridge status in the top safe band for both portrait and landscape, and preserves the desktop layout for non-touch profiles.

**Files changed**
- `godot/Scripts/World/greybox_route.gd` — derive a shared touch-HUD mode from touchscreen availability or the Web short-side threshold; emit a runtime mode marker.
- `tools/web_browser_smoke.py` — add an 844×390 mobile-landscape profile and assert the touch HUD safe-band marker for both mobile orientations.
- `tools/validate_project.py` — require the landscape profile and safe-band assertion so the check cannot silently disappear.
- `docs/BATCH_ROADMAP.md` — record the additional orientation coverage.

**Validation status:** source-level review and exact test-harness assertions added. GitHub Actions runs #42–#48 remain queued with no runner assigned; Godot parsing, Web export and Chromium execution have not yet run. No runtime PASS is claimed.


### B2.02 source-review follow-up — clear held touch state on focus loss

A lifecycle edge case remained in the touch controller: when a browser window/app is backgrounded while a finger is holding the virtual joystick or jog button, the platform may not deliver the corresponding screen-touch release callback. That could leave movement or jog state stuck after returning to the game.

**Correction**
- Added one `_reset_touch_state()` path that clears all tracked touch IDs, movement vector, camera delta and jog state.
- Invoke it on `NOTIFICATION_APPLICATION_FOCUS_OUT`, `NOTIFICATION_WM_WINDOW_FOCUS_OUT` and `NOTIFICATION_APPLICATION_PAUSED`.
- Keep the existing resize behavior unchanged.
- Extended the structural validator to require the reset method and all three lifecycle notifications.

**Files changed**
- `godot/Scripts/UI/touch_controls.gd`
- `tools/validate_project.py`
- `docs/BATCH_ROADMAP.md`
- `docs/BATCH_02_DELIVERY_LOG.md`

**Validation:** source-level review and structural guard added. Godot parsing/runtime and browser focus-loss simulation have not run because Actions runs #42–#49 remain queued; no runtime PASS is claimed.


### B2.02 source-review follow-up — Web tab visibility recovery

A platform-specific review found that the existing Node focus notifications cover desktop/mobile lifecycle paths, while this game's primary target is a browser export. Added an explicit browser-native recovery path rather than relying solely on Node focus notifications.

**Correction**
- On Web export, retain a Godot JavaScriptBridge callback and register it on `document.visibilitychange`.
- When `document.hidden` becomes true, call the shared `_reset_touch_state()` method and emit `P2_WEB_VISIBILITY_RESET=true`.
- Remove the DOM listener in `_exit_tree()` so a scene reload cannot leave a stale callback attached.
- Extend Chromium smoke to wait for handler registration, simulate a hidden document, dispatch `visibilitychange`, and require the GDScript reset marker in desktop, portrait and landscape profiles.
- Extend the structural validator to require the Web event hook, listener cleanup and browser simulation.

**Files changed**
- `godot/Scripts/UI/touch_controls.gd`
- `tools/web_browser_smoke.py`
- `tools/validate_project.py`
- `docs/BATCH_ROADMAP.md`
- `docs/BATCH_02_DELIVERY_LOG.md`

**Validation:** implementation is checked by GitHub read-back and exact smoke/validator assertions. GitHub runner assignment remains pending; Godot parsing and Chromium execution have not yet run, so no runtime PASS is claimed.
