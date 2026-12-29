extends Node
## Project-owned boundary around the official Playgama Bridge autoload.
## Gameplay systems should depend on this service, not the SDK directly.

signal bridge_status_changed(available: bool, message: String)

const BRIDGE_VERSION := "2.5.0"
const REQUIRED_MODULES := ["platform", "device", "storage", "analytics"]

var bridge_available: bool = false
var status_message: String = "Bridge check has not run."
var _bridge: Node

func _ready() -> void:
    call_deferred("refresh_status")

func refresh_status() -> bool:
    _bridge = get_node_or_null("/root/Bridge")
    if _bridge == null:
        _set_status(false, "Enable the vendored Bridge plugin in Project Settings > Plugins.")
        return false
    var missing: Array[String] = []
    for module_name in REQUIRED_MODULES:
        if _bridge.get(module_name) == null:
            missing.append(module_name)
    if not missing.is_empty():
        _set_status(false, "Bridge modules missing: " + ", ".join(missing))
        return false
    _set_status(true, "Playgama Bridge v%s - core modules ready" % BRIDGE_VERSION)
    return true

func notify_game_ready() -> bool:
    if not bridge_available or not OS.has_feature("web"):
        return false
    var platform_module: Variant = _bridge.get("platform")
    if platform_module == null:
        return false
    platform_module.call("send_message", "game_ready")
    return true

func send_analytics_event(event_name: String, payload: Dictionary = {}) -> bool:
    if not bridge_available or event_name.strip_edges().is_empty():
        return false
    var analytics_module: Variant = _bridge.get("analytics")
    if analytics_module == null:
        return false
    analytics_module.call("send", event_name, payload)
    return true

func _set_status(available: bool, message: String) -> void:
    bridge_available = available
    status_message = message
    bridge_status_changed.emit(bridge_available, status_message)