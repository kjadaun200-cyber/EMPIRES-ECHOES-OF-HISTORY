extends Node3D

# Maratha-era Raigad Fort vertical-slice blockout. Geometry is provisional reconstruction, not a surveyed fort model.
var player: CharacterBody3D
var camera_pivot: Node3D
var camera_yaw := 0.0
var camera_pitch := -0.35
var guards: Array[Node3D] = []
var player_limbs: Array[Node3D] = []
var walk_clock := 0.0
var wildlife_clock := 0.0
var wildlife_animals: Array[Node3D] = []
var suspicion := 0.0
var alarm := false
var intel_found := false
var mission_done := false
var move_vector := Vector2.ZERO
var joystick_touch := -1
var camera_touch := -1
var last_camera_pos := Vector2.ZERO
var status_label: Label
var suspicion_bar: ProgressBar
var message_label: Label
var hide_button: Button
var run_button: Button
var disguise_button: Button
var replay_button: Button
var climb_button: Button
var jump_button: Button
var is_climbing := false
var climb_available := false
var joystick_pad: Control
var is_hidden := false
var is_running := false
var disguise := "Trader"
var player_animator: AnimationPlayer

func _ready() -> void:
	_build_world()
	_build_wildlife()
	_build_player()
	_build_guards()
	_build_hud()
	assert(player != null, "EMPIRES smoke test: player missing")
	assert(camera_pivot != null, "EMPIRES smoke test: camera pivot missing")
	assert(get_viewport().get_camera_3d() != null, "EMPIRES smoke test: active camera missing")
	assert(guards.size() == 4, "EMPIRES smoke test: expected four guards")
	assert(status_label != null and suspicion_bar != null, "EMPIRES smoke test: HUD missing")
	if OS.get_environment("EMPIRES_REQUIRE_HUMAN_ASSET") == "1":
		assert(player.has_meta("production_human_model"), "EMPIRES smoke test: production human GLB not installed")
		for guard in guards:
			assert(guard.has_meta("production_human_model"), "EMPIRES smoke test: guard is missing production human GLB")
	print("EMPIRES_SMOKE_READY: player, camera, guards and HUD initialized")
	_show_message("Explore the Raigad fort blockout. Find the sealed dispatch and escape.")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _mat(color: Color, roughness := 0.86, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color, collision := true) -> MeshInstance3D:
	var holder: Node3D = parent
	if collision:
		var body := StaticBody3D.new()
		body.name = label + " Body"
		body.position = pos
		parent.add_child(body)
		holder = body
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	n.mesh = mesh
	n.material_override = _mat(color)
	if collision:
		holder.add_child(n)
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		holder.add_child(shape)
	else:
		n.position = pos
		parent.add_child(n)
	return n

