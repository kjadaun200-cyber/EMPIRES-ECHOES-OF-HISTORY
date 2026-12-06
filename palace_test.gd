extends Node3D

# First playable vertical slice: procedural Chola-inspired palace courtyard.
var player: CharacterBody3D
var guards: Array[Node3D] = []
var suspicion := 0.0
var alarm := false
var intel_found := false
var mission_done := false
var move_vector := Vector2.ZERO
var joystick_touch := -1
var status_label: Label
var suspicion_bar: ProgressBar
var message_label: Label
var hide_button: Button
var run_button: Button
var disguise_button: Button
var joystick_pad: Control
var is_hidden := false
var is_running := false
var disguise := "Trader"

func _ready() -> void:
	_build_world()
	_build_player()
	_build_guards()
	_build_hud()
	_show_message("Enter the palace, steal the sealed dispatch, then escape.")

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	return m

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var body := StaticBody3D.new()
	body.name = label + " Collision"
	body.position = pos
	parent.add_child(body)
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	n.mesh = mesh
	n.material_override = _mat(color)
	body.add_child(n)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	return n

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.62, 0.46)
	e.ambient_light_energy = 0.65
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	add_child(sun)
	_box(self, "Sandstone Courtyard", Vector3(0,-0.25,0), Vector3(34,0.5,34), Color("#ad8b60"))
	for x in [-16.0,16.0]:
		_box(self,"Fortified Wall",Vector3(x,1.4,0),Vector3(0.8,2.8,32),Color("#806044"))
	for z in [-16.0,16.0]:
		_box(self,"Fortified Wall",Vector3(0,1.4,z),Vector3(32,2.8,0.8),Color("#806044"))
	_box(self,"Service Gate Lintel",Vector3(0,2.8,-15.8),Vector3(5,0.5,0.8),Color("#bd985e"))
	_box(self,"Audience Hall",Vector3(0,0.25,8),Vector3(13,0.5,7),Color("#94704d"))
	for x in [-5.5,-2.8,0,2.8,5.5]:
		for z in [5.2,10.5]:
			_box(self,"Carved Stone Pillar",Vector3(x,1.8,z),Vector3(0.65,3.2,0.65),Color("#d1b17c"))
	_box(self,"Throne Dais",Vector3(0,0.55,10),Vector3(3.2,0.6,1.8),Color("#76502e"))
	_box(self,"Throne",Vector3(0,1.35,10.2),Vector3(1.2,1.2,0.8),Color("#b58a36"))
	_box(self,"Records Chamber",Vector3(-9,1.2,5),Vector3(5,2.4,5),Color("#8a6749"))
	_box(self,"Garden",Vector3(9,-0.02,-7),Vector3(9,0.12,8),Color("#68764b"))
	_box(self,"Water Tank",Vector3(9,0.12,-7),Vector3(4,0.2,3),Color("#467d82"))
	for p in [Vector3(6,0,-10),Vector3(12,0,-10),Vector3(13,0,-4),Vector3(5,0,-4)]:
		_box(self,"Tree Trunk",p+Vector3(0,0.9,0),Vector3(0.35,1.8,0.35),Color("#69452b"))
		_box(self,"Tree Canopy",p+Vector3(0,2.1,0),Vector3(1.8,1.2,1.8),Color("#45613c"))
	_box(self,"Sealed Military Dispatch",Vector3(-9,1.9,5),Vector3(0.65,0.45,0.5),Color("#b63e32"))

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Spy"
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.65
	body.mesh = capsule
	body.position.y = 0.85
	body.material_override = _mat(Color("#304c59"))
	player.add_child(body)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.85
	player.add_child(collision)
	player.position = Vector3(0,0,-12)
	add_child(player)
	var camera := Camera3D.new()
	camera.position = Vector3(0,12,15)
	camera.rotation_degrees = Vector3(-38,0,0)
	camera.current = true
	camera.fov = 55
	player.add_child(camera)

