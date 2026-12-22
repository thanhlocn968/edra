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

	var quest := QuestDefinition.new()
	quest.quest_id = &"branching_test_quest"
	quest.display_name = "Branching Test"
	var objective := QuestObjectiveDefinition.new()
	objective.objective_id = &"test_objective"
	objective.event_type = &"defeat_enemy"
	objective.target_id = &"test_enemy"
	objective.required_count = 1
	quest.objectives = [objective]

	var opening := QuestDialogueNodeDefinition.new()
	opening.node_id = &"opening"
	opening.speaker_text = "A test dialogue with a meaningful decision."
	var honest := QuestDialogueChoiceDefinition.new()
	honest.choice_id = &"honest"
	honest.display_text = "Tell the truth."
	honest.next_node_id = &"honest_followup"
	honest.consequence_flags = {"trust_route": true, "route_name": "honest"}
	var guarded := QuestDialogueChoiceDefinition.new()
	guarded.choice_id = &"guarded"
	guarded.display_text = "Keep your answer guarded."
	guarded.next_node_id = &"guarded_followup"
	guarded.consequence_flags = {"trust_route": false, "route_name": "guarded"}
	opening.choices = [honest, guarded]

	var honest_followup := QuestDialogueNodeDefinition.new()
	honest_followup.node_id = &"honest_followup"
	honest_followup.speaker_text = "The honest route continues."
	var guarded_followup := QuestDialogueNodeDefinition.new()
	guarded_followup.node_id = &"guarded_followup"
	guarded_followup.speaker_text = "The guarded route continues."
	quest.dialogue_nodes = [opening, honest_followup, guarded_followup]

	var player := player_scene.instantiate() as KaelController
	root.add_child(player)
	failures += _expect("Quest starts with dialogue node", QuestProgressService.start_quest(player, quest), true)
	var current := QuestProgressService.get_current_dialogue_node(player, quest)
	failures += _expect("Opening node is current", current.node_id, &"opening")
	failures += _expect("Invalid node choice is rejected", QuestProgressService.record_dialogue_choice(player, quest, &"not_opening", &"honest"), false)
	failures += _expect("Valid branch choice is recorded", QuestProgressService.record_dialogue_choice(player, quest, &"opening", &"honest"), true)
	failures += _expect("Choice routes to correct follow-up node", QuestProgressService.get_current_dialogue_node(player, quest).node_id, &"honest_followup")
	failures += _expect("Boolean consequence flag is stored", QuestProgressService.get_consequence_flag(player, quest.quest_id, &"trust_route"), true)
	failures += _expect("String consequence flag is stored", QuestProgressService.get_consequence_flag(player, quest.quest_id, &"route_name"), "honest")
	failures += _expect("Choice cannot be recorded twice", QuestProgressService.record_dialogue_choice(player, quest, &"opening", &"guarded"), false)
	failures += _expect("Terminal dialogue node has no further choices", QuestProgressService.get_current_dialogue_node(player, quest).choices.size(), 0)

	var snapshot: GameState = player.create_game_state()
	var restored := player_scene.instantiate() as KaelController
	root.add_child(restored)
	failures += _expect("Player restores branching save", restored.restore_game_state(snapshot), true)
	failures += _expect("Branch flag survives save/load", QuestProgressService.get_consequence_flag(restored, quest.quest_id, &"route_name"), "honest")
	failures += _expect("Dialogue node survives save/load", QuestProgressService.get_current_dialogue_node(restored, quest).node_id, &"honest_followup")

	var invalid_quest := QuestDefinition.new()
	invalid_quest.quest_id = &"invalid_branch_quest"
	invalid_quest.objectives = [objective]
	var invalid_opening := QuestDialogueNodeDefinition.new()
	invalid_opening.node_id = &"bad_opening"
	invalid_opening.speaker_text = "Invalid destination."
	var invalid_choice := QuestDialogueChoiceDefinition.new()
	invalid_choice.choice_id = &"bad_choice"
	invalid_choice.display_text = "Go nowhere."
	invalid_choice.next_node_id = &"missing_node"
	invalid_opening.choices = [invalid_choice]
	invalid_quest.dialogue_nodes = [invalid_opening]
	failures += _expect("Quest with broken branch destination is rejected", QuestProgressService.start_quest(restored, invalid_quest), false)

	player.queue_free()
	restored.queue_free()
	if failures == 0:
		print("Quest dialogue branching tests passed.")
	else:
		push_error("Quest dialogue branching tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