func _cylinder(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color, sides := 16, collision := false) -> MeshInstance3D:
	var holder: Node3D = parent
	if collision:
		var body := StaticBody3D.new()
		body.name = label + " Body"
		body.position = pos
		parent.add_child(body)
		holder = body
	var n := MeshInstance3D.new()
	n.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	n.mesh = mesh
	n.material_override = _mat(color)
	if collision:
		holder.add_child(n)
		var shape := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = radius
		cs.height = height
		shape.shape = cs
		holder.add_child(shape)
	else:
		n.position = pos
		parent.add_child(n)
	return n

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#8fa8b0")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#d9c8a7")
	e.ambient_light_energy = 0.42
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_light_color = Color("#c7ae88")
	e.fog_density = 0.004
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 0.78
	sun.shadow_enabled = true
	sun.shadow_bias = 0.06
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)
	_build_sahyadri_backdrop()

	# Raigad hill-fort courtyard and perimeter-wall blockout.
	# One continuous collision floor covers the courtyard and outer gate approach.
	# The old courtyard-only floor ended at the gate, so the player fell below terrain.
	_box(self, "Raigad continuous playable ground", Vector3(0,-0.28,-8.0), Vector3(60,0.55,82), Color("#887b68"))
	for x in [-18.5,18.5]:
		_box(self,"Fort curtain wall blockout",Vector3(x,2.1,0),Vector3(1.0,4.2,37),Color("#8c7860"))
	# Keep the Maha Darwaza passage physically open: split the north curtain wall
	# around the central gateway instead of placing one invisible collider across it.
	_box(self,"Front curtain wall left",Vector3(-11.5,2.1,-18.5),Vector3(14.0,4.2,1.0),Color("#8c7860"))
	_box(self,"Front curtain wall right",Vector3(11.5,2.1,-18.5),Vector3(14.0,4.2,1.0),Color("#8c7860"))
	_box(self,"Outer stone wall",Vector3(0,2.1,18.5),Vector3(37,4.2,1.0),Color("#8c7860"))
	for z in [-18.5,18.5]:
		for x in [-18.5,18.5]:
			_box(self,"Curtain wall corner quoin",Vector3(x,2.1,z),Vector3(1.2,4.25,1.2),Color("#a18b6d"))
	# Stone courses and crenellations.
	for y in [0.55,3.7]:
		for x in [-18.5,18.5]:
			_box(self,"Wall carved course",Vector3(x,y,0),Vector3(1.12,0.18,37),Color("#b19a79"),false)
		for z in [-18.5,18.5]:
			_box(self,"Wall carved course",Vector3(0,y,z),Vector3(37,0.18,1.12),Color("#b19a79"),false)
	for x in range(-16,17,4):
		_box(self,"Battlement",Vector3(x,4.35,-18.5),Vector3(1.1,0.65,1.0),Color("#927d62"),false)
		_box(self,"Battlement",Vector3(x,4.35,18.5),Vector3(1.1,0.65,1.0),Color("#927d62"),false)

	# Maha Darwaza-inspired entrance study; proportions remain a reconstruction.
	_box(self,"Gate left pier",Vector3(-3.4,3.0,-17.4),Vector3(1.3,6.0,1.8),Color("#9e8768"))
	_box(self,"Gate right pier",Vector3(3.4,3.0,-17.4),Vector3(1.3,6.0,1.8),Color("#9e8768"))
	_box(self,"Gate lintel",Vector3(0,5.9,-17.4),Vector3(8.3,1.0,2.0),Color("#b69a70"))
	_box(self,"Gate upper tier",Vector3(0,6.8,-17.4),Vector3(6.2,0.8,1.6),Color("#8d7050"))
	_box(self,"Gate crown",Vector3(0,7.45,-17.4),Vector3(4.5,0.55,1.35),Color("#b49a70"))
	for x in [-2.2,2.2]:
		_cylinder(self,"Gateway roundel",Vector3(x,6.0,-16.35),0.34,0.16,Color("#b68b42"),20)

	# Durbar-hall blockout: raised platform, roof and placeholder columns.
	_box(self,"Durbar platform plinth blockout",Vector3(0,0.18,8),Vector3(16,0.65,9),Color("#a18c70"))
	_box(self,"Hall step",Vector3(0,0.48,3.25),Vector3(13,0.35,0.75),Color("#c0a47a"))
	_box(self,"Hall roof slab",Vector3(0,4.45,8),Vector3(17,0.8,10),Color("#5e5142"))
	_box(self,"Roof cornice",Vector3(0,4.0,8),Vector3(17.4,0.22,10.4),Color("#b39a73"),false)
	for x in [-7.0,-3.5,0,3.5,7.0]:
		for z in [4.0,8.0,12.0]:
			_cylinder(self,"Carved granite pillar",Vector3(x,2.05,z),0.48,3.7,Color("#c5b397"),20,true)
			_cylinder(self,"Pillar foot",Vector3(x,0.42,z),0.72,0.34,Color("#9e896b"),20,false)
			_cylinder(self,"Pillar capital",Vector3(x,3.85,z),0.72,0.38,Color("#b39b77"),20,false)
			_cylinder(self,"Capital neck",Vector3(x,3.55,z),0.55,0.22,Color("#d0b98f"),20,false)
	# Carved beam ends and repeating ceiling coffers.
	for x in range(-7,8,2):
		_box(self,"Ceiling beam",Vector3(float(x),4.0,8),Vector3(0.16,0.28,9.5),Color("#6b5140"),false)
	for z in [4.0,12.0]:
		_box(self,"Hall cross beam",Vector3(0,4.05,z),Vector3(16,0.3,0.22),Color("#6b5140"),false)

	# Durbar platform and symbolic seat placeholders; not a claim about the original simhasana.
	_box(self,"Simhasana platform study lower",Vector3(0,0.85,10.8),Vector3(5.2,0.55,2.8),Color("#78614a"))
	_box(self,"Simhasana platform study upper",Vector3(0,1.22,10.8),Vector3(4.2,0.25,2.2),Color("#b59a70"))
	for step in range(3):
		_box(self,"Durbar platform stair",Vector3(0,0.25+step*0.22,8.8+step*0.45),Vector3(3.5-step*0.35,0.22,0.5),Color("#9c8260"))
	_box(self,"Symbolic seat placeholder",Vector3(0,1.75,11.0),Vector3(1.9,0.35,1.1),Color("#7a3f25"))
	_box(self,"Seat back placeholder",Vector3(0,2.65,11.45),Vector3(2.0,1.65,0.28),Color("#8d4c29"))
	for x in [-0.85,0.85]:
		_cylinder(self,"Bronze finial placeholder",Vector3(x,3.58,11.45),0.16,0.55,Color("#c59a43"),12,false)
		_cylinder(self,"Seat arm post placeholder",Vector3(x,2.05,10.9),0.13,0.75,Color("#c59a43"),12,false)

	# Wada-room and verandah blockout; exact room plan is not established.
	_box(self,"Records chamber",Vector3(-11,1.65,6),Vector3(6,3.3,7),Color("#92785b"))
	_box(self,"Records chamber roof",Vector3(-11,3.45,6),Vector3(6.8,0.5,7.8),Color("#574b3d"))
	_box(self,"Records door",Vector3(-11,1.2,2.45),Vector3(1.7,2.4,0.18),Color("#4e3528"))
	for x in [7.5,10.0,12.5]:
		_cylinder(self,"Verandah pillar",Vector3(x,1.65,-1.0),0.34,3.0,Color("#c2ae8d"),16,true)
	_box(self,"Verandah roof",Vector3(10,3.25,-1.0),Vector3(6.0,0.45,5.0),Color("#76624c"))

	# Provisional cliff face and a short vertical climbing route beyond the Maha Darwaza approach.
	# This is gameplay geometry only; replace with researched terrain meshes and licensed rock assets.
	_build_cliff_rock_face()
	_box(self,"Cliff top landing",Vector3(0,14.1,-31.6),Vector3(18.0,0.6,5.0),Color("#756b59"))
	for x in [-7.0,-3.5,0.0,3.5,7.0]:
		for y in [2.0,4.8,7.6,10.4]:
			_box(self,"Rock grip ledge",Vector3(x,y,-28.98),Vector3(1.2,0.18,0.18),Color("#8b806e"),false)

	# Fort courtyard greenery and Gangasagar-style water-tank placeholder.
	_box(self,"Garden earth",Vector3(10,0.02,-8),Vector3(11,0.18,8),Color("#65704b"))
	_box(self,"Gangasagar tank blockout",Vector3(10,0.16,-8),Vector3(5.0,0.24,3.5),Color("#376f78"))
	for x in [8.2,9.4,10.8,11.7]:
		_cylinder(self,"Lotus pad",Vector3(x,0.31,-8),0.38,0.06,Color("#557e4d"),16,false)
	for p in [Vector3(6,0,-11),Vector3(14,0,-11),Vector3(14,0,-4),Vector3(6,0,-4)]:
		_cylinder(self,"Tree trunk",p+Vector3(0,1.0,0),0.22,2.0,Color("#5c402a"),10,false)
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 1.25
		sphere.height = 2.0
		crown.mesh = sphere
		crown.position = p+Vector3(0,2.3,0)
		crown.material_override = _mat(Color("#3d5d3b"))
		add_child(crown)
	for x in [-5.5,5.5]:
		for z in [-8.0,0.0,14.0]:
			_cylinder(self,"Stone oil lamp base",Vector3(x,0.35,z),0.34,0.7,Color("#9b8059"),12,false)
			_cylinder(self,"Bronze lamp bowl",Vector3(x,0.78,z),0.42,0.16,Color("#b78b3e"),16,false)

	# Additional carved wall pilasters and paving joints for richer depth.
	for side in [-1.0, 1.0]:
		for z in range(-14, 15, 4):
			_box(self,"Carved wall pilaster",Vector3(side*17.86,2.0,float(z)),Vector3(0.22,3.5,0.48),Color("#b39b78"),false)
			_box(self,"Pilaster capital",Vector3(side*17.86,3.78,float(z)),Vector3(0.52,0.2,0.72),Color("#c3a77e"),false)
	for x in range(-16,17,2):
		_box(self,"Stone paving joint",Vector3(float(x),0.004,0),Vector3(0.035,0.01,36),Color("#6f6658"),false)
	for z in range(-16,17,2):
		_box(self,"Stone paving joint",Vector3(0,0.005,float(z)),Vector3(36,0.01,0.035),Color("#6f6658"),false)
	# Dispatch chest near the records chamber.
	_box(self,"Sealed Maratha dispatch (fictional objective)",Vector3(-11,0.75,6),Vector3(0.9,0.75,0.8),Color("#70462c"))
	_box(self,"Dispatch bronze seal",Vector3(-11,1.18,6),Vector3(0.25,0.08,0.25),Color("#c49a45"),false)

	# Cinematic set dressing: lightweight banners, gate torches and warm point lights.
	_build_cinematic_props()
	_build_raigad_architecture_details()

