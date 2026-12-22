extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	var giver_scene := load("res://scenes/world/quest_giver.tscn") as PackedScene
	var controller_scene := load("res://scenes/ui/npc_interaction_controller.tscn") as PackedScene
	failures += _expect("Required scenes load", player_scene != null and giver_scene != null and controller_scene != null, true)
	if player_scene == null or giver_scene == null or controller_scene == null:
		quit(1)
		return

	var player := player_scene.instantiate() as KaelController
	var giver := giver_scene.instantiate() as QuestGiver
	var controller := controller_scene.instantiate() as NPCInteractionController
	root.add_child(player)
	root.add_child(giver)
	root.add_child(controller)

	var opening := QuestDialogueNodeDefinition.new()
	opening.node_id = &"before_acceptance"
	opening.speaker_text = "You approach with caution. What do you say?"
	var answer := QuestDialogueChoiceDefinition.new()
	answer.choice_id = &"offer_help"
	answer.display_text = "Offer help, but ask what happened."
	answer.next_node_id = &"conversation_end"
	answer.relationship_changes = {"speaker": 12}
	answer.faction_influence_changes = {"archive_contact_placeholder": 7}
	answer.world_state_changes = {"scout_met_with_kindness": true}
	answer.consequence_flags = {"tone": "measured"}
	opening.choices = [answer]
	var ending := QuestDialogueNodeDefinition.new()
	ending.node_id = &"conversation_end"
	ending.speaker_text = "The stranger studies you, then explains the request."
	giver.pre_acceptance_dialogue = [opening, ending]

	controller.call("_open_dialogue", giver)
	var quest_id := String(giver.get_quests()[0].quest_id)
	failures += _expect("Intro conversation opens before quest acceptance", (controller.get("_overlay") as Control).visible, true)
	failures += _expect("Quest is not accepted when conversation begins", player.quest_progress.has(quest_id), false)
	failures += _expect("Intro dialogue node is stored", NPCDialogueProgressService.get_current_node(player, giver.npc_id, giver.pre_acceptance_dialogue).node_id, &"before_acceptance")

	var follow_up: QuestDefinition = giver.get_quests()[1]
	controller.call("_on_quest_selected", follow_up)
	controller.call("_on_accept_pressed")
	failures += _expect("Prerequisite-locked quest cannot be accepted through intro dialogue", player.quest_progress.has(String(follow_up.quest_id)), false)
	controller.call("_on_quest_selected", giver.get_quests()[0])

	controller.call("_close_dialogue")
	failures += _expect("Leave closes conversation", controller.get("_overlay").visible, false)
	failures += _expect("Leave does not accept quest", player.quest_progress.has(quest_id), false)
	controller.call("_open_dialogue", giver)
	failures += _expect("Leave preserves the unanswered dialogue node", NPCDialogueProgressService.get_current_node(player, giver.npc_id, giver.pre_acceptance_dialogue).node_id, &"before_acceptance")
	controller.call("_on_later_pressed")
	failures += _expect("Later closes conversation", controller.get("_overlay").visible, false)
	failures += _expect("Later does not accept quest", player.quest_progress.has(quest_id), false)
	controller.call("_open_dialogue", giver)
	failures += _expect("Later preserves the unanswered dialogue node", NPCDialogueProgressService.get_current_node(player, giver.npc_id, giver.pre_acceptance_dialogue).node_id, &"before_acceptance")

	controller.call("_on_pre_acceptance_choice_pressed", &"before_acceptance", &"offer_help")
	failures += _expect("Choice advances to terminal dialogue", NPCDialogueProgressService.get_current_node(player, giver.npc_id, giver.pre_acceptance_dialogue).node_id, &"conversation_end")
	failures += _expect("Terminal dialogue enables acceptance", NPCDialogueProgressService.is_complete(player, giver.npc_id, giver.pre_acceptance_dialogue), true)
	failures += _expect("NPC relationship consequence is applied", NPCRelationshipService.get_score(player, giver.npc_id), 12)
	failures += _expect("Faction influence consequence is applied", FactionInfluenceService.get_influence(player, &"archive_contact_placeholder"), 7)
	failures += _expect("World consequence is applied", WorldStateService.get_flag(player, &"scout_met_with_kindness"), true)
	failures += _expect("Dialogue-local consequence is stored", NPCDialogueProgressService.get_consequence_flag(player, giver.npc_id, &"tone"), "measured")
	failures += _expect("Choice cannot be applied twice", NPCDialogueProgressService.record_choice(player, giver.npc_id, giver.pre_acceptance_dialogue, &"before_acceptance", &"offer_help"), false)
	failures += _expect("Repeated choice does not duplicate relationship delta", NPCRelationshipService.get_score(player, giver.npc_id), 12)

	var snapshot := player.create_game_state()
	var serialized := snapshot.to_dictionary()
	failures += _expect("NPC dialogue is included in save data", serialized.get("npc_dialogue_progress", {}).has(String(giver.npc_id)), true)
	var restored := player_scene.instantiate() as KaelController
	root.add_child(restored)
	failures += _expect("NPC dialogue save restores", restored.restore_game_state(GameState.from_dictionary(serialized)), true)
	failures += _expect("Restored conversation remains complete", NPCDialogueProgressService.is_complete(restored, giver.npc_id, giver.pre_acceptance_dialogue), true)
	failures += _expect("Restored relationship is not replayed", NPCRelationshipService.get_score(restored, giver.npc_id), 12)
	failures += _expect("Restored faction influence is not replayed", FactionInfluenceService.get_influence(restored, &"archive_contact_placeholder"), 7)
	failures += _expect("Restored dialogue rejects the same choice", NPCDialogueProgressService.record_choice(restored, giver.npc_id, giver.pre_acceptance_dialogue, &"before_acceptance", &"offer_help"), false)

	controller.call("_on_accept_pressed")
	failures += _expect("Quest is accepted after conversation completion", player.quest_progress.has(quest_id), true)

	var legacy := GameState.from_dictionary({"schema_version": 9, "player_health": 70, "world_state_flags": {"legacy_fact": true}})
	failures += _expect("Schema v9 migrates to v10", legacy != null, true)
	if legacy != null:
		failures += _expect("Legacy v9 gets empty NPC dialogue history", legacy.npc_dialogue_progress.is_empty(), true)
		failures += _expect("Legacy v9 world flags survive migration", legacy.world_state_flags.get("legacy_fact"), true)

	player.queue_free()
	giver.queue_free()
	controller.queue_free()
	restored.queue_free()
	if failures == 0:
		print("NPC pre-acceptance dialogue tests passed.")
	else:
		push_error("NPC pre-acceptance dialogue tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
