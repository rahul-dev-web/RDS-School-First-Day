# P0 technical foundation and smoke-test record

## Purpose

Prove the standalone project setup before production greybox or detailed art. Baseline: Godot 4.8-stable Standard, GDScript, Compatibility renderer / WebGL 2, single-threaded Web export first and official Playgama Bridge for Godot 4 v2.5.0.

## Implemented source foundation

- [x] Independent Godot project under godot/.
- [x] Godot 4.8 feature baseline and Compatibility renderer for desktop, mobile and Web.
- [x] Web export preset points to the official Bridge HTML shell; thread support is disabled.
- [x] Official Playgama Bridge v2.5.0 source bundled at the exact release commit, with MIT licence.
- [x] Bridge enabled as an editor plugin.
- [x] Project-owned PlatformService wrapper checks platform, device, storage and analytics modules.
- [x] Foundation renderer scene displays a small material/geometry test rig and Bridge state.
- [x] Repository validator and GitHub Actions headless import/boot checks configured.
- [x] Modern mid-poly art contract defined before environment production.

## Local verification still required

The code-authoring environment does not include the Godot executable or matching export templates. These runtime checks are not marked passed here.

1. Open godot/project.godot in Godot 4.8-stable Standard and let the import finish.
2. Confirm Project > Project Settings > Plugins shows Bridge enabled.
3. Run the main scene. Confirm render samples appear and Bridge state is displayed; inspect Output for errors.
4. Install export templates matching exactly 4.8-stable.
5. Confirm the Web shell path is res://addons/playgama_bridge/template/index.html and thread support is off.
6. Export to exports/web/index.html.
7. Serve the export over localhost HTTP (not file://) and confirm it starts.
8. Test the exact archive in Playgama QA/sandbox and inspect browser console / Bridge DevTools.

## Evidence status

| Check | Evidence | Status |
|---|---|---|
| Repo structure and dependency | Git tree and Python validator | Source implemented; CI pending |
| Godot import/parse | GitHub Actions headless editor log | CI pending |
| Foundation scene run | Headless CI + local visual run | CI pending; local visual pending |
| Web export | Matching 4.8 template export | Local test required |
| Bridge browser initialization | Bridge state + browser console | Platform test required |
| Playgama QA | Exact archive QA result | Pending platform test |

Do not mark P0 fully verified until matching-template Web export and Bridge browser checks pass. A Git commit or static check is not runtime proof.