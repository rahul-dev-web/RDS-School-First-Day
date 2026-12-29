# P0 technical foundation and smoke-test record

## Purpose

Prove the standalone project setup and technical path before production greybox or detailed art. Baseline: Godot 4.8-stable Standard, GDScript, Compatibility renderer / WebGL 2, single-threaded Web export first and Playgama Bridge for Godot 4 v2.5.0.

## Implemented source foundation

- [x] Independent Godot project under godot/.
- [x] Godot 4.8 feature baseline and Compatibility renderer for desktop, mobile and Web.
- [x] Web export preset points at the official Bridge HTML shell and keeps thread support disabled.
- [x] Official Playgama Bridge v2.5.0 pinned as a Git submodule at its release commit; MIT notice retained.
- [x] Bridge enabled as an editor plugin.
- [x] Project-owned PlatformService wrapper checks platform, device, storage and analytics modules.
- [x] Foundation renderer scene shows an intentionally small material/geometry test rig and Bridge state.
- [x] Repository validator and CI headless import/boot checks are configured.
- [x] Modern mid-poly art contract defined before asset production.

## Local verification still required

The implementation environment used to prepare this commit does not have the Godot executable or matching export templates. These runtime checks are therefore **not marked passed**.

1. Clone with submodules enabled, or run git submodule update --init --recursive after cloning.
2. Open godot/project.godot in Godot 4.8-stable Standard. Allow filesystem import to finish.
3. Confirm Project > Project Settings > Plugins shows Bridge enabled.
4. Run the main scene. Confirm the render samples appear and Bridge state is displayed. Check Output for parse/runtime errors.
5. Install export templates matching exactly 4.8-stable.
6. Confirm the Web preset uses res://addons/playgama_bridge/template/index.html and thread support is off.
7. Export to exports/web/index.html.
8. Serve exports/web over localhost HTTP (not file://); confirm the game starts.
9. Test the exact archive in the Playgama QA/sandbox context and inspect browser console/Bridge DevTools.

## Evidence status

| Check | Evidence | Status |
|---|---|---|
| Repo structure and pinned dependency | Git tree and Python validator | Source implemented |
| Godot import/parse | GitHub Actions headless editor log | CI pending |
| Foundation scene run | GitHub Actions headless boot log + local visual run | Pending |
| Web export | Export output from matching 4.8 templates | Local test required |
| Bridge browser initialization | Bridge state + browser console/DevTools | Platform test required |
| Playgama QA | Result for exact Web archive | Pending platform test |

Do not mark P0 fully verified until matching-template Web export and Bridge browser checks pass. A Git commit or static check is not runtime proof.