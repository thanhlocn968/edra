extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	var giver_scene := load("res://scenes/world/quest_giver.tscn") as PackedScene
	var controller_scene := load("res://scenes/ui/npc_interaction_controller.tscn") as PackedScene
	failures += _expect("Kael scene loads", player_scene != null, true)
	failures += _expect("Quest giver scene loads", giver_scene != null, true)
	failures += _expect("NPC interaction controller loads", controller_scene != null, true)
	if player_scene == null or giver_scene == null or controller_scene == null:
		quit(1)
		return

	var player := player_scene.instantiate() as KaelController
	var giver := giver_scene.instantiate() as QuestGiver
	var controller := controller_scene.instantiate() as NPCInteractionController
	root.add_child(player)
	root.add_child(giver)
	root.add_child(controller)
	giver.global_position = player.global_position + Vector2(40.0, 0.0)
	await process_frame

	failures += _expect("E interaction action is registered", InputMap.has_action(NPCInteractionController.INTERACT_ACTION), true)
	failures += _expect("Quest giver joins discoverable group", giver.is_in_group("quest_givers"), true)
	failures += _expect("Nearby quest giver is detected", controller.call("_find_nearest_giver") == giver, true)
	controller.call("_open_dialogue", giver)
	var meeting_target := StringName("npc:" + String(giver.npc_id))
	failures += _expect("First NPC conversation is persisted as a world interaction", player.has_interacted_world_object(meeting_target), true)
	var meeting_events_before := QuestProgressService.record_event(player, &"interact", meeting_target)
	failures += _expect("Meeting event is not emitted again on repeated inspection", meeting_events_before, 0)
	controller.call("_close_dialogue")
	controller.call("_open_dialogue", giver)
	failures += _expect("Repeated conversation does not duplicate NPC meeting state", player.has_interacted_world_object(meeting_target), true)
	var overlay := controller.get("_overlay") as Control
	failures += _expect("NPC dialogue opens", overlay.visible, true)
	failures += _expect("NPC dialogue pauses world", paused, true)
	controller.call("_on_accept_pressed")
	failures += _expect("NPC accepts quest into player progress", player.quest_progress.has(String(giver.quest.quest_id)), true)
	failures += _expect("Accepted quest is active", String(player.quest_progress[String(giver.quest.quest_id)].get("status", "")), QuestProgressService.STATUS_ACTIVE)
	player.record_quest_event(&"defeat_enemy", &"ashen_husk")
	failures += _expect("Objective completion is recorded", QuestProgressService.is_quest_complete(player, giver.quest), true)
	controller.call("_on_turn_in_pressed")
	failures += _expect("NPC turn-in claims reward once", player.has_claimed_quest(giver.quest.quest_id), true)
	failures += _expect("NPC turn-in grants shard reward", player.inventory.get_quantity(&"ashen_shard") >= 5, true)
	var state: Dictionary = QuestProgressService.get_quest_progress(player, giver.quest.quest_id)
	failures += _expect("Turn-in changes quest state to rewarded", String(state.get("status", "")), QuestProgressService.STATUS_REWARDED)
	failures += _expect("NPC exposes multiple catalog quests", giver.get_quests().size(), 2)
	var follow_up := giver.get_quests()[1]
	controller.call("_on_quest_selected", follow_up)
	failures += _expect("NPC can select follow-up quest", controller.get("_selected_quest"), follow_up)
	failures += _expect("Follow-up quest is now accepted by prerequisite gate", QuestProgressService.can_start_quest(player, follow_up), true)
	controller.call("_on_accept_pressed")
	failures += _expect("NPC accepts selected follow-up quest", player.quest_progress.has(String(follow_up.quest_id)), true)
	player.record_quest_event(&"interact", &"damaged_waymarker")
	failures += _expect("NPC follow-up objective completes", QuestProgressService.is_quest_complete(player, follow_up), true)
	controller.call("_on_turn_in_pressed")
	failures += _expect("NPC can turn in selected follow-up quest", player.has_claimed_quest(follow_up.quest_id), true)
	controller.call("_close_dialogue")
	failures += _expect("NPC dialogue closes", overlay.visible, false)
	failures += _expect("NPC dialogue restores world pause state", paused, false)

	player.queue_free()
	giver.queue_free()
	controller.queue_free()
	if failures == 0:
		print("NPC quest interaction tests passed.")
	else:
		push_error("NPC quest interaction tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
