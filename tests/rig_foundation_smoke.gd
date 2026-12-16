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
	var attached_parts := 0
	for bone_name in ["UpperArm_L", "LowerArm_L", "UpperArm_R", "LowerArm_R", "UpperLeg_L", "LowerLeg_L", "UpperLeg_R", "LowerLeg_R"]:
		var attachment := rig.get_node_or_null(bone_name + "_Attachment") as BoneAttachment3D
		if attachment == null or attachment.bone_name != bone_name or attachment.get_child_count() == 0:
			push_error("RIG_FAIL: missing bone-attached limb segment: " + bone_name)
			quit(1)
			return
		attached_parts += 1
	if not game.player.has_meta("humanoid_rig"):
		push_error("RIG_FAIL: player rig reference metadata missing")
		quit(1)
		return
	game._animate_humanoid_rig(0.6, false)
	var upper_arm_index := rig.find_bone("UpperArm_L")
	if upper_arm_index < 0 or absf(rig.get_bone_pose_rotation(upper_arm_index).get_euler().x) < 0.1:
		push_error("RIG_FAIL: walking animation did not rotate upper arm bone")
		quit(1)
		return
	game._animate_humanoid_rig(0.5, true)
	if absf(rig.get_bone_pose_rotation(upper_arm_index).get_euler().x) < 0.1:
		push_error("RIG_FAIL: climbing animation did not pose upper arm bone")
		quit(1)
		return
	if OS.get_environment("EMPIRES_REQUIRE_HUMAN_ASSET") == "1":
		if not game.player.has_meta("production_human_model"):
			push_error("RIG_FAIL: production human GLB was not attached to player")
			quit(1)
			return
		if game.player_animator == null:
			push_error("RIG_FAIL: production human GLB has no AnimationPlayer")
			quit(1)
			return
		for clip in ["Walk", "Run"]:
			if not game.player_animator.has_animation(clip):
				push_error("RIG_FAIL: production human GLB missing animation clip: " + clip)
				quit(1)
				return
		for guard in game.guards:
			if not guard.has_meta("production_human_model"):
				push_error("RIG_FAIL: guard is missing production human GLB")
				quit(1)
				return
		print("PASS: skinned human GLB attached to player and all four guards; Walk/Run clips imported")
	print("PASS: 13-bone skeleton, 8 attached segments and walk/climb bone poses")
	print("EMPIRES_RIG_FOUNDATION_PASSED: skeleton, bone_names, player_reference, attached_segments, animations")
	quit(0)