func _build_cliff_rock_face() -> void:
	# Keep a simple invisible collision proxy for reliable mobile climbing, but
	# replace the visible cuboid with a deterministic triangulated rock surface.
	var collision_body := StaticBody3D.new()
	collision_body.name = "Raigad cliff collision proxy"
	collision_body.position = Vector3(0, 7.0, -30.0)
	add_child(collision_body)
	var collision_shape := CollisionShape3D.new()
	collision_shape.name = "Raigad cliff proxy box shape"
	var proxy_shape := BoxShape3D.new()
	proxy_shape.size = Vector3(18.0, 14.0, 1.8)
	collision_shape.shape = proxy_shape
	collision_body.add_child(collision_shape)

	var optimized_cliff_scene: PackedScene = null
	if ResourceLoader.exists("res://assets/raigad/mountainside_mobile.glb"):
		optimized_cliff_scene = load("res://assets/raigad/mountainside_mobile.glb") as PackedScene
	if optimized_cliff_scene != null:
		var optimized_cliff_instance := optimized_cliff_scene.instantiate() as Node3D
		if optimized_cliff_instance != null:
			optimized_cliff_instance.name = "Raigad Mountainside optimized asset"
			optimized_cliff_instance.position = Vector3(0, 7.0, -30.0)
			optimized_cliff_instance.scale = Vector3(1.76, 1.34, 0.36)
			add_child(optimized_cliff_instance)
		else:
			optimized_cliff_scene = null
	if optimized_cliff_scene == null:
		# Development fallback: preserve the tested silhouette when the CI-fetched
		# external asset is not present in a local checkout.
		var surface_tool := SurfaceTool.new()
		surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var columns := 12
		var rows := 9
		for row in range(rows):
			for column in range(columns):
				var x0 := -9.0 + 18.0 * float(column) / float(columns)
				var x1 := -9.0 + 18.0 * float(column + 1) / float(columns)
				var y0 := -7.0 + 14.0 * float(row) / float(rows)
				var y1 := -7.0 + 14.0 * float(row + 1) / float(rows)
				var z00 := -0.92 + sin(float(column) * 1.71 + float(row) * 0.63) * 0.34 + cos(float(row) * 1.27) * 0.18
				var z10 := -0.92 + sin(float(column + 1) * 1.71 + float(row) * 0.63) * 0.34 + cos(float(row) * 1.27) * 0.18
				var z01 := -0.92 + sin(float(column) * 1.71 + float(row + 1) * 0.63) * 0.34 + cos(float(row + 1) * 1.27) * 0.18
				var z11 := -0.92 + sin(float(column + 1) * 1.71 + float(row + 1) * 0.63) * 0.34 + cos(float(row + 1) * 1.27) * 0.18
				var a := Vector3(x0, y0, z00)
				var b := Vector3(x1, y0, z10)
				var c := Vector3(x0, y1, z01)
				var d := Vector3(x1, y1, z11)
				# Winding faces outward toward the playable approach.
				surface_tool.add_vertex(a)
				surface_tool.add_vertex(c)
				surface_tool.add_vertex(b)
				surface_tool.add_vertex(b)
				surface_tool.add_vertex(c)
				surface_tool.add_vertex(d)
		surface_tool.generate_normals()
		var cliff_mesh := surface_tool.commit()
		var cliff_visual := MeshInstance3D.new()
		cliff_visual.name = "Raigad optimized procedural cliff mesh"
		cliff_visual.mesh = cliff_mesh
		cliff_visual.position = Vector3(0, 7.0, -30.0)
		cliff_visual.material_override = _mat(Color("#625b50"), 0.98)
		add_child(cliff_visual)


	# Sparse low-poly basalt outcrops break the silhouette without adding
	# hundreds of nodes or any extra collision bodies.
	for index in range(10):
		var outcrop := MeshInstance3D.new()
		outcrop.name = "Cliff basalt outcrop %02d" % index
		var rock := SphereMesh.new()
		rock.radial_segments = 7
		rock.rings = 4
		rock.radius = 1.0
		rock.height = 1.6
		outcrop.mesh = rock
		var x := -8.0 + float((index * 7) % 15)
		var y := -5.8 + float((index * 11) % 12)
		outcrop.position = Vector3(x, y + 7.0, -30.85 - float(index % 3) * 0.12)
		outcrop.scale = Vector3(1.2 + float(index % 3) * 0.25, 0.75 + float(index % 2) * 0.2, 0.42)
		outcrop.material_override = _mat(Color("#756b5d") if index % 2 == 0 else Color("#847866"), 1.0)
		add_child(outcrop)

	# Thin staggered basalt strata add readable rock layering without adding
	# collision bodies or changing the tested climbing route.
	var strata_tints := [Color("#514c43"), Color("#6b6254"), Color("#807361")]
	for row in range(4):
		var strata_y := 2.0 + float(row) * 3.1
		for segment in range(5):
			var strata_x := -7.4 + float(segment) * 3.7
			if row % 2 == 1:
				strata_x += 0.45
			var strata_width := 2.8 + float((row + segment) % 3) * 0.45
			var strata := _box(self, "Cliff basalt strata %02d %02d" % [row, segment],
				Vector3(strata_x, strata_y, -30.48), Vector3(strata_width, 0.12, 0.10),
				strata_tints[(row + segment) % strata_tints.size()], false)
			strata.rotation.z = -0.025 if (row + segment) % 2 == 0 else 0.018

func _build_raigad_architecture_details() -> void:
	# Repeating dressed-basalt masonry adds scale and material breakup while
	# remaining lightweight enough for the Android 9 / 4 GB target.
	var stone_tints := [Color("#817664"), Color("#91836e"), Color("#786f61"), Color("#9a896f")]
	for row in range(3):
		var y := 0.95 + float(row) * 1.05
		for index in range(8):
			var x := -15.75 + float(index) * 4.5
			var tint: Color = stone_tints[(index + row * 2) % stone_tints.size()]
			# Leave the entrance aperture visually clear; the voussoirs frame it above.
			if absf(x) > 4.5:
				_box(self, "North wall dressed basalt %02d %02d" % [row,index], Vector3(x,y,-17.96), Vector3(4.25,0.72,0.10), tint, false)
			_box(self, "South wall dressed basalt %02d %02d" % [row,index], Vector3(x,y,17.96), Vector3(4.25,0.72,0.10), tint, false)
		for index in range(8):
			var z := -15.75 + float(index) * 4.5
			var tint: Color = stone_tints[(index + row) % stone_tints.size()]
			_box(self, "West wall dressed basalt %02d %02d" % [row,index], Vector3(-17.96,y,z), Vector3(0.10,0.72,4.25), tint, false)
			_box(self, "East wall dressed basalt %02d %02d" % [row,index], Vector3(17.96,y,z), Vector3(0.10,0.72,4.25), tint, false)

	# A segmented stone arch frames the entrance without filling the playable opening.
	var arch_center_y := 3.05
	var arch_radius := 2.85
	for segment in range(9):
		var angle := PI * float(segment) / 8.0
		var block := _box(self, "Maha Darwaza arch voussoir %02d" % segment,
			Vector3(cos(angle) * arch_radius, arch_center_y + sin(angle) * arch_radius, -16.34),
			Vector3(0.82,0.72,1.72), Color("#b09a79"), false)
		block.rotation.z = -angle
		_box(self, "Maha Darwaza arch face key %02d" % segment,
			Vector3(cos(angle) * (arch_radius + 0.05), arch_center_y + sin(angle) * (arch_radius + 0.05), -15.45),
			Vector3(0.68,0.12,0.12), Color("#c0a77e"), false)

	# Compact round corner bastions with a raised parapet ring and merlons.
	for corner_x in [-16.3,16.3]:
		for corner_z in [-16.3,16.3]:
			_cylinder(self, "Raigad corner bastion drum", Vector3(corner_x,2.25,corner_z), 2.0, 4.5, Color("#756d60"), 16, false)
			_cylinder(self, "Raigad bastion parapet band", Vector3(corner_x,4.45,corner_z), 2.18, 0.28, Color("#b09a79"), 16, false)
			_cylinder(self, "Raigad bastion crown", Vector3(corner_x,4.72,corner_z), 1.78, 0.18, Color("#8b7a63"), 16, false)
			for merlon in range(8):
				var a := TAU * float(merlon) / 8.0
				_box(self, "Bastion merlon", Vector3(corner_x + cos(a) * 1.86,5.02,corner_z + sin(a) * 1.86),
					Vector3(0.58,0.62,0.58), Color("#8b7a63"), false)

	# Courtyard slabs are deliberately shallow, with no extra collision bodies.
	var paving_tints := [Color("#9b8c75"), Color("#a3937b"), Color("#91836f")]
	for x_index in range(8):
		for z_index in range(8):
			var px := -16.3 + float(x_index) * 4.65
			var pz := -16.3 + float(z_index) * 4.65
			var tile := _box(self, "Courtyard basalt paving slab", Vector3(px,0.035,pz), Vector3(4.56,0.07,4.56),
				paving_tints[(x_index * 3 + z_index) % paving_tints.size()], false)
			tile.rotation.y = 0.012 if (x_index + z_index) % 2 == 0 else -0.012

