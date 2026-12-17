extends Node3D
## Zeno Studio mobile editor shell. The 3D scene is rendered inside an embedded SubViewport.

const DEMO_LENGTH := 10.0
var elapsed := 0.0
var playing := true
var camera: Camera3D
var ship_root: Node3D
var world_root: Node3D
var timeline: HSlider
var time_label: Label
var play_button: Button
var status_label: Label
var inspector_panel: PanelContainer
var assets_panel: PanelContainer
var object_count := 0
var camera_mode := 0
var selected_node: Node3D
var pos_x_slider: HSlider
var pos_y_slider: HSlider
var pos_z_slider: HSlider
var rot_y_slider: HSlider
var scale_slider: HSlider

func _ready() -> void:
    _build_editor_shell()
    _build_environment()
    _build_water()
    _build_ship()
    selected_node = ship_root
    _build_camera()
    _set_time(0.0)

func _process(delta: float) -> void:
    if playing:
        elapsed = fmod(elapsed + delta, DEMO_LENGTH)
        _set_time(elapsed)
    _animate_scene()

func _build_editor_shell() -> void:
    var layer := CanvasLayer.new()
    layer.name = "EditorUI"
    add_child(layer)

    var root := Control.new()
    root.name = "EditorLayout"
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root.add_theme_constant_override("separation", 0)
    layer.add_child(root)

    var column := VBoxContainer.new()
    column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    column.add_theme_constant_override("separation", 0)
    root.add_child(column)

    var header := PanelContainer.new()
    header.custom_minimum_size = Vector2(0, 76)
    header.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.047, 0.07, 0.98), Color(0.17, 0.22, 0.30)))
    column.add_child(header)
    var head_row := HBoxContainer.new()
    head_row.alignment = BoxContainer.ALIGNMENT_CENTER
    head_row.add_theme_constant_override("separation", 10)
    header.add_child(head_row)

    var brand := Label.new()
    brand.text = "ZENO"
    brand.add_theme_font_size_override("font_size", 23)
    brand.add_theme_color_override("font_color", Color(0.96, 0.58, 0.25))
    head_row.add_child(brand)

    var brand_sub := Label.new()
    brand_sub.text = "STUDIO  /  SCENE EDITOR"
    brand_sub.add_theme_font_size_override("font_size", 11)
    brand_sub.add_theme_color_override("font_color", Color(0.75, 0.80, 0.88))
    brand_sub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head_row.add_child(brand_sub)

    var save_button := _make_button("SAVE", 72)
    save_button.pressed.connect(_show_status.bind("Project save point created in this session"))
    head_row.add_child(save_button)

    var tool_panel := PanelContainer.new()
    tool_panel.custom_minimum_size = Vector2(0, 58)
    tool_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.055, 0.07, 0.10, 0.98), Color(0.13, 0.17, 0.23)))
    column.add_child(tool_panel)
    var tools := HBoxContainer.new()
    tools.add_theme_constant_override("separation", 6)
    tools.alignment = BoxContainer.ALIGNMENT_CENTER
    tool_panel.add_child(tools)

    var add_btn := _make_button("+ OBJECT", 108)
    add_btn.pressed.connect(_add_object)
    tools.add_child(add_btn)
    var camera_btn := _make_button("CAMERA", 86)
    camera_btn.pressed.connect(_cycle_camera)
    tools.add_child(camera_btn)
    var inspector_btn := _make_button("INSPECT", 86)
    inspector_btn.pressed.connect(_toggle_inspector)
    tools.add_child(inspector_btn)
    var assets_btn := _make_button("ASSETS", 76)
    assets_btn.pressed.connect(_toggle_assets)
    tools.add_child(assets_btn)

    var viewport_frame := PanelContainer.new()
    viewport_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
    viewport_frame.add_theme_stylebox_override("panel", _panel_style(Color(0.012, 0.019, 0.031), Color(0.13, 0.18, 0.25)))
    column.add_child(viewport_frame)

    var viewport_stack := Control.new()
    viewport_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
    viewport_frame.add_child(viewport_stack)

    var viewport_box := SubViewportContainer.new()
    viewport_box.name = "SceneViewport"
    viewport_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    viewport_box.stretch = true
    viewport_stack.add_child(viewport_box)

    var sub_view := SubViewport.new()
    sub_view.name = "Scene3D"
    sub_view.size = Vector2i(900, 1200)
    sub_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    sub_view.msaa_3d = Viewport.MSAA_2X
    viewport_box.add_child(sub_view)
    world_root = Node3D.new()
    world_root.name = "World"
    sub_view.add_child(world_root)

    inspector_panel = _build_inspector_drawer()
    inspector_panel.visible = false
    inspector_panel.anchor_left = 0.12
    inspector_panel.anchor_right = 0.96
    inspector_panel.anchor_top = 0.08
    inspector_panel.anchor_bottom = 0.66
    viewport_stack.add_child(inspector_panel)

    assets_panel = _build_drawer("ASSET LIBRARY", ["SCENE OBJECTS", "ContainerShip  •  3D", "Ocean  •  Shader", "CinematicCamera  •  Camera", "ADD OBJECT to create a primitive"])
    assets_panel.visible = false
    assets_panel.anchor_left = 0.04
    assets_panel.anchor_right = 0.88
    assets_panel.anchor_top = 0.08
    assets_panel.anchor_bottom = 0.62
    viewport_stack.add_child(assets_panel)

    var timeline_panel := PanelContainer.new()
    timeline_panel.custom_minimum_size = Vector2(0, 190)
    timeline_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.047, 0.07, 0.99), Color(0.18, 0.23, 0.31)))
    column.add_child(timeline_panel)
    var timeline_column := VBoxContainer.new()
    timeline_column.add_theme_constant_override("separation", 7)
    timeline_column.add_theme_constant_override("margin_left", 12)
    timeline_column.add_theme_constant_override("margin_right", 12)
    timeline_panel.add_child(timeline_column)

    var timeline_head := HBoxContainer.new()
    timeline_column.add_child(timeline_head)
    var timeline_title := Label.new()
    timeline_title.text = "TIMELINE"
    timeline_title.add_theme_font_size_override("font_size", 13)
    timeline_title.add_theme_color_override("font_color", Color(0.91, 0.94, 0.98))
    timeline_head.add_child(timeline_title)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    timeline_head.add_child(spacer)
    time_label = Label.new()
    time_label.text = "00:00.0 / 00:10.0"
    time_label.add_theme_font_size_override("font_size", 12)
    time_label.add_theme_color_override("font_color", Color(0.96, 0.62, 0.32))
    timeline_head.add_child(time_label)

    timeline = HSlider.new()
    timeline.min_value = 0.0
    timeline.max_value = DEMO_LENGTH
    timeline.step = 0.05
    timeline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    timeline.value_changed.connect(_on_timeline_changed)
    timeline_column.add_child(timeline)

    var playback := HBoxContainer.new()
    playback.alignment = BoxContainer.ALIGNMENT_CENTER
    playback.add_theme_constant_override("separation", 12)
    timeline_column.add_child(playback)
    var restart_btn := _make_button("⟲", 58)
    restart_btn.pressed.connect(_restart)
    playback.add_child(restart_btn)
    play_button = _make_button("Ⅱ  PAUSE", 116)
    play_button.pressed.connect(_toggle_play)
    playback.add_child(play_button)
    var end_btn := _make_button("END", 58)
    end_btn.pressed.connect(func(): _seek_time(DEMO_LENGTH))
    playback.add_child(end_btn)

    status_label = Label.new()
    status_label.text = "LIVE  •  3D VIEWPORT  •  ANDROID WORKSPACE"
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 10)
    status_label.add_theme_color_override("font_color", Color(0.55, 0.65, 0.77))
    timeline_column.add_child(status_label)

