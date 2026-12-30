#!/usr/bin/env python3
"""Structural checks for the RDS School First Day foundation and B2 vertical slice."""
from __future__ import annotations
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / "godot"
EXPECTED_BRIDGE_COMMIT = "6dd0eb2b031ec0b4886598e00b3063a919a8db5b"
REQUIRED_FILES = [
    ROOT / "README.md", ROOT / "tools/web_browser_smoke.py", GODOT / "project.godot", GODOT / "export_presets.cfg",
    GODOT / "Scenes/Boot/boot.tscn", GODOT / "Scenes/World/greybox_route.tscn",
    GODOT / "Scenes/Characters/Player/player.tscn",
    GODOT / "Scripts/Boot/boot.gd", GODOT / "Scripts/World/greybox_route.gd",
    GODOT / "Scripts/Player/player_controller.gd", GODOT / "Scripts/UI/touch_controls.gd",
    GODOT / "Templates/playgama_web_shell.html",
    GODOT / "Scripts/Platform/bridge_service.gd",
    GODOT / "addons/playgama_bridge/plugin.cfg", GODOT / "addons/playgama_bridge/plugin.gd",
    GODOT / "addons/playgama_bridge/bridge.gd",
    GODOT / "addons/playgama_bridge/template/index.html",
    GODOT / "addons/playgama_bridge/template/playgama-bridge.js",
    GODOT / "addons/playgama_bridge/LICENSE", GODOT / "addons/playgama_bridge/SDK_VERSION.txt",
    ROOT / "docs/ART_DIRECTION.md", ROOT / "docs/BATCH_ROADMAP.md",
]
REQUIRED_DIRS = [ROOT / p for p in [
    "blender/characters", "blender/environment", "blender/props",
    "exports/glb", "exports/web", "builds/playgama", "references",
]]

