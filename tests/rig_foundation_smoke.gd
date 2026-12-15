extends SceneTree

func _initialize() -> void:
	call_deferred("_run_rig_tests")

func _run_rig_tests() -> void:
	var packed := load("res://Palace_Test.tscn") as PackedScene
	if packed == null:
		push_error("RIG_FAIL: main scene did not load")
		quit(1)
		return
	var game = packed.instantiate()
	root.add_child(game)
	await process_frame
	var rig := game.player.get_node_or_null("Spy_Humanoid_Skeleton") as Skeleton3D
	if rig == null:
		push_error("RIG_FAIL: Skeleton3D missing from player")
		quit(1)
		return
	var required := ["Root", "Spine", "Chest", "Neck", "Head", "UpperArm_L", "LowerArm_L", "UpperArm_R", "LowerArm_R", "UpperLeg_L", "LowerLeg_L", "UpperLeg_R", "LowerLeg_R"]
	for bone_name in required:
		if rig.find_bone(bone_name) < 0:
			push_error("RIG_FAIL: required bone missing: " + bone_name)
			quit(1)
			return
	if rig.get_bone_count() != required.size():
		push_error("RIG_FAIL: unexpected bone count")
		quit(1)
		return
	if not game.player.has_meta("humanoid_rig"):
		push_error("RIG_FAIL: player rig reference metadata missing")
		quit(1)
		return
	print("PASS: humanoid Skeleton3D has 13 named bones and player rig reference")
	print("EMPIRES_RIG_FOUNDATION_PASSED: skeleton, bone_names, player_reference")
	quit(0)