func _build_cinematic_props() -> void:
	var banner_positions := [
		Vector3(-4.7, 5.8, -16.8),
		Vector3(4.7, 5.8, -16.8),
		Vector3(-8.2, 4.8, 7.5),
		Vector3(8.2, 4.8, 7.5)
	]
	for i in range(banner_positions.size()):
		var pos: Vector3 = banner_positions[i]
		_cylinder(self, "Banner staff %d" % i, pos + Vector3(0, 1.0, 0), 0.045, 2.0, Color("#59402b"), 8, false)
		var cloth := MeshInstance3D.new()
		cloth.name = "Saffron fort banner %d" % i
		var cloth_mesh := BoxMesh.new()
		cloth_mesh.size = Vector3(0.95, 1.15, 0.055)
		cloth.mesh = cloth_mesh
		cloth.position = pos + Vector3(0.48, 0.72, 0)
		cloth.rotation.z = -0.035 if i % 2 == 0 else 0.035
		cloth.material_override = _mat(Color("#a94f24"), 0.9)
		add_child(cloth)
		var hem := MeshInstance3D.new()
		var hem_mesh := BoxMesh.new()
		hem_mesh.size = Vector3(0.95, 0.07, 0.065)
		hem.mesh = hem_mesh
		hem.position = cloth.position + Vector3(0, -0.57, 0)
		hem.material_override = _mat(Color("#d2a34f"), 0.75, 0.12)
		add_child(hem)

	for side in [-1.0, 1.0]:
		var torch_pos := Vector3(side * 4.55, 3.4, -16.1)
		_cylinder(self, "Gate torch bracket", torch_pos, 0.09, 0.8, Color("#49372a"), 8, false)
		var flame := MeshInstance3D.new()
		flame.name = "Gate torch flame"
		var flame_mesh := SphereMesh.new()
		flame_mesh.radius = 0.19
		flame_mesh.height = 0.48
		flame.mesh = flame_mesh
		flame.position = torch_pos + Vector3(0, 0.48, -0.08)
		var fire_material := _mat(Color("#ff9b35"), 0.45)
		fire_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fire_material.emission_enabled = true
		fire_material.emission = Color("#ff6b22")
		fire_material.emission_energy_multiplier = 1.4
		flame.material_override = fire_material
		add_child(flame)
		var glow := OmniLight3D.new()
		glow.name = "Gate torch warm light"
		glow.position = flame.position
		glow.light_color = Color("#ff9b52")
		glow.light_energy = 0.45
		glow.omni_range = 5.0
		glow.shadow_enabled = false
		add_child(glow)

func _build_sahyadri_backdrop() -> void:
	# Layered low-poly 3D ridges create a 2.5D depth read without expensive terrain shaders.
	# Shapes are an artistic Sahyadri-inspired backdrop, not a surveyed Raigad terrain model.
	_add_mountain_layer("Far Sahyadri ridge", -88.0, -3.0, [
		Vector3(-66, 18, 24), Vector3(-38, 25, 32), Vector3(-8, 16, 25),
		Vector3(20, 27, 34), Vector3(52, 19, 28), Vector3(78, 23, 30)
	], Color("#8c958d"))
	_add_mountain_layer("Middle Sahyadri ridge", -68.0, -2.0, [
		Vector3(-58, 14, 25), Vector3(-28, 20, 29), Vector3(4, 13, 24),
		Vector3(34, 21, 30), Vector3(65, 15, 26)
	], Color("#687b67"))
	_add_mountain_layer("Near forest ridge", -48.0, -1.0, [
		Vector3(-48, 9, 20), Vector3(-20, 13, 24), Vector3(12, 8, 19),
		Vector3(42, 14, 24), Vector3(66, 10, 20)
	], Color("#405c45"))

func _add_mountain_layer(layer_name: String, depth: float, base_y: float, peaks: Array, tint: Color) -> void:
	# Use built-in PrismMesh resources rather than SurfaceTool-generated meshes.
	# This avoids empty/invalid procedural surfaces on the headless Android CI renderer.
	for index in range(peaks.size()):
		var peak: Vector3 = peaks[index]
		var mountain := MeshInstance3D.new()
		mountain.name = "%s %02d" % [layer_name, index + 1]
		var prism := PrismMesh.new()
		prism.size = Vector3(peak.z, maxf(peak.y - base_y, 1.0), 5.0)
		mountain.mesh = prism
		mountain.position = Vector3(peak.x, base_y + (peak.y - base_y) * 0.5, depth - 2.5)
		var material := _mat(tint, 1.0)
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		mountain.material_override = material
		add_child(mountain)
		assert(mountain.mesh != null, "EMPIRES smoke test: mountain mesh missing")

