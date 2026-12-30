extends CharacterBody3D
## P2 player locomotion core. The capsule is a temporary navigation proxy, not final character art.

@export var walk_speed: float = 4.2
@export var jog_speed: float = 6.4
@export var acceleration: float = 18.0
@export var braking: float = 22.0
@export var turn_speed: float = 11.0
@export var mouse_sensitivity: float = 0.0022
@export var touch_sensitivity: float = 0.0042

@onready var _camera_yaw: Node3D = $CameraYaw
@onready var _camera_pitch: Node3D = $CameraYaw/Pitch

var _camera_yaw_angle: float = 0.0
var _touch_controls: Node

func _ready() -> void:
    _camera_yaw_angle = global_rotation.y
    _sync_camera_yaw()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func set_touch_controls(controls: Node) -> void:
    _touch_controls = controls

func _physics_process(delta: float) -> void:
    _consume_touch_camera_input()
    _sync_camera_yaw()

    var input_vector := _read_movement_input()
    if _touch_controls != null and is_instance_valid(_touch_controls):
        var touch_move: Vector2 = _touch_controls.call("get_move_vector")
        input_vector += touch_move
    if input_vector.length_squared() > 1.0:
        input_vector = input_vector.normalized()

    var camera_basis: Basis = _camera_yaw.global_transform.basis
    var move_direction := camera_basis.x * input_vector.x + camera_basis.z * input_vector.y
    move_direction.y = 0.0
    move_direction = move_direction.normalized()

    var jogging := Input.is_key_pressed(KEY_SHIFT)
    if _touch_controls != null and is_instance_valid(_touch_controls):
        jogging = jogging or bool(_touch_controls.call("is_jogging"))
    var target_speed := jog_speed if jogging else walk_speed
    var horizontal_rate := acceleration if move_direction.length_squared() > 0.0 else braking
    velocity.x = move_toward(velocity.x, move_direction.x * target_speed, horizontal_rate * delta)
    velocity.z = move_toward(velocity.z, move_direction.z * target_speed, horizontal_rate * delta)

    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)) * delta
    elif velocity.y < 0.0:
        velocity.y = 0.0

    if move_direction.length_squared() > 0.001:
        var target_yaw := atan2(-move_direction.x, -move_direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, minf(turn_speed * delta, 1.0))

    move_and_slide()

func _read_movement_input() -> Vector2:
    var input_vector := Vector2.ZERO
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        input_vector.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        input_vector.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        input_vector.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        input_vector.y += 1.0
    return input_vector

func _consume_touch_camera_input() -> void:
    if _touch_controls == null or not is_instance_valid(_touch_controls):
        return
    var look_delta: Vector2 = _touch_controls.call("consume_look_delta")
    if look_delta == Vector2.ZERO:
        return
    _camera_yaw_angle -= look_delta.x * touch_sensitivity
    _camera_pitch.rotation.x = clampf(
        _camera_pitch.rotation.x - look_delta.y * touch_sensitivity,
        deg_to_rad(-52.0),
        deg_to_rad(24.0)
    )

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _camera_yaw_angle -= event.relative.x * mouse_sensitivity
        _camera_pitch.rotation.x = clampf(
            _camera_pitch.rotation.x - event.relative.y * mouse_sensitivity,
            deg_to_rad(-52.0),
            deg_to_rad(24.0)
        )
        _sync_camera_yaw()

func _sync_camera_yaw() -> void:
    # Keep the camera heading independent from the character's turn-to-move rotation.
    _camera_yaw.global_rotation = Vector3(0.0, _camera_yaw_angle, 0.0)
