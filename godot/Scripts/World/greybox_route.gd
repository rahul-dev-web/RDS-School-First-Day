extends Node3D
## P1 connected route greybox + P2 player integration test scene.
## All primitive geometry in this scene is temporary blockout, never final game art.

const PLAYER_SCENE: PackedScene = preload("res://Scenes/Characters/Player/player.tscn")
const TOUCH_CONTROLS_SCRIPT: Script = preload("res://Scripts/UI/touch_controls.gd")

const PALETTE: Dictionary = {
    "asphalt": Color(0.20, 0.23, 0.23, 1.0),
    "concrete": Color(0.70, 0.68, 0.61, 1.0),
    "ivory": Color(0.86, 0.82, 0.73, 1.0),
    "pine": Color(0.19, 0.31, 0.29, 1.0),
    "clay": Color(0.70, 0.34, 0.26, 1.0),
    "sand": Color(0.79, 0.69, 0.53, 1.0),
    "leaf": Color(0.36, 0.48, 0.37, 1.0),
    "graphite": Color(0.20, 0.24, 0.24, 1.0),
    "marking": Color(0.90, 0.83, 0.64, 1.0)
}

var _materials: Dictionary = {}
var _bridge_label: Label

func _ready() -> void:
    _build_environment()
    _build_city_approach()
    _build_school_entrance()
    _build_campus_courtyard()
    _build_covered_corridor()
    _build_classroom_shell()

    var player: CharacterBody3D = PLAYER_SCENE.instantiate()
    player.position = Vector3(0.0, 0.08, 27.0)
    add_child(player)

    _build_hud()
    _build_touch_controls(player)
    PlatformService.bridge_status_changed.connect(_on_bridge_status_changed)
    var bridge_available: bool = PlatformService.refresh_status()
    _on_bridge_status_changed(bridge_available, PlatformService.status_message)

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
    environment.background_color = Color(0.66, 0.74, 0.75, 1.0)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.92, 0.89, 0.81, 1.0)
    environment.ambient_light_energy = 0.92
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = environment
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
    sun.light_color = Color(1.0, 0.91, 0.79, 1.0)
    sun.light_energy = 1.2
    sun.shadow_enabled = false
    add_child(sun)

func _build_city_approach() -> void:
    # A compressed road segment stands in for the longer bicycle route.
    _add_box("CityRoad", Vector3(16.0, 0.55, 24.0), Vector3(0.0, -0.28, 18.0), "asphalt")
    _add_box("LeftFootpath", Vector3(2.0, 0.25, 24.0), Vector3(-9.0, -0.13, 18.0), "concrete")
    _add_box("RightFootpath", Vector3(2.0, 0.25, 24.0), Vector3(9.0, -0.13, 18.0), "concrete")

    for marker_index in range(5):
        var marker_z := 27.0 - float(marker_index) * 4.6
        _add_box(
            "RoadCentreMarking_%02d" % marker_index,
            Vector3(0.16, 0.035, 2.0),
            Vector3(0.0, 0.012, marker_z),
            "marking",
            false
        )

    # Simplified facades establish the approach without loading interiors.
    _add_box("MarketFacadeLeft", Vector3(3.6, 4.4, 7.0), Vector3(-12.0, 2.2, 16.5), "ivory")
    _add_box("MarketFacadeRight", Vector3(3.6, 4.0, 6.0), Vector3(12.0, 2.0, 22.0), "sand")
    _add_box("MarketAccentLeft", Vector3(3.7, 0.65, 0.3), Vector3(-12.0, 2.7, 12.9), "clay")
    _add_box("MarketAccentRight", Vector3(3.7, 0.65, 0.3), Vector3(12.0, 2.45, 18.8), "pine")

func _build_school_entrance() -> void:
    # The 4.6 m pedestrian/vehicle opening is deliberately wider than the player capsule.
    _add_box("BoundaryWallLeft", Vector3(9.0, 3.0, 0.62), Vector3(-6.8, 1.5, 6.0), "ivory")
    _add_box("BoundaryWallRight", Vector3(9.0, 3.0, 0.62), Vector3(6.8, 1.5, 6.0), "ivory")
    _add_box("GatePierLeft", Vector3(0.62, 3.5, 0.9), Vector3(-2.28, 1.75, 6.0), "clay")
    _add_box("GatePierRight", Vector3(0.62, 3.5, 0.9), Vector3(2.28, 1.75, 6.0), "clay")
    _add_box("GateHeader", Vector3(4.0, 0.42, 0.9), Vector3(0.0, 3.52, 6.0), "pine")
    _add_box("GateSign", Vector3(3.5, 0.78, 0.2), Vector3(0.0, 4.18, 5.48), "sand", false)

    var sign_label := Label3D.new()
    sign_label.text = "R.D.S. SCHOOL"
    sign_label.position = Vector3(0.0, 4.02, 5.34)
    sign_label.font_size = 42
    sign_label.modulate = PALETTE["pine"]
    sign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(sign_label)