func _wildlife_sphere(parent: Node3D, label: String, pos: Vector3, scale_value: Vector3, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 6
	part.mesh = mesh
	part.position = pos
	part.scale = scale_value
	part.material_override = _mat(color, 0.94)
	parent.add_child(part)
	return part

func _wildlife_capsule(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := CapsuleMesh.new()
	mesh.radial_segments = 8
	mesh.rings = 4
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	part.position = pos
	part.material_override = _mat(color, 0.96)
	parent.add_child(part)
	return part

func _build_wildlife() -> void:
	# Lightweight ambient wildlife silhouettes for the first small playable slice.
	# Replace these greybox forms with licensed rigged animal models before visual sign-off.
	var deer := Node3D.new()
	deer.name = "Ambient Deer - placeholder model"
	deer.position = Vector3(14.0, 0.0, -12.0)
	add_child(deer)
	_wildlife_sphere(deer, "Deer torso", Vector3(0,0.92,0), Vector3(0.82,0.42,0.36), Color("#956b45"))
	_wildlife_sphere(deer, "Deer chest", Vector3(0,1.0,-0.25), Vector3(0.34,0.43,0.34), Color("#a77b50"))
	_wildlife_capsule(deer, "Deer neck", Vector3(0,1.28,-0.34), 0.15, 0.68, Color("#a77b50"))
	_wildlife_sphere(deer, "Deer head", Vector3(0,1.63,-0.5), Vector3(0.23,0.22,0.27), Color("#a77b50"))
	for x in [-0.25,0.25]:
		for z in [-0.22,0.22]:
			_wildlife_capsule(deer, "Deer leg", Vector3(x,0.36,z), 0.075, 0.72, Color("#604633"))
	for x in [-0.13,0.13]:
		var ear := _wildlife_sphere(deer, "Deer ear", Vector3(x,1.78,-0.47), Vector3(0.07,0.15,0.05), Color("#956b45"))
		ear.rotation.z = -0.35 if x < 0.0 else 0.35
	wildlife_animals.append(deer)

	var monkey := Node3D.new()
	monkey.name = "Ambient Monkey - placeholder model"
	monkey.position = Vector3(6.2, 0.0, -10.7)
	monkey.rotation.y = -0.7
	add_child(monkey)
	_wildlife_sphere(monkey, "Monkey body", Vector3(0,0.68,0), Vector3(0.34,0.48,0.28), Color("#665044"))
	_wildlife_sphere(monkey, "Monkey head", Vector3(0,1.17,-0.08), Vector3(0.27,0.29,0.25), Color("#79604d"))
	_wildlife_sphere(monkey, "Monkey face", Vector3(0,1.12,-0.29), Vector3(0.17,0.15,0.08), Color("#c39a79"))
	for x in [-0.23,0.23]:
		_wildlife_capsule(monkey, "Monkey arm", Vector3(x,0.76,-0.02), 0.075, 0.58, Color("#665044"))
		_wildlife_capsule(monkey, "Monkey leg", Vector3(x,0.28,0.04), 0.085, 0.48, Color("#665044"))
	var tail := _wildlife_capsule(monkey, "Monkey tail", Vector3(0.0,0.5,0.32), 0.045, 0.8, Color("#665044"))
	tail.rotation.x = -1.05
	wildlife_animals.append(monkey)

func _process(delta: float) -> void:
	wildlife_clock += delta
	for i in range(wildlife_animals.size()):
		var animal := wildlife_animals[i]
		animal.rotation.y += sin(wildlife_clock * 0.7 + float(i)) * delta * 0.035
		if i == 0:
			animal.position.y = absf(sin(wildlife_clock * 1.3)) * 0.025
		else:
			animal.rotation.z = sin(wildlife_clock * 0.8) * 0.025

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Maratha Spy - cinematic blockout"

	# Low-poly articulated costume study: maroon angarkha, shoulder cape,
	# saffron pagdi, leather belt and boots. Still a procedural prototype,
	# not a scanned or fully rigged production character.
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.34
	torso_mesh.height = 1.15
	torso.mesh = torso_mesh
	torso.position = Vector3(0, 0.98, 0)
	torso.material_override = _mat(Color("#512b32"))
	player.add_child(torso)

	var chest := MeshInstance3D.new()
	var chest_mesh := SphereMesh.new()
	chest_mesh.radius = 0.37
	chest_mesh.height = 0.52
	chest.mesh = chest_mesh
	chest.scale = Vector3(1.0, 0.85, 0.72)
	chest.position = Vector3(0, 1.35, -0.015)
	chest.material_override = _mat(Color("#69343a"))
	player.add_child(chest)

	var waist := MeshInstance3D.new()
	var waist_mesh := CylinderMesh.new()
	waist_mesh.top_radius = 0.31
	waist_mesh.bottom_radius = 0.36
	waist_mesh.height = 0.22
	waist.mesh = waist_mesh
	waist.position.y = 0.57
	waist.material_override = _mat(Color("#9a783f"), 0.72, 0.18)
	player.add_child(waist)

	var belt := MeshInstance3D.new()
	var belt_mesh := BoxMesh.new()
	belt_mesh.size = Vector3(0.67, 0.10, 0.43)
	belt.mesh = belt_mesh
	belt.position.y = 0.69
	belt.material_override = _mat(Color("#35251f"), 0.7)
	player.add_child(belt)

	# Head, hair, moustache and wrapped pagdi.
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.225
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position = Vector3(0, 1.83, -0.015)
	head.material_override = _mat(Color("#a87555"))
	player.add_child(head)

	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.235
	hair_mesh.height = 0.30
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 1.98, 0.045)
	hair.material_override = _mat(Color("#211c1a"))
	player.add_child(hair)

	var beard := MeshInstance3D.new()
	var beard_mesh := SphereMesh.new()
	beard_mesh.radius = 0.14
	beard_mesh.height = 0.22
	beard.mesh = beard_mesh
	beard.position = Vector3(0, 1.70, -0.13)
	beard.scale = Vector3(1.0, 0.85, 0.72)
	beard.material_override = _mat(Color("#29201d"))
	player.add_child(beard)

	var moustache := MeshInstance3D.new()
	var moustache_mesh := BoxMesh.new()
	moustache_mesh.size = Vector3(0.27, 0.045, 0.06)
	moustache.mesh = moustache_mesh
	moustache.position = Vector3(0, 1.79, -0.215)
	moustache.material_override = _mat(Color("#211b19"))
	player.add_child(moustache)

	var turban := MeshInstance3D.new()
	var turban_mesh := SphereMesh.new()
	turban_mesh.radius = 0.255
	turban_mesh.height = 0.20
	turban.mesh = turban_mesh
	turban.position = Vector3(0, 2.08, 0.015)
	turban.scale = Vector3(1.08, 0.72, 1.0)
	turban.material_override = _mat(Color("#b77b32"))
	player.add_child(turban)

	var turban_band := MeshInstance3D.new()
	var band_mesh := TorusMesh.new()
	band_mesh.inner_radius = 0.17
	band_mesh.outer_radius = 0.205
	turban_band.mesh = band_mesh
	turban_band.position = Vector3(0, 2.08, 0.015)
	turban_band.rotation.x = PI * 0.5
	turban_band.scale = Vector3(1.0, 0.78, 0.72)
	turban_band.material_override = _mat(Color("#e0bd69"), 0.55, 0.25)
	player.add_child(turban_band)

	# Rigging foundation: named humanoid Skeleton3D bones for the next
	# skinned-character asset pass. Current procedural meshes remain blockout
	# geometry until weighted meshes are imported.
	var rig := Skeleton3D.new()
	rig.name = "Spy_Humanoid_Skeleton"
	player.add_child(rig)
	var bone_names := ["Root", "Spine", "Chest", "Neck", "Head", "UpperArm_L", "LowerArm_L", "UpperArm_R", "LowerArm_R", "UpperLeg_L", "LowerLeg_L", "UpperLeg_R", "LowerLeg_R"]
	var bone_parents := [-1, 0, 1, 2, 3, 2, 5, 2, 7, 0, 9, 0, 11]
	var bone_positions := [
		Vector3(0,0,0), Vector3(0,0.72,0), Vector3(0,0.42,0), Vector3(0,0.42,0),
		Vector3(0,0.22,0), Vector3(-0.28,0.25,0), Vector3(-0.32,-0.28,0),
		Vector3(0.28,0.25,0), Vector3(0.32,-0.28,0), Vector3(-0.16,-0.08,0),
		Vector3(0,-0.42,0), Vector3(0.16,-0.08,0), Vector3(0,-0.42,0)
	]
	for i in range(bone_names.size()):
		var bone_index := rig.get_bone_count()
		rig.add_bone(bone_names[i])
		rig.set_bone_parent(bone_index, bone_parents[i])
		var rest := Transform3D(Basis.IDENTITY, bone_positions[i])
		rig.set_bone_rest(bone_index, rest)
	# BoneAttachment3D-driven segmented costume pieces. These are procedural
	# rig-driven parts (not a weighted skin); each segment follows its named bone.
	for part in [
		["UpperArm_L", "Left upper arm", 0.105, 0.43, Color("#8e6047")],
		["LowerArm_L", "Left forearm", 0.085, 0.38, Color("#8e6047")],
		["UpperArm_R", "Right upper arm", 0.105, 0.43, Color("#8e6047")],
		["LowerArm_R", "Right forearm", 0.085, 0.38, Color("#8e6047")],
		["UpperLeg_L", "Left trouser leg", 0.135, 0.48, Color("#4a3027")],
		["LowerLeg_L", "Left lower leg", 0.105, 0.43, Color("#4a3027")],
		["UpperLeg_R", "Right trouser leg", 0.135, 0.48, Color("#4a3027")],
		["LowerLeg_R", "Right lower leg", 0.105, 0.43, Color("#4a3027")]
	]:
		var attachment := BoneAttachment3D.new()
		attachment.name = str(part[0]) + "_Attachment"
		attachment.bone_name = str(part[0])
		rig.add_child(attachment)
		var segment := MeshInstance3D.new()
		segment.name = str(part[1])
		var segment_mesh := CapsuleMesh.new()
		segment_mesh.radius = float(part[2])
		segment_mesh.height = float(part[3])
		segment.mesh = segment_mesh
		segment.position.y = -float(part[3]) * 0.5
		segment.material_override = _mat(part[4])
		attachment.add_child(segment)

	rig.set_meta("rig_status", "procedural_bone_attached_segments")
	player.set_meta("humanoid_rig", rig.get_path_to(rig))

	# Cross-body sash and short shoulder cape.
	var sash := MeshInstance3D.new()
	var sash_mesh := BoxMesh.new()
	sash_mesh.size = Vector3(0.12, 0.95, 0.48)
	sash.mesh = sash_mesh
	sash.position = Vector3(0.18, 1.10, -0.18)
	sash.rotation.z = -0.28
	sash.material_override = _mat(Color("#c08b45"), 0.7, 0.1)
	player.add_child(sash)

	var cape := MeshInstance3D.new()
	var cape_mesh := BoxMesh.new()
	cape_mesh.size = Vector3(0.72, 0.92, 0.12)
	cape.mesh = cape_mesh
	cape.position = Vector3(0, 1.12, 0.25)
	cape.rotation.x = -0.12
	cape.material_override = _mat(Color("#3a2029"))
	player.add_child(cape)

	# Limb geometry is supplied only by the Skeleton3D BoneAttachment3D nodes above.
	# Do not add the old pivot limbs as well: that created doubled arms and legs.
	player_limbs.clear()

	# Small sheathed sword on the spy's left hip.
	var scabbard := MeshInstance3D.new()
	var scabbard_mesh := CylinderMesh.new()
	scabbard_mesh.top_radius = 0.035
	scabbard_mesh.bottom_radius = 0.055
	scabbard_mesh.height = 0.82
	scabbard.mesh = scabbard_mesh
	scabbard.position = Vector3(-0.38, 0.68, 0.02)
	scabbard.rotation.z = -0.28
	scabbard.material_override = _mat(Color("#292b2b"), 0.45, 0.35)
	player.add_child(scabbard)

	var guard := MeshInstance3D.new()
	var guard_mesh := BoxMesh.new()
	guard_mesh.size = Vector3(0.25, 0.045, 0.07)
	guard.mesh = guard_mesh
	guard.position = Vector3(-0.38, 1.08, 0.02)
	guard.material_override = _mat(Color("#bd9147"), 0.45, 0.4)
	player.add_child(guard)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.85
	player.add_child(collision)
	player.position = Vector3(0, 0, -11)
	add_child(player)

	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.68, 0)
	camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)
	player.add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.name = "Camera Collision Boom"
	arm.spring_length = 4.4
	arm.margin = 0.35
	arm.collision_mask = 1
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.position = Vector3.ZERO
	camera.fov = 72
	arm.add_child(camera)
	camera.current = true
	_install_production_human(player, false)

