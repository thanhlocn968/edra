extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	var interactable_scene := load("res://scenes/world/damaged_waymarker.tscn") as PackedScene
	var controller_scene := load("res://scenes/ui/npc_interaction_controller.tscn") as PackedScene
	failures += _expect("Kael scene loads", player_scene != null, true)
	failures += _expect("World interactable scene loads", interactable_scene != null, true)
	failures += _expect("Interaction controller scene loads", controller_scene != null, true)
	if player_scene == null or interactable_scene == null or controller_scene == null:
		quit(1)
		return

	var player := player_scene.instantiate() as KaelController
	var marker := interactable_scene.instantiate() as QuestWorldInteractable
	var controller := controller_scene.instantiate() as NPCInteractionController
	root.add_child(player)
	root.add_child(marker)
	root.add_child(controller)
	marker.global_position = player.global_position + Vector2(32.0, 0.0)
	await process_frame

	var quest := QuestDefinition.new()
	quest.quest_id = &"test_waymarker_inspection"
	var objective := QuestObjectiveDefinition.new()
	objective.objective_id = &"inspect_marker"
	objective.event_type = &"interact"
	objective.target_id = marker.target_id
	objective.required_count = 1
	objective.title = "Inspect the waymarker"
	quest.objectives = [objective]
	failures += _expect("Inspection quest starts", QuestProgressService.start_quest(player, quest), true)
	failures += _expect("Interactable joins world group", marker.is_in_group("quest_world_interactables"), true)
	failures += _expect("Nearby interactable is detected", controller.call("_find_nearest_world_interactable") == marker, true)
	controller.call("_process", 0.016)
	var prompt := controller.get("_prompt") as Label
	failures += _expect("Inspection prompt becomes visible", prompt.visible, true)
	failures += _expect("Prompt names the inspectable object", prompt.text.contains("INSPECT"), true)
	failures += _expect("Interaction emits objective event", marker.interact(player), true)
	failures += _expect("World interaction completes matching objective", QuestProgressService.is_quest_complete(player, quest), true)
	failures += _expect("One-time world object rejects repeated interaction", marker.interact(player), false)
	failures += _expect("One-time world object leaves interaction range list", controller.call("_find_nearest_world_interactable"), null)
	var inspection_snapshot: GameState = player.create_game_state()
	failures += _expect("Save schema v6 contains inspected object ID", inspection_snapshot.interacted_world_ids.has(String(marker.target_id)), true)
	var restored_player := player_scene.instantiate() as KaelController
	root.add_child(restored_player)
	failures += _expect("Player restores inspected object IDs", restored_player.restore_game_state(inspection_snapshot), true)
	var restored_marker := interactable_scene.instantiate() as QuestWorldInteractable
	root.add_child(restored_marker)
	failures += _expect("Inspection remains unavailable after save/load", restored_marker.can_interact(restored_player), false)
	failures += _expect("Restored player cannot emit duplicate inspection event", restored_marker.interact(restored_player), false)
	var legacy_v5 := GameState.from_dictionary({
		"schema_version": 5,
		"player_level": 1,
		"experience": 0,
		"player_health": 100,
		"inventory": {},
		"equipped_item_ids": {},
		"claimed_quest_ids": [],
		"quest_progress": {}
	})
	failures += _expect("Legacy schema v5 migrates", legacy_v5 != null, true)
	if legacy_v5 != null:
		failures += _expect("Legacy v5 defaults inspected world IDs to empty", legacy_v5.interacted_world_ids.size(), 0)
	failures += _expect("World inspection does not pause simulation", paused, false)

	player.queue_free()
	marker.queue_free()
	restored_marker.queue_free()
	restored_player.queue_free()
	controller.queue_free()
	if failures == 0:
		print("Quest world interaction tests passed.")
	else:
		push_error("Quest world interaction tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
