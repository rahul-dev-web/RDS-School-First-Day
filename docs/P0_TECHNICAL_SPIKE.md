# P0 technical foundation and smoke-test record

## Purpose

Prove the standalone project setup before production greybox or detailed art. Baseline: Godot 4.8-stable Standard, GDScript, Compatibility renderer / WebGL 2, single-threaded Web export first and official Playgama Bridge for Godot 4 v2.5.0.

## Implemented source foundation

- [x] Independent Godot project under godot/.
- [x] Godot 4.8 feature baseline and Compatibility renderer for desktop, mobile and Web.
- [x] Web export preset points to the official Bridge HTML shell; thread support is disabled.
- [x] Official Playgama Bridge v2.5.0 source bundled at the exact release commit; MIT licence retained.
- [x] Bridge enabled as an editor plugin.
- [x] Project-owned PlatformService wrapper checks platform, device, storage and analytics modules.
- [x] Foundation renderer scene displays a small material/geometry test rig and Bridge state.
- [x] Repository validator and GitHub Actions checks configured.
- [x] Modern mid-poly art contract defined before environment production.

## Automated verification — PASS

GitHub Actions run: https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52557048763

- Structural job: passed. Required project files, exact Bridge version, SDK runtime and generated-output ignore rules validated.
- Godot job: passed on Godot 4.8.stable.official.6b1d9928d. The editor imported the project, and the foundation scene started in headless mode.
- The SDK bundle was compared against the official upstream v2.5.0 tree: all 76 bundled upstream text-file blob hashes matched.

## Remaining manual/platform proof

The code-authoring environment does not have the export templates or a Playgama-hosted browser session. These checks are not marked passed.

1. Run the project in the Godot editor and visually inspect the renderer samples and Bridge status label.
2. Install export templates matching exactly Godot 4.8-stable.
3. Confirm the Web shell path is res://addons/playgama_bridge/template/index.html and thread support is off.
4. Export to exports/web/index.html.
5. Serve the export over localhost HTTP (not file://) and confirm it starts.
6. Test the exact archive in Playgama QA/sandbox and inspect browser console / Bridge DevTools.

## Evidence status

| Check | Evidence | Status |
|---|---|---|
| Repo structure and dependency | Git tree and Python validator | PASS |
| Godot import/parse | GitHub Actions headless editor log | PASS |
| Foundation scene startup | GitHub Actions headless run | PASS; local visual review pending |
| Web export | Matching 4.8 template export | Local test required |
| Bridge browser initialization | Platform browser console / Bridge DevTools | Platform test required |
| Playgama QA | Exact archive QA result | Pending platform test |

Do not mark P0 fully verified until matching-template Web export and Bridge browser checks pass. A Git commit or static check is not runtime proof.