func _panel_style(fill: Color, border_color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = fill
    style.border_color = border_color
    style.set_border_width_all(1)
    style.set_corner_radius_all(8)
    style.content_margin_left = 10
    style.content_margin_right = 10
    style.content_margin_top = 7
    style.content_margin_bottom = 7
    return style

func _make_button(caption: String, min_width: float) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(min_width, 42)
    button.add_theme_font_size_override("font_size", 12)
    button.add_theme_color_override("font_color", Color(0.91, 0.94, 0.98))
    button.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.14, 0.20), Color(0.25, 0.32, 0.42)))
    button.add_theme_stylebox_override("pressed", _panel_style(Color(0.20, 0.13, 0.09), Color(0.96, 0.58, 0.25)))
    return button

func _build_drawer(title_text: String, lines: Array) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.05, 0.075, 0.97), Color(0.96, 0.58, 0.25)))
    var body := VBoxContainer.new()
    body.add_theme_constant_override("separation", 12)
    panel.add_child(body)
    var heading := Label.new()
    heading.text = title_text
    heading.add_theme_font_size_override("font_size", 16)
    heading.add_theme_color_override("font_color", Color(0.98, 0.65, 0.34))
    body.add_child(heading)
    for line in lines:
        var label := Label.new()
        label.text = str(line)
        label.add_theme_font_size_override("font_size", 12)
        label.add_theme_color_override("font_color", Color(0.84, 0.88, 0.94))
        label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        body.add_child(label)
    var close_btn := _make_button("CLOSE", 90)
    close_btn.pressed.connect(func(): panel.visible = false)
    body.add_child(close_btn)
    return panel

