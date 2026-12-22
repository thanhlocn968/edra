extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	failures += _expect("Kael scene loads for world event tests", player_scene != null, true)
	if player_scene == null:
		quit(1)
		return
	var player := player_scene.instantiate() as KaelController
	root.add_child(player)

	var events: Array = [
		{
			"event_id": "event_marker_reveals_name",
			"content_status": "PROPOSED",
			"trigger_type": "interact",
			"target_type": "world_target",
			"target_id": "marker",
			"required_fact_ids": ["fact_gate"],
			"revealed_fact_ids": ["fact_revealed"]
		},
		{
			"event_id": "event_scout_met",
			"content_status": "PROPOSED",
			"trigger_type": "interact",
			"target_type": "npc",
			"target_id": "scout",
			"required_fact_ids": [],
			"revealed_fact_ids": ["fact_scout_met"]
		},
		{
			"event_id": "event_husk_defeated",
			"content_status": "PROPOSED",
			"trigger_type": "defeat_enemy",
			"target_type": "enemy",
			"target_id": "ashen_husk",
			"required_fact_ids": ["fact_gate"],
			"revealed_fact_ids": ["fact_husk_ended"]
		},
		{
			"event_id": "event_first_quest_claimed",
			"content_status": "PROPOSED",
			"trigger_type": "quest_completed",
			"target_type": "quest",
			"target_id": "quest_first_trace",
			"required_fact_ids": [],
			"revealed_fact_ids": ["fact_quest_claimed"]
		}
	]

	failures += _expect("Wrong target does not trigger event", WorldEventService.process_event(player, &"interact", &"world_target", &"other", events), 0)
	failures += _expect("Missing required fact blocks event", WorldEventService.process_event(player, &"interact", &"world_target", &"marker", events), 0)
	StoryFactService.reveal_facts(player, [&"fact_gate"])
	failures += _expect("Matching event triggers once", WorldEventService.process_event(player, &"interact", &"world_target", &"marker", events), 1)
	failures += _expect("Triggered event reveals story fact", StoryFactService.has_fact(player, &"fact_revealed"), true)
	failures += _expect("Event ID is persisted in player state", WorldEventService.has_triggered(player, &"event_marker_reveals_name"), true)
	failures += _expect("Repeated event does not reapply", WorldEventService.process_event(player, &"interact", &"world_target", &"marker", events), 0)

	failures += _expect("NPC-target event triggers", WorldEventService.process_event(player, &"interact", &"npc", &"scout", events), 1)
	failures += _expect("NPC event reveals meeting fact", StoryFactService.has_fact(player, &"fact_scout_met"), true)
	failures += _expect("Enemy defeat event triggers", WorldEventService.process_event(player, &"defeat_enemy", &"enemy", &"ashen_husk", events), 1)
	failures += _expect("Enemy defeat event reveals aftermath fact", StoryFactService.has_fact(player, &"fact_husk_ended"), true)
	failures += _expect("Quest completion event triggers", WorldEventService.process_event(player, &"quest_completed", &"quest", &"quest_first_trace", events), 1)
	failures += _expect("Quest completion event reveals its fact", StoryFactService.has_fact(player, &"fact_quest_claimed"), true)

	var snapshot := player.create_game_state()
	var serialized := snapshot.to_dictionary()
	failures += _expect("World event save uses schema v12", int(serialized.get("schema_version", 0)), 12)
	var restored_state := GameState.from_dictionary(serialized)
	var restored_player := player_scene.instantiate() as KaelController
	root.add_child(restored_player)
	failures += _expect("Restored player accepts world event snapshot", restored_player.restore_game_state(restored_state), true)
	failures += _expect("Triggered event survives save/load", WorldEventService.has_triggered(restored_player, &"event_marker_reveals_name"), true)
	failures += _expect("Triggered NPC event survives save/load", WorldEventService.has_triggered(restored_player, &"event_scout_met"), true)
	failures += _expect("Triggered enemy event survives save/load", WorldEventService.has_triggered(restored_player, &"event_husk_defeated"), true)
	failures += _expect("Triggered quest completion survives save/load", WorldEventService.has_triggered(restored_player, &"event_first_quest_claimed"), true)

	var legacy_v11 := GameState.from_dictionary({"schema_version": 11, "player_health": 70, "story_fact_ids": ["fact_old"]})
	failures += _expect("Schema v11 migrates to schema v12", legacy_v11 != null and legacy_v11.schema_version == 12, true)
	if legacy_v11 != null:
		failures += _expect("Schema v11 preserves story facts", legacy_v11.story_fact_ids.has("fact_old"), true)
		failures += _expect("Schema v11 has no previously triggered world events", legacy_v11.world_event_ids.is_empty(), true)

	player.queue_free()
	restored_player.queue_free()
	if failures == 0:
		print("World event runtime and save migration tests passed.")
	else:
		push_error("World event runtime tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
