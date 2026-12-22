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

	failures += _expect("Faction influence defaults to zero", FactionInfluenceService.get_influence(player, &"faction_placeholder"), 0)
	failures += _expect("Zero influence is unnoticed", FactionInfluenceService.get_status(player, &"faction_placeholder"), &"unnoticed")
	failures += _expect("Positive influence is recorded", FactionInfluenceService.adjust_influence(player, &"faction_placeholder", 12), 12)
	failures += _expect("Low influence becomes noticed", FactionInfluenceService.get_status(player, &"faction_placeholder"), &"noticed")
	failures += _expect("Influence reaches recognized tier", FactionInfluenceService.adjust_influence(player, &"faction_placeholder", 13), 25)
	failures += _expect("Recognized tier is reported", FactionInfluenceService.get_status(player, &"faction_placeholder"), &"recognized")
	failures += _expect("Influence reaches influential tier", FactionInfluenceService.adjust_influence(player, &"faction_placeholder", 30), 55)
	failures += _expect("Influential tier is reported", FactionInfluenceService.get_status(player, &"faction_placeholder"), &"influential")
	failures += _expect("Influence reaches key contact tier", FactionInfluenceService.adjust_influence(player, &"faction_placeholder", 50), 100)
	failures += _expect("Key contact tier is reported", FactionInfluenceService.get_status(player, &"faction_placeholder"), &"key_contact")
	failures += _expect("Influence clamps at maximum", FactionInfluenceService.adjust_influence(player, &"faction_placeholder", 500), 100)
	failures += _expect("Negative delta cannot drop below zero", FactionInfluenceService.adjust_influence(player, &"faction_placeholder", -500), 0)
	failures += _expect("Empty faction ID is rejected", FactionInfluenceService.adjust_influence(player, &"", 40), 0)

	var quest := QuestDefinition.new()
	quest.quest_id = &"diplomatic_influence_test"
	var objective := QuestObjectiveDefinition.new()
	objective.objective_id = &"diplomatic_objective"
	objective.event_type = &"interact"
	objective.target_id = &"diplomatic_marker"
	objective.required_count = 1
	quest.objectives = [objective]
	var opening := QuestDialogueNodeDefinition.new()
	opening.node_id = &"diplomatic_choice"
	opening.speaker_text = "A diplomatic decision."
	var choice := QuestDialogueChoiceDefinition.new()
	choice.choice_id = &"offer_mediation"
	choice.display_text = "Offer independent mediation."
	choice.next_node_id = &"diplomatic_end"
	choice.faction_influence_changes = {"faction_placeholder": 17, "second_faction_placeholder": 8}
	opening.choices = [choice]
	var ending := QuestDialogueNodeDefinition.new()
	ending.node_id = &"diplomatic_end"
	ending.speaker_text = "The meeting ends."
	quest.dialogue_nodes = [opening, ending]
	failures += _expect("Diplomatic test quest starts", QuestProgressService.start_quest(player, quest), true)
	failures += _expect("Dialogue choice applies independent faction influence", QuestProgressService.record_dialogue_choice(player, quest, &"diplomatic_choice", &"offer_mediation"), true)
	failures += _expect("Choice delta applies to first faction", FactionInfluenceService.get_influence(player, &"faction_placeholder"), 17)
	failures += _expect("Choice delta applies independently to second faction", FactionInfluenceService.get_influence(player, &"second_faction_placeholder"), 8)
	failures += _expect("Repeated dialogue choice is rejected", QuestProgressService.record_dialogue_choice(player, quest, &"diplomatic_choice", &"offer_mediation"), false)
	failures += _expect("Repeated choice cannot farm influence", FactionInfluenceService.get_influence(player, &"faction_placeholder"), 17)

	var snapshot := player.create_game_state()
	var serialized := snapshot.to_dictionary()
	failures += _expect("New saves use schema v11", int(serialized.get("schema_version", 0)), 11)
	var restored := player_scene.instantiate() as KaelController
	root.add_child(restored)
	failures += _expect("Player restores faction influence snapshot", restored.restore_game_state(GameState.from_dictionary(serialized)), true)
	failures += _expect("Faction influence survives save/load", FactionInfluenceService.get_influence(restored, &"faction_placeholder"), 17)
	failures += _expect("Second faction influence survives save/load", FactionInfluenceService.get_influence(restored, &"second_faction_placeholder"), 8)

	var legacy := GameState.from_dictionary({"schema_version": 7, "player_health": 70, "npc_relationship_scores": {"scout_01": 35}})
	failures += _expect("Schema v7 save migrates", legacy != null, true)
	if legacy != null:
		failures += _expect("Legacy v7 retains NPC relationship", int(legacy.npc_relationship_scores.get("scout_01", 0)), 35)
		failures += _expect("Legacy v7 starts with no faction influence", legacy.faction_influence_scores.is_empty(), true)

	var journal_scene := load("res://scenes/ui/quest_journal.tscn") as PackedScene
	var journal := journal_scene.instantiate() as QuestJournal
	root.add_child(journal)
	journal.call("_add_faction_influence_section", restored)
	var journal_content := journal.get("_content") as VBoxContainer
	var rendered_faction := false
	for child in journal_content.get_children():
		if child is Label and child.text.contains("FACTION_PLACEHOLDER"):
			rendered_faction = true
	failures += _expect("Journal renders independent faction influence", rendered_faction, true)

	player.queue_free()
	restored.queue_free()
	journal.queue_free()
	if failures == 0:
		print("Faction influence tests passed.")
	else:
		push_error("Faction influence tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
