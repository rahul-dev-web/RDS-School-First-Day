extends Node3D
## P0 renderer/platform smoke-test scene; not a gameplay level or greybox.

const COLOR_PINE := Color(0.19, 0.31, 0.29, 1.0)
const COLOR_CLAY := Color(0.70, 0.34, 0.26, 1.0)
const COLOR_SAND := Color(0.83, 0.75, 0.61, 1.0)
var _bridge_label: Label

func _ready() -> void:
    _build_environment()
    _build_renderer_rig()
    _build_camera()
    _build_overlay()
    PlatformService.bridge_status_changed.connect(_on_bridge_status_changed)
    var available: bool = PlatformService.refresh_status()
    _on_bridge_status_changed(available, PlatformService.status_message)
    var web_feature: bool = OS.has_feature("web")
    print("P0_WEB_FEATURE=", web_feature)
    if web_feature:
        var ready_dispatched: bool = PlatformService.notify_game_ready()
        print("P0_GAME_READY_DISPATCH=", ready_dispatched)
    else:
        print("P0_GAME_READY_SKIPPED_WEB_FEATURE_FALSE")

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.78, 0.82, 0.79, 1.0)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.96, 0.91, 0.81, 1.0)
    environment.ambient_light_energy = 0.82
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = environment
    add_child(world)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
    light.light_color = Color(1.0, 0.91, 0.78, 1.0)
    light.light_energy = 1.25
    light.shadow_enabled = false
    add_child(light)

func _build_renderer_rig() -> void:
    var floor_mesh := PlaneMesh.new()
    floor_mesh.size = Vector2(30.0, 30.0)
    _add_mesh(floor_mesh, Vector3(0.0, -0.58, 0.0), Color(0.74, 0.72, 0.65, 1.0))
    var plinth := CylinderMesh.new()
    plinth.top_radius = 2.7
    plinth.bottom_radius = 2.9
    plinth.height = 0.32
    plinth.radial_segments = 16
    _add_mesh(plinth, Vector3(0.0, -0.38, 0.0), COLOR_SAND)
    var centre := BoxMesh.new()
    centre.size = Vector3(1.55, 2.10, 1.55)
    _add_mesh(centre, Vector3(0.0, 0.82, 0.0), COLOR_PINE)
    var side := CylinderMesh.new()
    side.top_radius = 0.64
    side.bottom_radius = 0.72
    side.height = 1.45
    side.radial_segments = 12
    _add_mesh(side, Vector3(-2.0, 0.50, 0.0), COLOR_CLAY)
    var orb := SphereMesh.new()
    orb.radius = 0.82
    orb.height = 1.64
    orb.radial_segments = 16
    orb.rings = 8
    _add_mesh(orb, Vector3(2.0, 0.56, 0.0), Color(0.39, 0.53, 0.48, 1.0))

func _add_mesh(mesh: Mesh, mesh_position: Vector3, tint: Color) -> void:
    var instance := MeshInstance3D.new()
    instance.mesh = mesh
    instance.position = mesh_position
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.roughness = 0.78
    material.metallic = 0.0
    instance.material_override = material
    add_child(instance)

func _build_camera() -> void:
    var camera := Camera3D.new()
    camera.position = Vector3(7.2, 5.2, 9.5)
    camera.fov = 38.0
    camera.current = true
    add_child(camera)
    camera.look_at(Vector3(0.0, 0.55, 0.0), Vector3.UP)

func _build_overlay() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    layer.add_child(_make_label("RDS SCHOOL", Vector2(52, 42), Vector2(520, 48), 30, Color(0.10, 0.16, 0.16, 1)))
    layer.add_child(_make_label("FIRST DAY  /  TECHNICAL FOUNDATION", Vector2(54, 92), Vector2(660, 30), 15, Color(0.26, 0.32, 0.29, 1)))
    layer.add_child(_make_label("P0  -  COMPATIBILITY RENDERER TEST", Vector2(54, 128), Vector2(600, 28), 12, Color(0.43, 0.32, 0.26, 1)))
    _bridge_label = _make_label("PLAYGAMA BRIDGE  -  CHECKING...", Vector2(54, 646), Vector2(1000, 30), 14, Color(0.10, 0.16, 0.16, 1))
    layer.add_child(_bridge_label)
    layer.add_child(_make_label("FOUNDATION CHECK ONLY - GAMEPLAY GREYBOX IS A LATER BATCH", Vector2(54, 680), Vector2(1100, 24), 10, Color(0.31, 0.34, 0.32, 1)))

func _make_label(text_value: String, pos: Vector2, label_size: Vector2, font_size: int, tint: Color) -> Label:
    var label := Label.new()
    label.text = text_value
    label.position = pos
    label.size = label_size
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", tint)
    return label

func _on_bridge_status_changed(available: bool, message: String) -> void:
    if not is_instance_valid(_bridge_label):
        return
    _bridge_label.text = ("BRIDGE READY  -  " if available else "BRIDGE NOT READY  -  ") + message
    var tint := Color(0.15, 0.34, 0.26, 1.0) if available else Color(0.62, 0.25, 0.19, 1.0)
    _bridge_label.add_theme_color_override("font_color", tint)