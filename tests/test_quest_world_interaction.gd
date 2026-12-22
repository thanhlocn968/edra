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
	failures += _expect("World inspection does not pause simulation", paused, false)

	player.queue_free()
	marker.queue_free()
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
