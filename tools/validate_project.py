#!/usr/bin/env python3
"""Structural checks for the RDS School First Day P0 foundation."""
from __future__ import annotations
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GODOT = ROOT / "godot"
EXPECTED_BRIDGE_COMMIT = "6dd0eb2b031ec0b4886598e00b3063a919a8db5b"
REQUIRED_FILES = [
    ROOT / "README.md", GODOT / "project.godot", GODOT / "export_presets.cfg",
    GODOT / "Scenes/Boot/boot.tscn", GODOT / "Scripts/Boot/boot.gd",
    GODOT / "Scripts/Platform/bridge_service.gd",
    GODOT / "addons/playgama_bridge/plugin.cfg", GODOT / "addons/playgama_bridge/plugin.gd",
    GODOT / "addons/playgama_bridge/bridge.gd",
    GODOT / "addons/playgama_bridge/template/index.html",
    GODOT / "addons/playgama_bridge/template/playgama-bridge.js",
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
            "Godot version must be pinned to 4.8": '"4.8"' in project,
            "Compatibility renderer must be selected": 'renderer/rendering_method="gl_compatibility"' in project,
            "Web renderer must be Compatibility": 'renderer/rendering_method.web="gl_compatibility"' in project,
            "Bridge editor plugin must be enabled": "res://addons/playgama_bridge/plugin.cfg" in project,
            "PlatformService autoload must be registered": 'PlatformService="*res://Scripts/Platform/bridge_service.gd"' in project,
            "Foundation boot scene must be main scene": 'run/main_scene="res://Scenes/Boot/boot.tscn"' in project,
        }
        for label, ok in checks.items():
            if not ok: errors.append(label)
    export_path = GODOT / "export_presets.cfg"
    if export_path.exists():
        export_cfg = export_path.read_text(encoding="utf-8")
        if 'platform="Web"' not in export_cfg: errors.append("Web export preset missing")
        if 'html/custom_html_shell="res://addons/playgama_bridge/template/index.html"' not in export_cfg:
            errors.append("Official Bridge HTML shell is not selected")
        if "variant/thread_support=false" not in export_cfg:
            errors.append("Thread support must remain disabled for first platform proof")
    plugin_cfg = GODOT / "addons/playgama_bridge/plugin.cfg"
    if plugin_cfg.exists() and 'version="2.5.0"' not in plugin_cfg.read_text(encoding="utf-8"):
        errors.append("Bridge submodule is not the pinned v2.5.0 release")
    submodule_dir = GODOT / "addons/playgama_bridge"
    if submodule_dir.exists():
        pin = subprocess.run(["git", "-C", str(submodule_dir), "rev-parse", "HEAD"], capture_output=True, text=True, check=False)
        if pin.returncode != 0 or pin.stdout.strip() != EXPECTED_BRIDGE_COMMIT:
            errors.append("Playgama Bridge submodule is not checked out at the exact pinned commit")
    sdk_js = GODOT / "addons/playgama_bridge/template/playgama-bridge.js"
    if sdk_js.exists() and sdk_js.stat().st_size < 300_000:
        errors.append("Bridge JavaScript runtime appears incomplete")
    gitmodules = ROOT / ".gitmodules"
    if not gitmodules.exists() or "godot/addons/playgama_bridge" not in gitmodules.read_text(encoding="utf-8"):
        errors.append("Pinned Playgama Bridge submodule is not configured")
    gitignore = ROOT / ".gitignore"
    if gitignore.exists():
        ignore = gitignore.read_text(encoding="utf-8")
        if "**/.godot/" not in ignore or "exports/web/*" not in ignore:
            errors.append("Generated cache and Web export output must be ignored")
    for path in [project_path, GODOT / "Scripts/Boot/boot.gd", GODOT / "Scripts/Platform/bridge_service.gd"]:
        if path.exists():
            text = path.read_text(encoding="utf-8")
            if "RDS_SCHOOL_CAMPUS_GODOT_TEST" in text or "RDS_SCHOOL_LIFE_GAME" in text:
                errors.append(f"Original-project absolute reference found in {path.relative_to(ROOT)}")
    if errors:
        print("P0 VALIDATION: FAILED")
        for error in errors: print(" - " + error)
        return 1
    print("P0 VALIDATION: PASSED")
    print(f" - {len(REQUIRED_FILES)} required files present")
    print(f" - {len(REQUIRED_DIRS)} owned production directories present")
    print(" - Godot 4.8 / Compatibility / Web shell / Bridge 2.5.0 pins verified")
    print(" - generated outputs ignored; original project paths absent from runtime code")
    print("NOTE: static validation does not replace Web export or Playgama sandbox QA")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())