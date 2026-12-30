extends CharacterBody3D
## P2 player locomotion core. The capsule is a temporary navigation proxy, not final character art.

@export var walk_speed: float = 4.2
@export var jog_speed: float = 6.4
@export var acceleration: float = 18.0
@export var braking: float = 22.0
@export var turn_speed: float = 11.0
@export var mouse_sensitivity: float = 0.0022

@onready var _camera_yaw: Node3D = $CameraYaw
@onready var _camera_pitch: Node3D = $CameraYaw/Pitch

var _camera_yaw_angle: float = 0.0

func _ready() -> void:
    _camera_yaw_angle = global_rotation.y
    _sync_camera_yaw()
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    _sync_camera_yaw()

    var input_vector := _read_movement_input()
    if input_vector.length_squared() > 1.0:
        input_vector = input_vector.normalized()

    var camera_basis: Basis = _camera_yaw.global_transform.basis
    var move_direction := camera_basis.x * input_vector.x + camera_basis.z * input_vector.y
    move_direction.y = 0.0
    move_direction = move_direction.normalized()

    var target_speed := jog_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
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