func _build_campus_courtyard() -> void:
    _add_box("CampusCourtyardFloor", Vector3(22.0, 0.55, 24.0), Vector3(0.0, -0.28, -6.0), "concrete")
    _add_box("CampusBoundaryLeft", Vector3(0.55, 2.6, 24.0), Vector3(-11.0, 1.3, -6.0), "ivory")
    _add_box("CampusBoundaryRight", Vector3(0.55, 2.6, 24.0), Vector3(11.0, 1.3, -6.0), "ivory")
    _add_box("CentralGroundMarker", Vector3(11.0, 0.035, 6.0), Vector3(0.0, 0.012, -6.8), "leaf", false)

    for side in [-1.0, 1.0]:
        var planter_x := side * 8.7
        _add_box("CourtyardPlanter_%s" % str(side), Vector3(1.5, 0.72, 1.5), Vector3(planter_x, 0.36, -8.5), "sand")
        _add_box("PlanterGreen_%s" % str(side), Vector3(1.2, 0.8, 1.2), Vector3(planter_x, 1.08, -8.5), "leaf")

func _build_covered_corridor() -> void:
    _add_box("BlockACorridorFloor", Vector3(9.0, 0.55, 16.0), Vector3(0.0, -0.28, -26.0), "sand")
    _add_box("CorridorRoof", Vector3(9.8, 0.36, 16.0), Vector3(0.0, 3.45, -26.0), "ivory", false)

    var pillar_index := 0
    for corridor_z in [-19.0, -24.0, -29.0, -33.0]:
        for side in [-1.0, 1.0]:
            _add_box(
                "CorridorPillar_%02d" % pillar_index,
                Vector3(0.62, 3.2, 0.62),
                Vector3(side * 4.35, 1.6, corridor_z),
                "pine"
            )
            pillar_index += 1

    _add_box("BlockAApproachSign", Vector3(3.2, 0.68, 0.18), Vector3(0.0, 2.82, -33.65), "clay", false)

func _build_classroom_shell() -> void:
    _add_box("Class10BFloor", Vector3(14.0, 0.55, 20.0), Vector3(0.0, -0.28, -44.0), "concrete")
    _add_box("ClassroomWallLeft", Vector3(0.45, 4.2, 20.0), Vector3(-7.0, 2.1, -44.0), "ivory")
    _add_box("ClassroomWallRight", Vector3(0.45, 4.2, 20.0), Vector3(7.0, 2.1, -44.0), "ivory")
    _add_box("ClassroomRearWall", Vector3(14.0, 4.2, 0.45), Vector3(0.0, 2.1, -54.0), "ivory")

    # Front wall leaves a centred 5 m entrance from the covered corridor.
    _add_box("ClassroomFrontLeft", Vector3(4.5, 4.2, 0.45), Vector3(-4.75, 2.1, -34.0), "ivory")
    _add_box("ClassroomFrontRight", Vector3(4.5, 4.2, 0.45), Vector3(4.75, 2.1, -34.0), "ivory")
    _add_box("ClassroomDoorHeader", Vector3(5.0, 0.42, 0.45), Vector3(0.0, 4.0, -34.0), "clay")

    _add_box("Class10BBoard", Vector3(5.2, 1.55, 0.14), Vector3(0.0, 2.45, -53.68), "pine", false)
    var board_label := Label3D.new()
    board_label.text = "CLASS 10-B"
    board_label.position = Vector3(0.0, 2.36, -53.58)
    board_label.font_size = 48
    board_label.modulate = Color(0.91, 0.88, 0.78, 1.0)
    board_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_child(board_label)

    # Desk/bench blocks frame a generous centre aisle for traversal.
    var bench_index := 0
    for bench_z in [-39.5, -44.5, -49.5]:
        for side in [-1.0, 1.0]:
            _add_box(
                "DeskBenchProxy_%02d" % bench_index,
                Vector3(2.25, 0.78, 0.92),
                Vector3(side * 4.0, 0.42, bench_z),
                "sand"
            )
            bench_index += 1

    _add_box("TeacherDeskProxy", Vector3(2.2, 0.82, 0.95), Vector3(0.0, 0.44, -51.6), "graphite")