def main() -> int:
    errors: list[str] = []
    for path in REQUIRED_FILES:
        if not path.is_file():
            errors.append(f"Missing required file: {path.relative_to(ROOT)}")
    for path in REQUIRED_DIRS:
        if not path.is_dir():
            errors.append(f"Missing required directory: {path.relative_to(ROOT)}")

    project_path = GODOT / "project.godot"
    if project_path.exists():
        project = project_path.read_text(encoding="utf-8")
        checks = {
            "Godot feature baseline must include 4.8": '"4.8"' in project,
            "Compatibility renderer must be selected": 'renderer/rendering_method="gl_compatibility"' in project,
            "Web renderer must use Compatibility": 'renderer/rendering_method.web="gl_compatibility"' in project,
            "Bridge editor plugin must be enabled": "res://addons/playgama_bridge/plugin.cfg" in project,
            "Bridge autoload must be explicitly registered": 'Bridge="*res://addons/playgama_bridge/bridge.gd"' in project,
            "PlatformService autoload must be registered": 'PlatformService="*res://Scripts/Platform/bridge_service.gd"' in project,
            "Bridge autoload must precede PlatformService": project.find('Bridge="*res://addons/playgama_bridge/bridge.gd"') < project.find('PlatformService="*res://Scripts/Platform/bridge_service.gd"'),
            "Playable greybox route must be the main scene": 'run/main_scene="res://Scenes/World/greybox_route.tscn"' in project,
        }
        for label, ok in checks.items():
            if not ok:
                errors.append(label)

    export_path = GODOT / "export_presets.cfg"
    if export_path.exists():
        export_cfg = export_path.read_text(encoding="utf-8")
        if 'platform="Web"' not in export_cfg:
            errors.append("Web export preset missing")
        if 'html/custom_html_shell="res://Templates/playgama_web_shell.html"' not in export_cfg:
            errors.append("Project-owned Bridge HTML shell is not selected")
        if "variant/thread_support=false" not in export_cfg:
            errors.append("Thread support must remain disabled for first platform proof")

    plugin_cfg = GODOT / "addons/playgama_bridge/plugin.cfg"
    if plugin_cfg.exists() and 'version="2.5.0"' not in plugin_cfg.read_text(encoding="utf-8"):
        errors.append("Bundled Playgama Bridge is not release v2.5.0")
    sdk_manifest = GODOT / "addons/playgama_bridge/SDK_VERSION.txt"
    if sdk_manifest.exists():
        pin_text = sdk_manifest.read_text(encoding="utf-8")
        if "Pinned release: v2.5.0" not in pin_text or EXPECTED_BRIDGE_COMMIT not in pin_text:
            errors.append("Playgama Bridge version/commit pin does not match the approved release")
    custom_shell = GODOT / "Templates/playgama_web_shell.html"
    if custom_shell.exists() and "bridge.setGameLoadingProgress(100)" not in custom_shell.read_text(encoding="utf-8"):
        errors.append("Custom Web shell must complete Bridge loading progress after Engine.startGame resolves")
    sdk_js = GODOT / "addons/playgama_bridge/template/playgama-bridge.js"
    if sdk_js.exists() and sdk_js.stat().st_size < 300_000:
        errors.append("Bridge JavaScript runtime appears incomplete")

    gitignore = ROOT / ".gitignore"
    if gitignore.exists():
        ignore = gitignore.read_text(encoding="utf-8")
        if "**/.godot/" not in ignore or "exports/web/*" not in ignore:
            errors.append("Generated Godot cache and Web export output must be ignored")

    for path in [
        GODOT / "project.godot",
        GODOT / "Scripts/Boot/boot.gd",
        GODOT / "Scripts/World/greybox_route.gd",
        GODOT / "Scripts/Player/player_controller.gd",
        GODOT / "Scripts/UI/touch_controls.gd",
        GODOT / "Scripts/Platform/bridge_service.gd",
    ]:
        if path.exists():
            source = path.read_text(encoding="utf-8")
            if "RDS_SCHOOL_CAMPUS_GODOT_TEST" in source or "RDS_SCHOOL_LIFE_GAME" in source:
                errors.append(f"Original-project absolute reference found in {path.relative_to(ROOT)}")

    smoke_path = ROOT / "tools/web_browser_smoke.py"
    if smoke_path.exists():
        smoke_source = smoke_path.read_text(encoding="utf-8")
        if "Mobile landscape 844x390" not in smoke_source:
            errors.append("Browser smoke must cover mobile landscape orientation")
        if "touchHudTopBand" not in smoke_source:
            errors.append("Browser smoke must assert touch HUD safe-band mode")
        if "document.dispatchEvent(new Event('visibilitychange'))" not in smoke_source:
            errors.append("Browser smoke must simulate a hidden-tab visibility event")
        if "webVisibilityReset" not in smoke_source:
            errors.append("Browser smoke must assert Web visibility reset execution")

    route_path = GODOT / "Scripts/World/greybox_route.gd"
    if route_path.exists():
        route_source = route_path.read_text(encoding="utf-8")
        if "P2_TOUCH_HUD_TOP_BAND=" not in route_source:
            errors.append("Route scene must expose the touch HUD orientation marker")

    touch_path = GODOT / "Scripts/UI/touch_controls.gd"
    if touch_path.exists():
        touch_source = touch_path.read_text(encoding="utf-8")
        if "_reset_touch_state()" not in touch_source:
            errors.append("Touch input must reset when the app or window loses focus")
        for notification in [
            "NOTIFICATION_APPLICATION_FOCUS_OUT",
            "NOTIFICATION_WM_WINDOW_FOCUS_OUT",
            "NOTIFICATION_APPLICATION_PAUSED",
        ]:
            if notification not in touch_source:
                errors.append(f"Touch input focus-loss reset is missing {notification}")
        if 'document.addEventListener("visibilitychange"' not in touch_source:
            errors.append("Web touch input must register a browser visibilitychange handler")
        if "_on_web_visibility_changed(_args: Array)" not in touch_source or "document.hidden" not in touch_source:
            errors.append("Web touch input must reset after a hidden-tab visibility event")
        if 'document.removeEventListener("visibilitychange"' not in touch_source:
            errors.append("Web touch input must remove its visibility listener when leaving the scene")

    if errors:
        print("PROJECT VALIDATION: FAILED")
        for error in errors:
            print(" - " + error)
        return 1

    print("PROJECT VALIDATION: PASSED")
    print(f" - {len(REQUIRED_FILES)} required files present")
    print(f" - {len(REQUIRED_DIRS)} owned production directories present")
    print(" - Godot 4.8 / Compatibility / Web shell / Bridge 2.5.0 verified")
    print(" - P1 route scene and P2 player/controller/touch input resources present")
    print(" - generated outputs ignored; original project paths absent from runtime code")
    print("NOTE: static validation does not replace Godot runtime or target-device QA")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
