extends Control
## Mobile-only virtual joystick, camera swipe zone and hold-to-jog control.
## Desktop keyboard/mouse input remains handled by PlayerController.

const JOYSTICK_RADIUS: float = 72.0
const JOYSTICK_DEADZONE: float = 0.10
const JOG_RADIUS: float = 43.0

var _touch_enabled: bool = false
var _joystick_touch_id: int = -1
var _camera_touch_id: int = -1
var _jog_touch_id: int = -1
var _move_vector: Vector2 = Vector2.ZERO
var _look_delta: Vector2 = Vector2.ZERO
var _jog_active: bool = false
# Retain the callback while the browser document holds its event listener.
var _web_visibility_callback: Variant = null

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    focus_mode = Control.FOCUS_NONE

    var viewport_size := get_viewport_rect().size
    var short_side := minf(viewport_size.x, viewport_size.y)
    # Browser mobile viewports are recognized by their compact short side.
    # Desktop windows keep keyboard/mouse and do not display the touch HUD.
    _touch_enabled = DisplayServer.is_touchscreen_available() or (
        OS.has_feature("web") and short_side <= 600.0
    )
    visible = _touch_enabled
    print("P2_TOUCH_CONTROLS_ENABLED=", _touch_enabled)
    mouse_filter = Control.MOUSE_FILTER_STOP if _touch_enabled else Control.MOUSE_FILTER_IGNORE
    queue_redraw()
    _register_web_visibility_handler()

func _register_web_visibility_handler() -> void:
    if not OS.has_feature("web"):
        return

    var document = JavaScriptBridge.get_interface("document")
    if document == null:
        push_warning("P2_WEB_VISIBILITY_HANDLER_UNAVAILABLE")
        return

    _web_visibility_callback = JavaScriptBridge.create_callback(_on_web_visibility_changed)
    document.addEventListener("visibilitychange", _web_visibility_callback)
    print("P2_WEB_VISIBILITY_HANDLER_REGISTERED=true")

func _on_web_visibility_changed(_args: Array) -> void:
    var document = JavaScriptBridge.get_interface("document")
    if document == null or not bool(document.hidden):
        return

    _reset_touch_state()
    print("P2_WEB_VISIBILITY_RESET=true")

func _exit_tree() -> void:
    if OS.has_feature("web") and _web_visibility_callback != null:
        var document = JavaScriptBridge.get_interface("document")
        if document != null:
            document.removeEventListener("visibilitychange", _web_visibility_callback)
    _web_visibility_callback = null

func get_move_vector() -> Vector2:
    return _move_vector

func consume_look_delta() -> Vector2:
    var result := _look_delta
    _look_delta = Vector2.ZERO
    return result

func is_jogging() -> bool:
    return _jog_active

func _joystick_centre() -> Vector2:
    var viewport_size := get_viewport_rect().size
    return Vector2(maxf(90.0, viewport_size.x * 0.22), viewport_size.y - 116.0)

func _jog_centre() -> Vector2:
    var viewport_size := get_viewport_rect().size
    return Vector2(viewport_size.x - 82.0, viewport_size.y - 116.0)

func _gui_input(event: InputEvent) -> void:
    if not _touch_enabled:
        return

    if event is InputEventScreenTouch:
        _handle_screen_touch(event)
    elif event is InputEventScreenDrag:
        _handle_screen_drag(event)

func _handle_screen_touch(event: InputEventScreenTouch) -> void:
    var touch_id := event.index
    var touch_position := event.position

    if event.pressed:
        if _jog_touch_id == -1 and touch_position.distance_to(_jog_centre()) <= JOG_RADIUS * 1.45:
            _jog_touch_id = touch_id
            _jog_active = true
            accept_event()
            queue_redraw()
            return

        var viewport_size := get_viewport_rect().size
        if (
            _joystick_touch_id == -1
            and touch_position.x <= viewport_size.x * 0.44
            and touch_position.y >= viewport_size.y * 0.48
        ):
            _joystick_touch_id = touch_id
            _update_joystick(touch_position)
            accept_event()
            return

        if (
            _camera_touch_id == -1
            and touch_position.x >= viewport_size.x * 0.45
            and touch_position.y >= viewport_size.y * 0.16
        ):
            _camera_touch_id = touch_id
            accept_event()
            return
    else:
        if touch_id == _joystick_touch_id:
            _joystick_touch_id = -1
            _move_vector = Vector2.ZERO
            accept_event()
            queue_redraw()
        elif touch_id == _camera_touch_id:
            _camera_touch_id = -1
            accept_event()
        elif touch_id == _jog_touch_id:
            _jog_touch_id = -1
            _jog_active = false
            accept_event()
            queue_redraw()