func _add_box(
    box_name: String,
    dimensions: Vector3,
    centre: Vector3,
    material_key: String,
    solid: bool = true
) -> void:
    var holder: Node3D
    if solid:
        holder = StaticBody3D.new()
    else:
        holder = Node3D.new()
    holder.name = box_name
    holder.position = centre
    add_child(holder)

    if solid:
        var collision := CollisionShape3D.new()
        var box_shape := BoxShape3D.new()
        box_shape.size = dimensions
        collision.shape = box_shape
        holder.add_child(collision)

    var mesh_instance := MeshInstance3D.new()
    var box_mesh := BoxMesh.new()
    box_mesh.size = dimensions
    mesh_instance.mesh = box_mesh
    mesh_instance.material_override = _get_material(material_key)
    mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    holder.add_child(mesh_instance)

func _get_material(material_key: String) -> StandardMaterial3D:
    if _materials.has(material_key):
        return _materials[material_key] as StandardMaterial3D
    var material := StandardMaterial3D.new()
    material.albedo_color = PALETTE[material_key]
    material.roughness = 0.86
    material.metallic = 0.0
    _materials[material_key] = material
    return material

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var viewport_size := get_viewport().get_visible_rect().size
    var short_side := minf(viewport_size.x, viewport_size.y)
    var touch_ui := DisplayServer.is_touchscreen_available() or (
        OS.has_feature("web") and short_side <= 600.0
    )
    var compact := viewport_size.x < 600.0
    print("P2_TOUCH_HUD_TOP_BAND=", touch_ui)

    var title := Label.new()
    title.text = "RDS SCHOOL  /  FIRST DAY  /  B2 GREYBOX"
    title.position = Vector2(16.0, 10.0)
    title.size = Vector2(maxf(180.0, viewport_size.x - 32.0), 22.0 if compact else 28.0)
    title.add_theme_font_size_override("font_size", 11 if compact else 15)
    title.add_theme_color_override("font_color", Color(0.10, 0.16, 0.16, 1.0))
    layer.add_child(title)

    var help := Label.new()
    help.text = "LEFT STICK MOVE  ·  SWIPE LOOK  ·  HOLD RUN" if touch_ui else "WASD / ARROWS MOVE  ·  MOUSE LOOK  ·  SHIFT JOG  ·  ESC RELEASE"
    # Put touch guidance in the top safe band in both portrait and landscape.
    help.position = Vector2(16.0, 34.0) if touch_ui else Vector2(16.0, viewport_size.y - 30.0)
    help.size = Vector2(maxf(180.0, viewport_size.x - 32.0), 18.0)
    help.add_theme_font_size_override("font_size", 9 if compact else 12)
    help.add_theme_color_override("font_color", Color(0.19, 0.25, 0.24, 1.0))
    layer.add_child(help)

    _bridge_label = Label.new()
    _bridge_label.position = Vector2(16.0, 54.0) if touch_ui else Vector2(16.0, viewport_size.y - 54.0)
    _bridge_label.size = Vector2(maxf(180.0, viewport_size.x - 32.0), 18.0)
    _bridge_label.add_theme_font_size_override("font_size", 9 if compact else 11)
    layer.add_child(_bridge_label)

func _build_touch_controls(player: CharacterBody3D) -> void:
    var touch_layer := CanvasLayer.new()
    touch_layer.layer = 10
    add_child(touch_layer)

    var touch_controls := Control.new()
    touch_controls.name = "TouchControls"
    touch_controls.set_script(TOUCH_CONTROLS_SCRIPT)
    touch_layer.add_child(touch_controls)
    player.call("set_touch_controls", touch_controls)

func _on_bridge_status_changed(available: bool, message: String) -> void:
    if not is_instance_valid(_bridge_label):
        return
    _bridge_label.text = "BRIDGE READY  ·  v2.5.0" if available else "BRIDGE CHECK  ·  " + message
    _bridge_label.add_theme_color_override(
        "font_color",
        Color(0.15, 0.34, 0.26, 1.0) if available else Color(0.62, 0.25, 0.19, 1.0)
    )
