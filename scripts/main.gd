extends Node3D
## Zeno Studio - first Android-friendly 3D scene prototype.
## Procedural scene, animated camera, water shader and simple timeline controls.

const DEMO_LENGTH := 10.0

var elapsed := 0.0
var playing := true
var camera: Camera3D
var ship_root: Node3D
var timeline: HSlider
var time_label: Label
var play_button: Button
var status_label: Label

func _ready() -> void:
    _build_environment()
    _build_water()
    _build_ship()
    _build_camera()
    _build_ui()
    _set_time(0.0)

func _process(delta: float) -> void:
    if playing:
        elapsed = fmod(elapsed + delta, DEMO_LENGTH)
        _set_time(elapsed)
    _animate_scene()

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.025, 0.07, 0.15)
    sky_mat.sky_horizon_color = Color(0.42, 0.31, 0.24)
    sky_mat.ground_bottom_color = Color(0.015, 0.025, 0.045)
    sky_mat.ground_horizon_color = Color(0.18, 0.20, 0.22)
    sky.sky_material = sky_mat
    env.sky = sky
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.42, 0.50, 0.68)
    env.ambient_light_energy = 0.65
    env.fog_enabled = true
    env.fog_light_color = Color(0.43, 0.39, 0.34)
    env.fog_density = 0.0025
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-28.0, -32.0, 0.0)
    sun.light_energy = 1.8
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 180.0
    add_child(sun)

func _build_water() -> void:
    var mesh := PlaneMesh.new()
    mesh.size = Vector2(400.0, 400.0)
    mesh.subdivide_width = 160
    mesh.subdivide_depth = 160
    var water := MeshInstance3D.new()
    water.name = "Ocean"
    water.mesh = mesh
    water.position.y = -0.8
    var shader := load("res://shaders/water.gdshader") as Shader
    var mat := ShaderMaterial.new()
    mat.shader = shader
    mat.set_shader_parameter("deep_color", Color(0.008, 0.075, 0.12))
    mat.set_shader_parameter("shallow_color", Color(0.035, 0.28, 0.34))
    water.material_override = mat
    add_child(water)

func _make_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, roughness := 0.55) -> MeshInstance3D:
    var mesh := BoxMesh.new()
    mesh.size = size
    var item := MeshInstance3D.new()
    item.mesh = mesh
    item.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.metallic = 0.18
    mat.roughness = roughness
    item.material_override = mat
    parent.add_child(item)
    return item

func _build_ship() -> void:
    ship_root = Node3D.new()
    ship_root.name = "ContainerShip"
    add_child(ship_root)

    _make_box(ship_root, Vector3(8.0, 2.4, 38.0), Vector3(0, 0.2, 0), Color(0.56, 0.075, 0.055), 0.36)
    _make_box(ship_root, Vector3(7.2, 0.45, 31.0), Vector3(0, 1.48, -0.3), Color(0.12, 0.15, 0.18))
    _make_box(ship_root, Vector3(3.0, 3.4, 4.0), Vector3(0, 3.2, -13.0), Color(0.82, 0.82, 0.75), 0.42)
    _make_box(ship_root, Vector3(1.8, 0.5, 1.8), Vector3(0, 5.15, -13.0), Color(0.92, 0.9, 0.82))

    var container_colors := [
        Color(0.72, 0.19, 0.08), Color(0.08, 0.25, 0.43),
        Color(0.72, 0.62, 0.34), Color(0.12, 0.34, 0.25),
        Color(0.62, 0.25, 0.12)
    ]
    for row in range(3):
        for col in range(3):
            for tier in range(2):
                var c: Color = container_colors[(row * 3 + col + tier) % container_colors.size()]
                var z := 9.0 - float(row) * 9.0
                var x := (float(col) - 1.0) * 2.35
                _make_box(ship_root, Vector3(2.15, 1.65, 7.7), Vector3(x, 2.55 + float(tier) * 1.72, z), c, 0.7)

    _make_box(ship_root, Vector3(5.8, 1.0, 4.0), Vector3(0, 0.5, 19.0), Color(0.48, 0.055, 0.045))
    _make_box(ship_root, Vector3(2.0, 1.0, 2.0), Vector3(0, 2.4, -18.0), Color(0.18, 0.2, 0.22))

func _build_camera() -> void:
    camera = Camera3D.new()
    camera.name = "CinematicCamera"
    camera.fov = 42.0
    camera.near = 0.1
    camera.far = 600.0
    add_child(camera)
    camera.current = true

func _build_ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var panel := PanelContainer.new()
    panel.anchor_left = 0.04
    panel.anchor_right = 0.96
    panel.anchor_top = 0.02
    panel.anchor_bottom = 0.18
    layer.add_child(panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 10)
    panel.add_child(layout)

    var heading := Label.new()
    heading.text = "ZENO STUDIO  /  3D SCENE LAB"
    heading.add_theme_font_size_override("font_size", 22)
    layout.add_child(heading)

    status_label = Label.new()
    status_label.text = "LIVE PREVIEW  •  PROCEDURAL OCEAN + CONTAINER SHIP"
    status_label.add_theme_font_size_override("font_size", 12)
    layout.add_child(status_label)

    var controls := HBoxContainer.new()
    layout.add_child(controls)
    play_button = Button.new()
    play_button.text = "PAUSE"
    play_button.pressed.connect(_toggle_play)
    controls.add_child(play_button)

    var reset_button := Button.new()
    reset_button.text = "RESTART"
    reset_button.pressed.connect(func():
        elapsed = 0.0
        _set_time(elapsed)
    )
    controls.add_child(reset_button)

    time_label = Label.new()
    time_label.text = "00:00.0 / 00:10.0"
    controls.add_child(time_label)

    timeline = HSlider.new()
    timeline.min_value = 0.0
    timeline.max_value = DEMO_LENGTH
    timeline.step = 0.05
    timeline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    timeline.value_changed.connect(_on_timeline_changed)
    layout.add_child(timeline)

func _toggle_play() -> void:
    playing = not playing
    play_button.text = "PAUSE" if playing else "PLAY"

func _on_timeline_changed(value: float) -> void:
    elapsed = value
    _set_time(elapsed)

func _set_time(value: float) -> void:
    if is_instance_valid(timeline) and abs(timeline.value - value) > 0.06:
        timeline.set_value_no_signal(value)
    if is_instance_valid(time_label):
        time_label.text = "00:%04.1f / 00:10.0" % value

func _animate_scene() -> void:
    var t := elapsed / DEMO_LENGTH
    var angle := lerp(-0.48, 0.42, t)
    var radius := lerp(52.0, 34.0, sin(t * PI))
    var height := 11.0 + 5.0 * sin(t * PI * 1.4)
    camera.position = Vector3(sin(angle) * radius, height, cos(angle) * radius)
    camera.look_at(Vector3(0.0, 1.5, 0.0), Vector3.UP)
    ship_root.position.y = 0.12 * sin(elapsed * 1.7)
    ship_root.rotation.z = 0.012 * sin(elapsed * 1.2)