func _find_animation_player(root: Node) -> AnimationPlayer:
	for child in root.get_children():
		if child is AnimationPlayer:
			return child as AnimationPlayer
		var nested := _find_animation_player(child)
		if nested != null:
			return nested
	return null

func _install_production_human(target: Node3D, is_guard: bool) -> bool:
	var asset_path := "res://assets/characters/maratha_human_mobile.glb"
	if not ResourceLoader.exists(asset_path):
		return false
	var packed := load(asset_path) as PackedScene
	if packed == null:
		push_warning("Production human GLB could not be loaded; procedural fallback remains active.")
		return false
	var model := packed.instantiate() as Node3D
	if model == null:
		push_warning("Production human GLB root is not Node3D; procedural fallback remains active.")
		return false
	# Keep physics and camera nodes intact; hide only the temporary procedural visuals.
	for child in target.get_children():
		if child is CollisionShape3D or child == camera_pivot:
			continue
		if child is Node3D:
			child.visible = false
	model.name = "CC0 Rigged Human Character"
	model.position = Vector3.ZERO
	model.scale = Vector3.ONE
	target.add_child(model)
	target.set_meta("production_human_model", true)
	target.set_meta("production_human_source", "Grab3D Man Base Mesh — CC0 1.0")
	var animator := _find_animation_player(model)
	if not is_guard:
		player_animator = animator
	if animator != null:
		if is_guard and animator.has_animation("Walk"):
			animator.play("Walk")
	return true

func _update_production_player_animation() -> void:
	if player_animator == null:
		return
	var horizontal_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var wanted := "Run" if is_running else "Walk"
	if horizontal_speed > 0.35 and player_animator.has_animation(wanted):
		if player_animator.current_animation != wanted or not player_animator.is_playing():
			player_animator.play(wanted)
	elif player_animator.is_playing():
		player_animator.pause()