func _handle_screen_drag(event: InputEventScreenDrag) -> void:
    if event.index == _joystick_touch_id:
        _update_joystick(event.position)
        accept_event()
    elif event.index == _camera_touch_id:
        # The player consumes this accumulated delta once per physics frame.
        _look_delta += event.relative
        accept_event()
    elif event.index == _jog_touch_id:
        # Keep jog held only while the finger remains over the run button.
        _jog_active = event.position.distance_to(_jog_centre()) <= JOG_RADIUS * 1.65
        accept_event()
        queue_redraw()

func _update_joystick(touch_position: Vector2) -> void:
    var offset := touch_position - _joystick_centre()
    var normalized_offset := offset / JOYSTICK_RADIUS
    var magnitude := normalized_offset.length()

    if magnitude <= JOYSTICK_DEADZONE:
        _move_vector = Vector2.ZERO
    else:
        var strength := clampf(
            (minf(magnitude, 1.0) - JOYSTICK_DEADZONE) / (1.0 - JOYSTICK_DEADZONE),
            0.0,
            1.0
        )
        _move_vector = normalized_offset.normalized() * strength

    queue_redraw()

func _notification(what: int) -> void:
    if what == NOTIFICATION_RESIZED:
        queue_redraw()
        if _joystick_touch_id == -1:
            _move_vector = Vector2.ZERO
        _look_delta = Vector2.ZERO
    elif (
        what == NOTIFICATION_APPLICATION_FOCUS_OUT
        or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT
        or what == NOTIFICATION_APPLICATION_PAUSED
    ):
        # A backgrounded page/app may not deliver individual touch-release events.
        _reset_touch_state()

func _reset_touch_state() -> void:
    _joystick_touch_id = -1
    _camera_touch_id = -1
    _jog_touch_id = -1
    _move_vector = Vector2.ZERO
    _look_delta = Vector2.ZERO
    _jog_active = false
    queue_redraw()

func _draw() -> void:
    if not _touch_enabled:
        return

    var joystick_centre := _joystick_centre()
    var jog_centre := _jog_centre()
    var base_color := Color(0.08, 0.14, 0.13, 0.25)
    var outline_color := Color(0.92, 0.88, 0.79, 0.72)
    var knob_color := Color(0.19, 0.31, 0.29, 0.82)
    var font := get_theme_default_font()

    draw_circle(joystick_centre, JOYSTICK_RADIUS, base_color)
    draw_arc(joystick_centre, JOYSTICK_RADIUS, 0.0, TAU, 48, outline_color, 2.5, true)
    draw_circle(joystick_centre, 25.0, Color(0.92, 0.88, 0.79, 0.18))
    draw_circle(joystick_centre + _move_vector * JOYSTICK_RADIUS, 23.0, knob_color)

    draw_circle(jog_centre, JOG_RADIUS, Color(0.70, 0.34, 0.26, 0.34 if _jog_active else 0.22))
    draw_arc(jog_centre, JOG_RADIUS, 0.0, TAU, 40, outline_color, 2.5, true)

    if font:
        draw_string(
            font,
            jog_centre + Vector2(-14.0, 5.0),
            "RUN",
            HORIZONTAL_ALIGNMENT_LEFT,
            -1.0,
            13,
            Color(0.97, 0.94, 0.86, 0.95)
        )
        draw_string(
            font,
            joystick_centre + Vector2(-16.0, JOYSTICK_RADIUS + 20.0),
            "MOVE",
            HORIZONTAL_ALIGNMENT_LEFT,
            -1.0,
            11,
            Color(0.95, 0.92, 0.84, 0.85)
        )
