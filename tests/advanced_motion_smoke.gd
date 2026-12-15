extends SceneTree

func _initialize() -> void:
	call_deferred("_run_motion_tests")

func _run_motion_tests() -> void:
	var packed := load("res://Palace_Test.tscn") as PackedScene
	if packed == null:
		push_error("ADVANCED_MOTION_FAIL: main scene did not load")
		quit(1)
		return
	var game = packed.instantiate()
	root.add_child(game)
	await physics_frame
	await physics_frame

	# Verify actual character translation through the physics loop.
	game.player.position = Vector3(0, 0, -11)
	game.player.velocity = Vector3.ZERO
	game.joystick_touch = 1
	game.move_vector = Vector2(0, -1)
	var start_z: float = game.player.position.z
	for i in range(12):
		await physics_frame
	game.joystick_touch = -1
	game.move_vector = Vector2.ZERO
	if game.player.position.z >= start_z - 0.15:
		push_error("ADVANCED_MOTION_FAIL: joystick did not move player forward")
		quit(1)
		return
	print("PASS: joystick input moves player through physics")

	# Verify jump impulse is applied and produces upward movement.
	game.player.position = Vector3(0, 0, -11)
	game.player.velocity = Vector3.ZERO
	game.is_climbing = false
	for i in range(8):
		await physics_frame
	if not game.player.is_on_floor():
		push_error("ADVANCED_MOTION_FAIL: player did not settle on floor before jump test")
		quit(1)
		return
	var jump_start: float = game.player.position.y
	game._on_jump()
	for i in range(5):
		await physics_frame
	if game.player.position.y <= jump_start + 0.05:
		push_error("ADVANCED_MOTION_FAIL: jump did not move player upward")
		quit(1)
		return
	print("PASS: jump impulse produces upward movement")

	# Verify climb state and vertical traversal at the designated rock face.
	game.player.position = Vector3(0, 0, -28.0)
	game.player.velocity = Vector3.ZERO
	game.is_climbing = false
	for i in range(3):
		await physics_frame
	if not game.climb_available:
		push_error("ADVANCED_MOTION_FAIL: climb zone was not detected")
		quit(1)
		return
	game._on_climb()
	if not game.is_climbing:
		push_error("ADVANCED_MOTION_FAIL: climb action did not enter climb state")
		quit(1)
		return
	var climb_start: float = game.player.position.y
	game.joystick_touch = 2
	game.move_vector = Vector2(0, -1)
	for i in range(8):
		await physics_frame
	game.joystick_touch = -1
	game.move_vector = Vector2.ZERO
	if game.player.position.y <= climb_start + 0.05:
		push_error("ADVANCED_MOTION_FAIL: climbing input did not move player upward")
		quit(1)
		return
	print("PASS: climb state and initial vertical traversal")

	# Continue the climb to verify that the spy can actually reach the upper landing.
	game.joystick_touch = 2
	game.move_vector = Vector2(0, -1)
	for i in range(500):
		await physics_frame
	game.joystick_touch = -1
	game.move_vector = Vector2.ZERO
	if game.player.position.y < 14.0:
		push_error("ADVANCED_MOTION_FAIL: player could not reach the upper landing; y=" + str(game.player.position.y) + ", climbing=" + str(game.is_climbing))
		quit(1)
		return
	if game.is_climbing:
		push_error("ADVANCED_MOTION_FAIL: climb state did not finish at the upper landing")
		quit(1)
		return
	print("PASS: full climb reaches upper landing and exits climb state")
	print("EMPIRES_ADVANCED_MOTION_PASSED: joystick_motion, jump_physics, climb_traversal, upper_landing")
	quit(0)