func _build_guards() -> void:
	for i in range(4):
		var g := Node3D.new()
		g.name = "Fort Guard %d" % (i+1)
		# Stylized low-cost human silhouette replaces the red capsule placeholder.
		var tunic := MeshInstance3D.new()
		var torso := CapsuleMesh.new()
		torso.radius = 0.29
		torso.height = 1.12
		tunic.mesh = torso
		tunic.position.y = 0.92
		tunic.material_override = _mat(Color("#554238"))
		g.add_child(tunic)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.19
		head_mesh.height = 0.38
		head.mesh = head_mesh
		head.position = Vector3(0,1.68,0)
		head.material_override = _mat(Color("#9b6a4c"))
		g.add_child(head)
		var turban := MeshInstance3D.new()
		var turban_mesh := SphereMesh.new()
		turban_mesh.radius = 0.22
		turban_mesh.height = 0.16
		turban.mesh = turban_mesh
		turban.position = Vector3(0,1.86,0)
		turban.material_override = _mat(Color("#b68b45"))
		g.add_child(turban)
		for side in [-1.0,1.0]:
			var arm := MeshInstance3D.new()
			var arm_mesh := CapsuleMesh.new()
			arm_mesh.radius = 0.085
			arm_mesh.height = 0.66
			arm.mesh = arm_mesh
			arm.position = Vector3(side*0.34,0.96,0)
			arm.rotation.z = side * -0.18
			arm.material_override = _mat(Color("#9b6a4c"))
			g.add_child(arm)
			var leg := MeshInstance3D.new()
			var leg_mesh := CapsuleMesh.new()
			leg_mesh.radius = 0.10
			leg_mesh.height = 0.62
			leg.mesh = leg_mesh
			leg.position = Vector3(side*0.14,0.28,0)
			leg.material_override = _mat(Color("#3b3029"))
			g.add_child(leg)
		var sash := MeshInstance3D.new()
		var sash_mesh := BoxMesh.new()
		sash_mesh.size = Vector3(0.52,0.12,0.34)
		sash.mesh = sash_mesh
		sash.position.y = 0.72
		sash.material_override = _mat(Color("#8c3f2f"))
		g.add_child(sash)
		g.position = [Vector3(-5,0,-3),Vector3(5,0,1),Vector3(0,0,13),Vector3(-14,0,0)][i]
		g.set_meta("origin",g.position)
		g.set_meta("phase",float(i)*1.7)
		add_child(g)
		_install_production_human(g, true)
		guards.append(g)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	# Camera touch is handled in _input so UI buttons do not swallow look gestures.
	layer.add_child(root)
	var top := PanelContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 72
	root.add_child(top)
	var v := VBoxContainer.new()
	top.add_child(v)
	status_label = Label.new()
	status_label.text = "EMPIRES  •  RAIGAD | SPY"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(status_label)
	suspicion_bar = ProgressBar.new()
	suspicion_bar.max_value = 100
	suspicion_bar.show_percentage = false
	v.add_child(suspicion_bar)
	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	message_label.offset_top = 80
	message_label.offset_left = 10
	message_label.offset_right = -10
	root.add_child(message_label)
	# Touch-first HUD: keep the movement pad on the left and compact action grid on the right.
	# The previous single horizontal row overflowed narrow Android screens.
	var stick_panel := PanelContainer.new()
	stick_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	stick_panel.offset_left = 12
	stick_panel.offset_top = -122
	stick_panel.offset_right = 142
	stick_panel.offset_bottom = -12
	var stick_style := StyleBoxFlat.new()
	stick_style.bg_color = Color(0.055, 0.075, 0.085, 0.72)
	stick_style.border_color = Color(0.72, 0.66, 0.52, 0.85)
	stick_style.set_border_width_all(2)
	stick_style.set_corner_radius_all(65)
	stick_panel.add_theme_stylebox_override("panel", stick_style)
	joystick_pad = stick_panel
	joystick_pad.gui_input.connect(_on_joystick_input)
	root.add_child(joystick_pad)
	var stick_hint := Label.new()
	stick_hint.text = "MOVE"
	stick_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stick_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stick_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick_panel.add_child(stick_hint)

	var actions := GridContainer.new()
	actions.columns = 3
	actions.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.offset_left = -226
	actions.offset_top = -166
	actions.offset_right = -8
	actions.offset_bottom = -8
	actions.add_theme_constant_override("h_separation", 5)
	actions.add_theme_constant_override("v_separation", 5)
	root.add_child(actions)
	_make_button("TAKE",actions,_on_interact)
	hide_button = _make_button("HIDE",actions,_on_hide)
	run_button = _make_button("RUN",actions,_on_run)
	jump_button = _make_button("JUMP",actions,_on_jump)
	climb_button = _make_button("CLIMB",actions,_on_climb)
	climb_button.visible = false
	disguise_button = _make_button("TRADER",actions,_on_disguise)
	replay_button = _make_button("REPLAY",actions,_on_replay)
	replay_button.visible = false
	var hint := Label.new()
	hint.text = "DRAG RIGHT SIDE TO ROTATE CAMERA"
	hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top = -190
	hint.offset_bottom = -168
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint)

func _make_button(caption: String, parent: Node, callback: Callable) -> Button:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(69,48)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _on_joystick_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and joystick_touch == -1:
			joystick_touch = event.index
			_update_stick(event.position)
		elif not event.pressed and event.index == joystick_touch:
			joystick_touch = -1
			move_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch:
		_update_stick(event.position)

func _update_stick(pos: Vector2) -> void:
	if joystick_pad == null:
		return
	# Touch positions are viewport-global; convert relative to the actual pad rectangle.
	# Using only half the panel size ignored its bottom-left screen offset.
	var pad_rect := joystick_pad.get_global_rect()
	var offset: Vector2 = pos - pad_rect.get_center()
	var radius: float = minf(pad_rect.size.x, pad_rect.size.y) * 0.38
	var distance := offset.length()
	if distance < radius * 0.12:
		move_vector = Vector2.ZERO
	else:
		move_vector = (offset / maxf(radius, 1.0)).limit_length(1.0)

func _input(event: InputEvent) -> void:
	_on_camera_input(event)