func _build_inspector_drawer() -> PanelContainer:
    var panel := PanelContainer.new()
    panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.05, 0.075, 0.98), Color(0.96, 0.58, 0.25)))
    var body := VBoxContainer.new()
    body.add_theme_constant_override("separation", 8)
    panel.add_child(body)
    var heading := Label.new()
    heading.text = "INSPECTOR  /  TRANSFORM"
    heading.add_theme_font_size_override("font_size", 15)
    heading.add_theme_color_override("font_color", Color(0.98, 0.65, 0.34))
    body.add_child(heading)
    var selected_label := Label.new()
    selected_label.name = "SelectedName"
    selected_label.text = "Selected: ContainerShip"
    selected_label.add_theme_font_size_override("font_size", 12)
    body.add_child(selected_label)
    pos_x_slider = _add_property_slider(body, "POSITION X", -30.0, 30.0, 0.1, 0.0)
    pos_y_slider = _add_property_slider(body, "POSITION Y", -10.0, 30.0, 0.1, 0.0)
    pos_z_slider = _add_property_slider(body, "POSITION Z", -30.0, 30.0, 0.1, 0.0)
    rot_y_slider = _add_property_slider(body, "ROTATION Y", -180.0, 180.0, 1.0, 0.0)
    scale_slider = _add_property_slider(body, "UNIFORM SCALE", 0.2, 3.0, 0.05, 1.0)
    var reset_btn := _make_button("RESET TRANSFORM", 150)
    reset_btn.pressed.connect(_reset_selected_transform)
    body.add_child(reset_btn)
    var close_btn := _make_button("CLOSE", 90)
    close_btn.pressed.connect(func(): panel.visible = false)
    body.add_child(close_btn)
    return panel

func _add_property_slider(parent: VBoxContainer, caption: String, low: float, high: float, step_size: float, initial: float) -> HSlider:
    var group := VBoxContainer.new()
    group.add_theme_constant_override("separation", 1)
    parent.add_child(group)
    var label := Label.new()
    label.text = caption
    label.add_theme_font_size_override("font_size", 10)
    label.add_theme_color_override("font_color", Color(0.72, 0.79, 0.88))
    group.add_child(label)
    var slider := HSlider.new()
    slider.min_value = low
    slider.max_value = high
    slider.step = step_size
    slider.value = initial
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    slider.value_changed.connect(_apply_inspector_transform)
    group.add_child(slider)
    return slider

func _refresh_inspector() -> void:
    if not is_instance_valid(selected_node):
        return
    pos_x_slider.set_value_no_signal(selected_node.position.x)
    pos_y_slider.set_value_no_signal(selected_node.position.y)
    pos_z_slider.set_value_no_signal(selected_node.position.z)
    rot_y_slider.set_value_no_signal(selected_node.rotation_degrees.y)
    scale_slider.set_value_no_signal(selected_node.scale.x)
    var name_label := inspector_panel.find_child("SelectedName", true, false)
    if name_label is Label:
        name_label.text = "Selected: " + selected_node.name

func _apply_inspector_transform(_value: float) -> void:
    if not is_instance_valid(selected_node):
        return
    selected_node.position = Vector3(pos_x_slider.value, pos_y_slider.value, pos_z_slider.value)
    selected_node.rotation_degrees.y = rot_y_slider.value
    selected_node.scale = Vector3.ONE * scale_slider.value
    _show_status("Transform updated: " + selected_node.name)

