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

	failures += _expect("Unset world flag returns default", WorldStateService.get_flag(player, &"gate_unsealed", false), false)
	failures += _expect("Unset world flag is not present", WorldStateService.has_flag(player, &"gate_unsealed"), false)
	failures += _expect("World flag accepts boolean values", WorldStateService.set_flag(player, &"gate_unsealed", true), true)
	failures += _expect("World flag accepts string values", WorldStateService.set_flag(player, &"route_hint", "north"), true)
	failures += _expect("World flag reads stored boolean", WorldStateService.get_flag(player, &"gate_unsealed"), true)
	failures += _expect("Matching world requirements pass", WorldStateService.requirements_met(player, {"gate_unsealed": true}), true)
	failures += _expect("Mismatched world requirements fail", WorldStateService.requirements_met(player, {"gate_unsealed": false}), false)
	failures += _expect("Unsafe world flag values are rejected", WorldStateService.set_flag(player, &"unsafe_payload", ["not", "json scalar"]), false)

	var quest := QuestDefinition.new()
	quest.quest_id = &"persistent_world_choice_test"
	var objective := QuestObjectiveDefinition.new()
	objective.objective_id = &"world_choice_objective"
	objective.event_type = &"interact"
	objective.target_id = &"choice_marker"
	objective.required_count = 1
	quest.objectives = [objective]
	var opening := QuestDialogueNodeDefinition.new()
	opening.node_id = &"world_choice"
	opening.speaker_text = "A decision that changes the world."
	var choice := QuestDialogueChoiceDefinition.new()
	choice.choice_id = &"open_route"
	choice.display_text = "Open the old route."
	choice.next_node_id = &"world_end"
	choice.world_state_changes = {"old_route_open": true, "route_keeper_state": "informed"}
	opening.choices = [choice]
	var ending := QuestDialogueNodeDefinition.new()
	ending.node_id = &"world_end"
	ending.speaker_text = "The route has changed."
	quest.dialogue_nodes = [opening, ending]
	failures += _expect("World consequence quest starts", QuestProgressService.start_quest(player, quest), true)
	failures += _expect("World-changing choice records", QuestProgressService.record_dialogue_choice(player, quest, &"world_choice", &"open_route"), true)
	failures += _expect("Dialogue choice persists boolean world flag", WorldStateService.get_flag(player, &"old_route_open"), true)
	failures += _expect("Dialogue choice persists string world flag", WorldStateService.get_flag(player, &"route_keeper_state"), "informed")
	failures += _expect("Dialogue choice cannot be replayed", QuestProgressService.record_dialogue_choice(player, quest, &"world_choice", &"open_route"), false)

	var gated_prop := QuestWorldInteractable.new()
	gated_prop.target_id = &"sealed_route_gate"
	gated_prop.one_time_per_player = false
	gated_prop.required_world_flags = {"old_route_open": true, "route_keeper_state": "informed"}
	gated_prop.world_state_changes_on_interact = {"route_gate_entered": true}
	root.add_child(gated_prop)
	failures += _expect("World prop unlocks after dialogue consequence", gated_prop.can_interact(player), true)
	failures += _expect("World prop interaction succeeds", gated_prop.interact(player), true)
	failures += _expect("World prop writes persistent consequence", WorldStateService.get_flag(player, &"route_gate_entered"), true)
	gated_prop.required_world_flags = {"old_route_open": false}
	failures += _expect("World prop closes when its required flag no longer matches", gated_prop.can_interact(player), false)

	var snapshot := player.create_game_state()
	var serialized := snapshot.to_dictionary()
	failures += _expect("New saves use schema v11", int(serialized.get("schema_version", 0)), 11)
	var restored := player_scene.instantiate() as KaelController
	root.add_child(restored)
	failures += _expect("Player restores world state snapshot", restored.restore_game_state(GameState.from_dictionary(serialized)), true)
	failures += _expect("World consequence survives save/load", WorldStateService.get_flag(restored, &"old_route_open"), true)
	failures += _expect("World interaction consequence survives save/load", WorldStateService.get_flag(restored, &"route_gate_entered"), true)

	var legacy := GameState.from_dictionary({"schema_version": 8, "player_health": 75, "npc_relationship_scores": {"scout_01": 25}, "faction_influence_scores": {"faction_placeholder": 40}})
	failures += _expect("Schema v8 save migrates", legacy != null, true)
	if legacy != null:
		failures += _expect("Legacy save preserves NPC relationship", int(legacy.npc_relationship_scores.get("scout_01", 0)), 25)
		failures += _expect("Legacy save preserves faction influence", int(legacy.faction_influence_scores.get("faction_placeholder", 0)), 40)
		failures += _expect("Legacy save defaults world flags to empty", legacy.world_state_flags.is_empty(), true)

	gated_prop.queue_free()
	player.queue_free()
	restored.queue_free()
	if failures == 0:
		print("Persistent world consequence tests passed.")
	else:
		push_error("Persistent world consequence tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
