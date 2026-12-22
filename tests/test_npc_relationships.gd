extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	failures += _expect("Kael scene loads", player_scene != null, true)
	if player_scene == null:
		quit(1)
		return
	var player := player_scene.instantiate() as KaelController
	root.add_child(player)

	failures += _expect("Unknown NPC starts neutral", NPCRelationshipService.get_disposition(player, &"scout_01"), &"neutral")
	failures += _expect("Unknown NPC starts at zero", NPCRelationshipService.get_score(player, &"scout_01"), 0)
	failures += _expect("Relationship increases with positive delta", NPCRelationshipService.adjust_score(player, &"scout_01", 22), 22)
	failures += _expect("Positive threshold becomes cordial", NPCRelationshipService.get_disposition(player, &"scout_01"), &"cordial")
	failures += _expect("Negative delta is applied", NPCRelationshipService.adjust_score(player, &"scout_01", -40), -18)
	failures += _expect("Negative threshold becomes wary", NPCRelationshipService.get_disposition(player, &"scout_01"), &"wary")
	failures += _expect("Score clamps at upper bound", NPCRelationshipService.adjust_score(player, &"scout_01", 500), 100)
	failures += _expect("Upper threshold becomes trusted", NPCRelationshipService.get_disposition(player, &"scout_01"), &"trusted")
	failures += _expect("Score clamps at lower bound", NPCRelationshipService.adjust_score(player, &"scout_01", -500), -100)
	failures += _expect("Lower threshold becomes hostile", NPCRelationshipService.get_disposition(player, &"scout_01"), &"hostile")
	failures += _expect("Empty NPC ID cannot create a relationship", NPCRelationshipService.adjust_score(player, &"", 50), 0)

	var quest := QuestDefinition.new()
	quest.quest_id = &"relationship_branch_test"
	var objective := QuestObjectiveDefinition.new()
	objective.objective_id = &"relationship_objective"
	objective.event_type = &"interact"
	objective.target_id = &"marker"
	objective.required_count = 1
	quest.objectives = [objective]
	var node := QuestDialogueNodeDefinition.new()
	node.node_id = &"choice_node"
	node.speaker_text = "A relationship test choice."
	var choice := QuestDialogueChoiceDefinition.new()
	choice.choice_id = &"support"
	choice.display_text = "Offer support."
	choice.next_node_id = &"end_node"
	choice.relationship_changes = {"speaker": 18, "archivist_placeholder": -12}
	node.choices = [choice]
	var end_node := QuestDialogueNodeDefinition.new()
	end_node.node_id = &"end_node"
	end_node.speaker_text = "The conversation ends."
	quest.dialogue_nodes = [node, end_node]
	failures += _expect("Relationship test quest starts", QuestProgressService.start_quest(player, quest), true)
	failures += _expect("Dialogue choice applies speaker and named NPC deltas", QuestProgressService.record_dialogue_choice(player, quest, &"choice_node", &"support", &"scout_01"), true)
	failures += _expect("Speaker-relative delta is applied", NPCRelationshipService.get_score(player, &"scout_01"), -82)
	failures += _expect("Named NPC delta is applied independently", NPCRelationshipService.get_score(player, &"archivist_placeholder"), -12)
	failures += _expect("Choice cannot apply relationship changes twice", QuestProgressService.record_dialogue_choice(player, quest, &"choice_node", &"support", &"scout_01"), false)
	failures += _expect("Repeated choice does not duplicate score", NPCRelationshipService.get_score(player, &"scout_01"), -82)

	var snapshot := player.create_game_state()
	var serialized := snapshot.to_dictionary()
	failures += _expect("New saves use schema v10", int(serialized.get("schema_version", 0)), 10)
	var restored := player_scene.instantiate() as KaelController
	root.add_child(restored)
	failures += _expect("Player restores relationship snapshot", restored.restore_game_state(GameState.from_dictionary(serialized)), true)
	failures += _expect("NPC relationship survives save/load", NPCRelationshipService.get_score(restored, &"scout_01"), -82)
	failures += _expect("Other NPC relationship survives save/load", NPCRelationshipService.get_score(restored, &"archivist_placeholder"), -12)

	var legacy := GameState.from_dictionary({"schema_version": 6, "player_health": 80, "interacted_world_ids": ["old_marker"]})
	failures += _expect("Schema v6 save migrates", legacy != null, true)
	if legacy != null:
		failures += _expect("Legacy save starts with no NPC relationship scores", legacy.npc_relationship_scores.is_empty(), true)
		failures += _expect("Legacy save preserves inspected world IDs", legacy.interacted_world_ids.has("old_marker"), true)

	player.queue_free()
	restored.queue_free()
	if failures == 0:
		print("NPC relationship tests passed.")
	else:
		push_error("NPC relationship tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