func _reset_selected_transform() -> void:
    if not is_instance_valid(selected_node):
        return
    selected_node.position = Vector3.ZERO
    selected_node.rotation = Vector3.ZERO
    selected_node.scale = Vector3.ONE
    _refresh_inspector()
    _show_status("Transform reset: " + selected_node.name)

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
    world_root.add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-28.0, -32.0, 0.0)
    sun.light_energy = 1.8
    sun.shadow_enabled = true
    sun.directional_shadow_max_distance = 180.0
    world_root.add_child(sun)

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
    world_root.add_child(water)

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
    world_root.add_child(ship_root)
    _make_box(ship_root, Vector3(8.0, 2.4, 38.0), Vector3(0, 0.2, 0), Color(0.56, 0.075, 0.055), 0.36)
    _make_box(ship_root, Vector3(7.2, 0.45, 31.0), Vector3(0, 1.48, -0.3), Color(0.12, 0.15, 0.18))
    _make_box(ship_root, Vector3(3.0, 3.4, 4.0), Vector3(0, 3.2, -13.0), Color(0.82, 0.82, 0.75), 0.42)
    _make_box(ship_root, Vector3(1.8, 0.5, 1.8), Vector3(0, 5.15, -13.0), Color(0.92, 0.9, 0.82))
    var container_colors := [Color(0.72, 0.19, 0.08), Color(0.08, 0.25, 0.43), Color(0.72, 0.62, 0.34), Color(0.12, 0.34, 0.25), Color(0.62, 0.25, 0.12)]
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
    world_root.add_child(camera)
    camera.current = true

func _toggle_play() -> void:
    playing = not playing
    play_button.text = "Ⅱ  PAUSE" if playing else "▶  PLAY"

func _restart() -> void:
    playing = true
    play_button.text = "Ⅱ  PAUSE"
    _seek_time(0.0)

func _seek_time(value: float) -> void:
    elapsed = clampf(value, 0.0, DEMO_LENGTH)
    _set_time(elapsed)
    _animate_scene()

func _on_timeline_changed(value: float) -> void:
    elapsed = value
    _set_time(elapsed)
    _animate_scene()

func _set_time(value: float) -> void:
    if is_instance_valid(timeline) and absf(timeline.value - value) > 0.06:
        timeline.set_value_no_signal(value)
    if is_instance_valid(time_label):
        time_label.text = "00:%04.1f / 00:10.0" % value

func _add_object() -> void:
    object_count += 1
    var colors := [Color(0.95, 0.43, 0.16), Color(0.16, 0.48, 0.75), Color(0.25, 0.68, 0.48)]
    var primitive := _make_box(world_root, Vector3(2.5, 2.5, 2.5), Vector3(float(object_count % 4) * 3.0 - 4.5, 2.0, 5.0 + float(object_count) * 2.0), colors[object_count % colors.size()])
    primitive.name = "Primitive_%02d" % object_count
    selected_node = primitive
    _refresh_inspector()
    _show_status("Added " + primitive.name + " to the 3D scene")

func _cycle_camera() -> void:
    camera_mode = (camera_mode + 1) % 3
    if camera_mode == 0:
        camera.fov = 42.0
        _show_status("Camera preset: Cinematic")
    elif camera_mode == 1:
        camera.fov = 58.0
        _show_status("Camera preset: Wide")
    else:
        camera.fov = 30.0
        _show_status("Camera preset: Telephoto")

func _toggle_inspector() -> void:
    inspector_panel.visible = not inspector_panel.visible
    assets_panel.visible = false
    _refresh_inspector()

func _toggle_assets() -> void:
    assets_panel.visible = not assets_panel.visible
    inspector_panel.visible = false

func _show_status(message: String) -> void:
    if is_instance_valid(status_label):
        status_label.text = message

func _animate_scene() -> void:
    if not is_instance_valid(camera) or not is_instance_valid(ship_root):
        return
    var t := elapsed / DEMO_LENGTH
    var angle := lerpf(-0.48, 0.42, t)
    var radius := lerpf(52.0, 34.0, sin(t * PI))
    var height := 11.0 + 5.0 * sin(t * PI * 1.4)
    camera.position = Vector3(sin(angle) * radius, height, cos(angle) * radius)
    camera.look_at(Vector3(0.0, 1.5, 0.0), Vector3.UP)
    ship_root.position.y = 0.12 * sin(elapsed * 1.7)
    ship_root.rotation.z = 0.012 * sin(elapsed * 1.2)
