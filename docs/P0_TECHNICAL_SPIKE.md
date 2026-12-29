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

Latest GitHub Actions run: https://github.com/rahul-dev-web/RDS-School-First-Day/actions/runs/52557986161

- Structural job: passed. Required project files, Bridge version pin, SDK runtime and generated-output ignore rules validated.
- Godot job: passed on Godot 4.8.stable.official.6b1d9928d. The editor imported the project, the foundation scene started headlessly, and the Web export completed.
- Matching Godot 4.8 Web export templates were downloaded and SHA-256 verified before export.
- Export produced the Web runtime files: index.html (5,286 bytes), index.js (282,807 bytes), index.wasm (32,012,415 bytes), index.pck (82,992 bytes), official playgama-bridge.js (402,417 bytes), and related runtime assets.
- The SDK bundle was compared against the official upstream v2.5.0 tree: all 76 bundled upstream text-file blob hashes matched.

## Remaining manual/platform proof

The cloud CI runner can build the Web package, but it does not certify visual behavior in the user's target browser or Playgama-hosted runtime. These checks are not marked passed.

1. Run the foundation scene in Godot Editor on the target Dell laptop and visually inspect the renderer samples and Bridge status label.
2. Download/export the build from the CI runner or export locally with the matching Godot 4.8 templates.
3. Serve the exported folder over localhost HTTP (not file://) and confirm rendering, viewport scaling and browser startup.
4. Test the exact package in Playgama preview/QA and inspect browser console / Bridge DevTools for successful SDK initialization and platform lifecycle.

## Evidence status

| Check | Evidence | Status |
|---|---|---|
| Repo structure and dependency | Git tree and Python validator | PASS |
| Godot import/parse | GitHub Actions headless editor log | PASS |
| Foundation scene startup | GitHub Actions headless run | PASS; local visual review pending |
| Godot 4.8 Web export | Matching template checksum + export log | PASS |
| Browser rendering/input | Browser smoke test on target browser | Pending local test |
| Bridge browser initialization | Playgama preview console / Bridge DevTools | Platform test required |
| Playgama QA | Exact package QA result | Pending platform test |

P0 source implementation, automated import/boot and Web export are delivered. Keep the remaining visual/platform acceptance checks open until there is browser/Playgama evidence.