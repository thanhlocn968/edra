extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	failures += _expect("Kael scene loads for story fact tests", player_scene != null, true)
	if player_scene == null:
		quit(1)
		return
	var player := player_scene.instantiate() as KaelController
	root.add_child(player)

	failures += _expect("Unknown story fact is absent", StoryFactService.has_fact(player, &"fact_alpha"), false)
	failures += _expect("First reveal adds two facts", StoryFactService.reveal_facts(player, [&"fact_alpha", &"fact_beta"]), 2)
	failures += _expect("Duplicate reveal adds no facts", StoryFactService.reveal_facts(player, [&"fact_alpha"]), 0)
	failures += _expect("All required facts are present", StoryFactService.requirements_met(player, [&"fact_alpha", &"fact_beta"]), true)
	failures += _expect("Missing required fact blocks condition", StoryFactService.requirements_met(player, [&"fact_alpha", &"fact_missing"]), false)

	var intro := QuestDialogueNodeDefinition.new()
	intro.node_id = &"fact_intro"
	intro.speaker_text = "The evidence is clear."
	intro.required_fact_ids = [&"fact_alpha"]
	intro.revealed_fact_ids = [&"fact_gamma"]
	var choice := QuestDialogueChoiceDefinition.new()
	choice.choice_id = &"continue"
	choice.display_text = "Continue."
	choice.next_node_id = &"fact_reply"
	intro.choices = [choice]
	var reply := QuestDialogueNodeDefinition.new()
	reply.node_id = &"fact_reply"
	reply.speaker_text = "The next detail is now understood."
	reply.required_fact_ids = [&"fact_gamma"]
	var nodes: Array[QuestDialogueNodeDefinition] = [intro, reply]

	failures += _expect("NPC dialogue begins when first-node facts are known", NPCDialogueProgressService.begin(player, &"fact_npc", nodes), true)
	var current := NPCDialogueProgressService.get_current_node(player, &"fact_npc", nodes)
	failures += _expect("Reading a line reveals its authored facts", StoryFactService.has_fact(player, &"fact_gamma"), true)
	if current != null:
		failures += _expect("NPC choice advances to next node", NPCDialogueProgressService.record_choice(player, &"fact_npc", nodes, current.node_id, &"continue"), true)
	var next_node := NPCDialogueProgressService.get_current_node(player, &"fact_npc", nodes)
	failures += _expect("Next node becomes available after revealed fact", next_node != null and next_node.node_id == &"fact_reply", true)

	var quest := QuestDefinition.new()
	quest.quest_id = &"fact_gated_quest"
	var objective := QuestObjectiveDefinition.new()
	objective.objective_id = &"fact_objective"
	objective.event_type = &"interact"
	objective.target_id = &"fact_target"
	quest.objectives = [objective]
	var quest_node := QuestDialogueNodeDefinition.new()
	quest_node.node_id = &"quest_fact_node"
	quest_node.speaker_text = "This requires another discovery."
	quest_node.required_fact_ids = [&"fact_delta"]
	var quest_choice := QuestDialogueChoiceDefinition.new()
	quest_choice.choice_id = &"accept_truth"
	quest_choice.display_text = "Accept the truth."
	quest_node.choices = [quest_choice]
	quest.dialogue_nodes = [quest_node]
	failures += _expect("Fact-gated quest starts", QuestProgressService.start_quest(player, quest), true)
	failures += _expect("Quest dialogue stays hidden before required fact", QuestProgressService.get_current_dialogue_node(player, quest), null)
	StoryFactService.reveal_facts(player, [&"fact_delta"])
	failures += _expect("Quest dialogue appears after required fact", QuestProgressService.get_current_dialogue_node(player, quest) != null, true)
	failures += _expect("Quest dialogue choice records after fact gate opens", QuestProgressService.record_dialogue_choice(player, quest, &"quest_fact_node", &"accept_truth"), true)

	var snapshot := player.create_game_state()
	var serialized := snapshot.to_dictionary()
	failures += _expect("Story fact save uses schema v12", int(serialized.get("schema_version", 0)), 12)
	var restored_state := GameState.from_dictionary(serialized)
	failures += _expect("Story fact snapshot deserializes", restored_state != null, true)
	var restored_player := player_scene.instantiate() as KaelController
	root.add_child(restored_player)
	failures += _expect("Restored player accepts story fact snapshot", restored_player.restore_game_state(restored_state), true)
	failures += _expect("Story facts survive save/load", StoryFactService.has_fact(restored_player, &"fact_gamma"), true)
	failures += _expect("Quest dialogue progress survives save/load", restored_player.quest_progress.has("fact_gated_quest"), true)

	var legacy_v10 := GameState.from_dictionary({"schema_version": 10, "player_health": 65, "npc_dialogue_progress": {"old_npc": {"completed": true}}})
	failures += _expect("Schema v10 save migrates to current world-event schema", legacy_v10 != null and legacy_v10.schema_version == 12, true)
	if legacy_v10 != null:
		failures += _expect("Legacy save starts with an empty story fact registry", legacy_v10.story_fact_ids.is_empty(), true)
		failures += _expect("Legacy save starts with no triggered world events", legacy_v10.world_event_ids.is_empty(), true)

	player.queue_free()
	restored_player.queue_free()
	if failures == 0:
		print("Story fact service and save migration tests passed.")
	else:
		push_error("Story fact service tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