func _on_camera_input(event: InputEvent) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > viewport_size.x * 0.42 and event.position.y < viewport_size.y * 0.70:
			camera_touch = event.index
			last_camera_pos = event.position
		elif not event.pressed and event.index == camera_touch:
			camera_touch = -1
	elif event is InputEventScreenDrag and event.index == camera_touch:
		var delta_pos: Vector2 = event.position - last_camera_pos
		last_camera_pos = event.position
		camera_yaw -= delta_pos.x * 0.007
		camera_pitch = clampf(camera_pitch - delta_pos.y * 0.0045, -1.25, 0.32)
		camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var input := move_vector if joystick_touch != -1 else Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	climb_available = absf(player.position.x) < 8.5 and player.position.z < -26.0 and player.position.z > -29.5 and player.position.y < 2.5
	climb_button.visible = climb_available or is_climbing
	if is_climbing:
		jump_button.visible = false
		if input.length() > 1.0:
			input = input.normalized()
		# Move along the climb surface directly; wall collision blocks CharacterBody vertical motion.
		player.velocity = Vector3.ZERO
		player.position.x += input.x * 1.55 * delta
		player.position.y += -input.y * 2.15 * delta
		player.position.z = -29.0
		player.position.y = clampf(player.position.y, 0.0, 14.4)
		if player.position.y >= 14.35 and input.y < 0.0:
			player.position.y = 14.4
			player.position.z = -30.0
			is_climbing = false
			player.velocity = Vector3.ZERO
			climb_button.text = "CLIMB"
			_show_message("You reached the upper landing.")
		player.rotation.y = 0.0
		walk_clock += delta * 9.0
		if player_limbs.size() == 4:
			player_limbs[0].rotation.x = -0.95 + sin(walk_clock) * 0.45
			player_limbs[1].rotation.x = -0.95 - sin(walk_clock) * 0.45
			player_limbs[2].rotation.x = 0.35
			player_limbs[3].rotation.x = 0.35
		_animate_humanoid_rig(sin(walk_clock) * 0.55, true)
		_update_production_player_animation()
		return
	if input.length() > 1.0:
		input = input.normalized()
	jump_button.visible = true
	var speed := 2.4 if is_hidden else (6.0 if is_running else 4.0)
	var direction := Vector3(input.x,0,input.y).rotated(Vector3.UP,camera_yaw)
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	elif player.velocity.y < 0.0:
		# Only cancel downward velocity on landing; preserve positive jump impulse.
		player.velocity.y = 0.0
	player.move_and_slide()
	player.position.x = clampf(player.position.x, -24.5, 24.5)
	player.position.z = clampf(player.position.z, -45.0, 24.0)
	# Last-resort recovery if a future level edit creates a hole in the terrain.
	if player.global_position.y < -2.0:
		player.global_position = Vector3(0, 0.0, -11.0)
		player.velocity = Vector3.ZERO
		is_climbing = false
		_show_message("You were returned to safe ground.")
	if direction.length_squared() > 0.02:
		player.rotation.y = lerp_angle(player.rotation.y, atan2(-direction.x,-direction.z), delta*8.0)
		walk_clock += delta * (8.0 if is_running else 5.2)
	var swing := sin(walk_clock) * (0.58 if direction.length_squared() > 0.02 and not is_hidden else 0.025)
	if player_limbs.size() == 4:
		player_limbs[0].rotation.x = swing
		player_limbs[1].rotation.x = -swing
		player_limbs[2].rotation.x = -swing
		player_limbs[3].rotation.x = swing
	_animate_humanoid_rig(swing, false)
	_update_production_player_animation()

	var nearest_guard := INF
	for i in range(guards.size()):
		var g := guards[i]
		var phase: float = g.get_meta("phase")
		var origin: Vector3 = g.get_meta("origin")
		var next_position := origin + Vector3(sin(Time.get_ticks_msec()/1800.0+phase)*2.2,0,cos(Time.get_ticks_msec()/2400.0+phase)*1.8)
		var patrol_direction := next_position-g.position
		g.position = next_position
		if patrol_direction.length_squared() > 0.001:
			g.look_at(g.position+patrol_direction,Vector3.UP)
		nearest_guard = minf(nearest_guard,player.global_position.distance_to(g.global_position))
	var detection_radius := 3.0 if is_hidden else (6.5 if is_running else 5.0)
	if nearest_guard < detection_radius and not mission_done:
		var rate := 1.5 if disguise == "Trader" else 3.0
		if is_running: rate *= 1.8
		suspicion = minf(100.0,suspicion+delta*rate)
	else:
		suspicion = maxf(0.0,suspicion-delta*1.2)
	if suspicion >= 100.0 and not alarm:
		alarm = true
		_show_message("ALARM! Guards have identified you. Escape!")
	if not intel_found and player.global_position.distance_to(Vector3(-11,0,6)) < 2.5:
		_show_message("Dispatch located. Press TAKE to collect.")
	if intel_found and player.global_position.distance_to(Vector3(0,0,-16)) < 2.5 and not mission_done:
		mission_done = true
		replay_button.visible = true
		_show_message("MISSION COMPLETE — dispatch secured! Press REPLAY for another run.")
	suspicion_bar.value = suspicion
	status_label.text = "EMPIRES • %s • ALERT: %s" % [disguise.to_upper(),"ALARM" if alarm else ("SUSPICIOUS" if suspicion>35.0 else "CALM")]

func _animate_humanoid_rig(swing: float, climbing: bool) -> void:
	var rig := player.get_node_or_null("Spy_Humanoid_Skeleton") as Skeleton3D
	if rig == null:
		return
	var arm_swing := -0.7 if climbing else -swing * 0.85
	var leg_swing := 0.25 if climbing else swing * 0.9
	for bone_data in [
		["UpperArm_L", arm_swing], ["UpperArm_R", -arm_swing],
		["LowerArm_L", -0.25 if climbing else 0.0],
		["LowerArm_R", -0.25 if climbing else 0.0],
		["UpperLeg_L", leg_swing], ["UpperLeg_R", -leg_swing],
		["LowerLeg_L", 0.18 if climbing else maxf(0.0, -swing * 0.35)],
		["LowerLeg_R", 0.18 if climbing else maxf(0.0, swing * 0.35)]
	]:
		var bone_index := rig.find_bone(str(bone_data[0]))
		if bone_index >= 0:
			rig.set_bone_pose_rotation(bone_index, Quaternion(Vector3.RIGHT, float(bone_data[1])))

func _on_interact() -> void:
	if player.global_position.distance_to(Vector3(-11,0,6)) < 3.0 and not intel_found:
		intel_found = true
		_show_message("INTEL COLLECTED. Escape through the entrance gate.")
	elif player.global_position.distance_to(Vector3(0,0,-16)) < 3.0 and intel_found:
		mission_done = true
		replay_button.visible = true
		_show_message("MISSION COMPLETE! Press REPLAY for another run.")
	else:
		_show_message("Nothing to interact with nearby.")

func _on_replay() -> void:
	player.position = Vector3(0,0,-11)
	player.velocity = Vector3.ZERO
	camera_yaw = 0.0
	camera_pitch = -0.35
	camera_pivot.rotation = Vector3(camera_pitch,camera_yaw,0)
	intel_found = false
	mission_done = false
	is_climbing = false
	climb_button.text = "CLIMB"
	jump_button.visible = true
	alarm = false
	suspicion = 0.0
	is_hidden = false
	is_running = false
	disguise = "Trader"
	hide_button.text = "HIDE"
	run_button.text = "RUN"
	disguise_button.text = "TRADER"
	replay_button.visible = false
	for g in guards:
		g.position = g.get_meta("origin")
	_show_message("New run started. Find the sealed dispatch and escape.")



func _on_jump() -> void:
	if not is_climbing and player.is_on_floor():
		player.velocity.y = 5.6

func _on_climb() -> void:
	if is_climbing:
		is_climbing = false
		player.velocity = Vector3.ZERO
		climb_button.text = "CLIMB"
		_show_message("You let go of the rock face.")
	elif climb_available:
		is_climbing = true
		is_running = false
		is_hidden = false
		player.position.z = -29.0
		player.velocity = Vector3.ZERO
		climb_button.text = "LET GO"
		_show_message("Climbing: move the left joystick UP to climb, LEFT/RIGHT to traverse.")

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