func _build_guards() -> void:
	for i in range(4):
		var g := Node3D.new()
		g.name = "Palace Guard %d" % (i+1)
		var visual := MeshInstance3D.new()
		var mesh := CapsuleMesh.new()
		mesh.radius = 0.42
		mesh.height = 1.7
		visual.mesh = mesh
		visual.position.y = 0.85
		visual.material_override = _mat(Color("#8e3f32"))
		g.add_child(visual)
		g.position = [Vector3(-5,0,-3),Vector3(5,0,1),Vector3(0,0,12),Vector3(-12,0,0)][i]
		g.set_meta("origin",g.position)
		g.set_meta("phase",float(i)*1.7)
		add_child(g)
		guards.append(g)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)
	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 88
	root.add_child(top)
	var v := VBoxContainer.new()
	top.add_child(v)
	status_label = Label.new()
	status_label.text = "EMPIRES  •  THΑΝJAVUR | DISGUISE: TRADER"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(status_label)
	suspicion_bar = ProgressBar.new()
	suspicion_bar.max_value = 100
	suspicion_bar.show_percentage = false
	v.add_child(suspicion_bar)
	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.offset_top = 96
	message_label.offset_left = 10
	message_label.offset_right = -10
	root.add_child(message_label)
	var controls := HBoxContainer.new()
	controls.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	controls.offset_top = -88
	controls.add_theme_constant_override("separation",6)
	root.add_child(controls)
	joystick_pad = Control.new()
	joystick_pad.custom_minimum_size = Vector2(100,82)
	joystick_pad.gui_input.connect(_on_joystick_input)
	controls.add_child(joystick_pad)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(spacer)
	_make_button("TAKE",controls,_on_interact)
	hide_button = _make_button("HIDE",controls,_on_hide)
	run_button = _make_button("WALK",controls,_on_run)
	disguise_button = _make_button("TRADER",controls,_on_disguise)
	var hint := Label.new()
	hint.text = "Drag left pad to move • WASD / arrows also work"
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -112
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)

func _make_button(caption: String, parent: Node, callback: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(70,62)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _on_joystick_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			joystick_touch = event.index
			_update_stick(event.position)
		elif event.index == joystick_touch:
			joystick_touch = -1
			move_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch:
		_update_stick(event.position)

func _update_stick(pos: Vector2) -> void:
	move_vector = ((pos-joystick_pad.size*0.5)/Vector2(45,36)).limit_length(1.0)

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var input := move_vector if joystick_touch != -1 else Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input.length() > 1.0:
		input = input.normalized()
	var speed := 2.8 if is_hidden else (6.0 if is_running else 4.2)
	player.velocity.x = input.x * speed
	player.velocity.z = input.y * speed
	player.move_and_slide()
	player.position.x = clampf(player.position.x, -14.5, 14.5)
	player.position.z = clampf(player.position.z, -14.5, 14.5)

	var nearest_guard := INF
	for i in range(guards.size()):
		var g := guards[i]
		var phase: float = g.get_meta("phase")
		var origin: Vector3 = g.get_meta("origin")
		var next_position := origin + Vector3(
			sin(Time.get_ticks_msec() / 1800.0 + phase) * 2.2,
			0,
			cos(Time.get_ticks_msec() / 2400.0 + phase) * 1.8
		)
		var patrol_direction := next_position - g.position
		g.position = next_position
		if patrol_direction.length_squared() > 0.001:
			g.look_at(g.position + patrol_direction, Vector3.UP)
		nearest_guard = minf(nearest_guard, player.global_position.distance_to(g.global_position))

	# Update suspicion once per frame, not once for every nearby guard.
	var detection_radius := 3.0 if is_hidden else (6.5 if is_running else 5.0)
	if nearest_guard < detection_radius and not mission_done:
		var rate := 1.5 if disguise == "Trader" else 3.0
		if is_running:
			rate *= 1.8
		suspicion = minf(100.0, suspicion + delta * rate)
	else:
		suspicion = maxf(0.0, suspicion - delta * 1.2)
	if suspicion >= 100.0 and not alarm:
		alarm = true
		_show_message("ALARM! Guards have identified you. Escape!")
	if not intel_found and player.global_position.distance_to(Vector3(-9, 0, 5)) < 2.2:
		_show_message("Dispatch located. Press TAKE to collect.")
	if intel_found and player.global_position.distance_to(Vector3(0, 0, -14)) < 2.5 and not mission_done:
		mission_done = true
		_show_message("MISSION COMPLETE — dispatch secured!")
	suspicion_bar.value = suspicion
	status_label.text = "EMPIRES • %s • ALERT: %s" % [
		disguise.to_upper(),
		"ALARM" if alarm else ("SUSPICIOUS" if suspicion > 35.0 else "CALM")
	]

func _on_interact() -> void:
	if player.global_position.distance_to(Vector3(-9,0,5)) < 3.0 and not intel_found:
		intel_found = true
		_show_message("INTEL COLLECTED. Escape through the northern service gate.")
	elif player.global_position.distance_to(Vector3(0,0,-14)) < 3.0 and intel_found:
		mission_done = true
		_show_message("MISSION COMPLETE!")
	else:
		_show_message("Nothing to interact with nearby.")

func _on_hide() -> void:
	is_hidden = not is_hidden
	hide_button.text = "STAND" if is_hidden else "HIDE"
	_show_message("You are concealed." if is_hidden else "You leave cover.")

func _on_run() -> void:
	is_running = not is_running
	run_button.text = "WALK" if is_running else "RUN"

func _on_disguise() -> void:
	var options := ["Trader","Servant","Messenger","Artisan"]
	disguise = options[(options.find(disguise)+1)%options.size()]
	disguise_button.text = disguise.to_upper()
	_show_message("Disguise changed: %s" % disguise)

func _show_message(value: String) -> void:
	if message_label: message_label.text = value
