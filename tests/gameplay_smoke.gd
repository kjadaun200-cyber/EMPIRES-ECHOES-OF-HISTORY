extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("EMPIRES_TEST_FAIL: " + message)
		quit(1)

func _run_tests() -> void:
	var packed := load("res://Palace_Test.tscn") as PackedScene
	_check(packed != null, "main scene loads")
	if packed == null:
		return

	var game = packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	# Test 1: scene structure and required 3D resources.
	_check(game.player != null, "player exists")
	_check(game.camera_pivot != null, "camera pivot exists")
	_check(game.get_viewport().get_camera_3d() != null, "active 3D camera exists")
	_check(game.guards.size() == 4, "four guards exist")
	var mesh_nodes: Array = []
	_collect_meshes(game, mesh_nodes)
	_check(mesh_nodes.size() >= 40, "expected world/player/guard mesh instances")
	for mesh_node in mesh_nodes:
		_check(mesh_node.mesh != null, "mesh assigned: " + str(mesh_node.get_path()))
	_check(game.get_node_or_null("Maha Darwaza arch voussoir 00") != null, "segmented gateway arch exists")
	_check(game.get_node_or_null("Raigad corner bastion drum") != null, "rounded corner bastions exist")
	_check(game.get_node_or_null("Courtyard basalt paving slab") != null, "courtyard stone paving exists")
	var cliff_asset := game.get_node_or_null("Raigad Mountainside optimized asset") as Node3D
	var cliff_visual := game.get_node_or_null("Raigad optimized procedural cliff mesh") as MeshInstance3D
	if OS.get_environment("EMPIRES_REQUIRE_CLIFF_ASSET") == "1":
		_check(cliff_asset != null, "optimized external Mountainside GLB is integrated")
	if cliff_asset != null:
		var optimized_triangles := _count_mesh_triangles(cliff_asset)
		_check(optimized_triangles > 0 and optimized_triangles <= 65000, "optimized cliff stays within 65K triangles")
	else:
		_check(cliff_visual != null and cliff_visual.mesh != null, "procedural cliff fallback mesh exists")
		_check(cliff_visual != null and cliff_visual.mesh.get_surface_count() == 1, "fallback cliff is a single batched surface")
	var strata_count := 0
	var strata_are_visual_only := true
	for child in game.get_children():
		if child.name.begins_with("Cliff basalt strata"):
			strata_count += 1
			if not (child is MeshInstance3D):
				strata_are_visual_only = false
	_check(strata_count == 20, "cliff has 20 staggered basalt strata details")
	_check(strata_are_visual_only, "cliff strata add no collision bodies")
	var cliff_collision := _find_named_node(game, "Raigad cliff collision proxy") as StaticBody3D
	var has_box_collision := false
	if cliff_collision != null:
		for child in cliff_collision.get_children():
			if child is CollisionShape3D and child.shape is BoxShape3D:
				has_box_collision = true
	_check(cliff_collision != null, "cliff collision proxy body exists")
	_check(has_box_collision, "cliff keeps a simple climb collision proxy")
	_check(game.get_node_or_null("Front curtain wall left Body") != null, "left gateway wall segment exists")
	_check(game.get_node_or_null("Front curtain wall right Body") != null, "right gateway wall segment exists")
	# A ray through the middle of the gate must not hit a hidden full-width wall collider.
	await physics_frame
	var gate_ray := PhysicsRayQueryParameters3D.create(Vector3(0,1.2,-15.0), Vector3(0,1.2,-21.0))
	var gate_hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(gate_ray)
	_check(gate_hit.is_empty(), "Maha Darwaza passage is physically open")

	# Test 2: HUD and touch controls are wired.
	_check(game.status_label != null and game.suspicion_bar != null, "HUD status and suspicion bar exist")
	_check(game.joystick_pad != null, "joystick pad exists")
	_check(game.hide_button != null and game.run_button != null, "hide/run buttons exist")
	_check(game.jump_button != null and game.climb_button != null, "jump/climb buttons exist")
	_check(game.disguise_button != null and game.replay_button != null, "disguise/replay buttons exist")

	# Test 3: camera drag changes camera orientation and joystick vector stays bounded.
	var old_yaw: float = game.camera_yaw
	game.camera_touch = 7
	game.last_camera_pos = Vector2(400, 200)
	var drag := InputEventScreenDrag.new()
	drag.index = 7
	drag.position = Vector2(430, 210)
	game._on_camera_input(drag)
	_check(not is_equal_approx(game.camera_yaw, old_yaw), "camera drag rotates camera")
	# A downward right-side swipe must allow a steep upward look so the sky is visible.
	game.camera_touch = 8
	game.last_camera_pos = Vector2(500, 300)
	var look_up_drag := InputEventScreenDrag.new()
	look_up_drag.index = 8
	look_up_drag.position = Vector2(500, 520)
	game._on_camera_input(look_up_drag)
	_check(game.camera_pitch <= -1.0 and game.camera_pitch >= -1.25, "camera can tilt high enough to see the sky")
	_check(is_equal_approx(game.camera_pivot.rotation.x, game.camera_pitch), "sky-look pitch is applied to camera pivot")
	game.camera_touch = -1
	game.camera_pitch = -0.35
	game.camera_pivot.rotation.x = game.camera_pitch
	game._update_stick(Vector2(10000, 10000))
	_check(game.move_vector.length() <= 1.001, "joystick vector is clamped")
	var pad_center: Vector2 = game.joystick_pad.get_global_rect().get_center()
	var pad_radius: float = minf(game.joystick_pad.get_global_rect().size.x, game.joystick_pad.get_global_rect().size.y) * 0.38
	game._update_stick(pad_center + Vector2(pad_radius * 0.55, 0.0))
	_check(game.move_vector.x > 0.45 and absf(game.move_vector.y) < 0.1, "joystick uses screen-space pad coordinates")
	_check(is_equal_approx(game.camera_pivot.get_node("Camera Collision Boom").spring_length, 4.4), "camera boom keeps a close third-person follow distance")

	# Test 4: gameplay toggles and disguise cycle work.
	game._on_hide()
	_check(game.is_hidden, "hide toggles on")
	game._on_hide()
	_check(not game.is_hidden, "hide toggles off")
	game._on_run()
	_check(game.is_running, "run toggles on")
	game._on_run()
	_check(not game.is_running, "run toggles off")
	var old_disguise: String = game.disguise
	game._on_disguise()
	_check(game.disguise != old_disguise, "disguise cycles")

	# Gate-exit regression: the continuous outer approach floor must support the player.
	game.player.position = Vector3(0, 0, -22.0)
	game.player.velocity = Vector3.ZERO
	for frame in range(36):
		await physics_frame
	_check(game.player.position.y > -0.2 and game.player.is_on_floor(), "player stays on ground after leaving the Maha Darwaza")

	# Test 5: objective, escape and replay state transitions work.
	game.player.position = Vector3(-11, 0, 6)
	game._on_interact()
	_check(game.intel_found, "dispatch objective can be collected")
	game.player.position = Vector3(0, 0, -16)
	game._on_interact()
	_check(game.mission_done, "escape completes mission")
	game._on_replay()
	_check(not game.intel_found and not game.mission_done, "replay resets mission")
	_check(not game.is_hidden and not game.is_running, "replay resets movement states")

	print("EMPIRES_FIVE_TESTS_PASSED: scene_meshes, mobile_hud, camera_joystick, gameplay_actions, mission_replay")
	quit(0)

func _count_mesh_triangles(node: Node) -> int:
	var total := 0
	if node is MeshInstance3D and node.mesh != null:
		total += int(node.mesh.get_faces().size() / 3)
	for child in node.get_children():
		total += _count_mesh_triangles(child)
	return total

func _collect_meshes(node: Node, output: Array) -> void:
	if node is MeshInstance3D:
		output.append(node)
	for child in node.get_children():
		_collect_meshes(child, output)

func _find_named_node(node: Node, target_name: String) -> Node:
	if node.name == target_name:
		return node
	for child in node.get_children():
		var found := _find_named_node(child, target_name)
		if found != null:
			return found
	return null
