extends SceneTree

const ContentLoader := preload("res://scripts/narrative/chapter_content_loader.gd")
const PROPOSAL_PATH := "res://data/chapter_01/proposals/ashes_that_remember_proposal.json"

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var file := FileAccess.open(PROPOSAL_PATH, FileAccess.READ)
	failures += _expect("Chapter 01 proposal file opens", file != null, true)
	if file == null:
		quit(1)
		return
	var proposal: Variant = JSON.parse_string(file.get_as_text())
	failures += _expect("Chapter 01 proposal parses", proposal is Dictionary, true)
	if not proposal is Dictionary:
		quit(1)
		return

	var catalog := ContentLoader.build_quest_catalog(proposal, "en")
	var pilgrim_data: Dictionary = {}
	for npc in proposal.get("npcs", []):
		if str(npc.get("npc_id", "")) == "ch01.pilgrim":
			pilgrim_data = npc
	var pilgrim_dialogue := ContentLoader.build_npc_dialogue(pilgrim_data, proposal.get("localization", {}), "en")
	var decision: QuestDialogueNodeDefinition
	for node in pilgrim_dialogue:
		if node.node_id == &"witness_burden_decision":
			decision = node
			break
	failures += _expect("Three-way decision node loads", decision != null and decision.choices.size(), 3)
	if catalog == null or decision == null:
		quit(1)
		return
	var quest := catalog.get_quest(&"ch01_witness_burden")
	quest.dialogue_nodes = [decision]

	var branch_cases := [
		{"choice": &"fragment_disclose", "disposition": "disclosed", "pilgrim": 8, "scout": -4},
		{"choice": &"fragment_conceal", "disposition": "concealed", "pilgrim": -4, "scout": 8},
		{"choice": &"fragment_defer", "disposition": "deferred", "pilgrim": 0, "scout": 0}
	]
	for branch in branch_cases:
		var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
		var player := player_scene.instantiate() as KaelController
		root.add_child(player)
		for prerequisite_id in ["ch01_ashes_that_remember", "ashen_wastes_first_hunt", "ch01_voice_beneath_cinders", "ch01_missing_inscription"]:
			player.mark_quest_claimed(StringName(prerequisite_id))
		StoryFactService.reveal_facts(player, [&"fact_fragment_is_memory_bearing"])
		failures += _expect("Witness quest starts for branch " + str(branch["disposition"]), QuestProgressService.start_quest(player, quest), true)
		failures += _expect("Choice records for branch " + str(branch["disposition"]), QuestProgressService.record_dialogue_choice(player, quest, decision.node_id, branch["choice"], &"ch01.pilgrim"), true)
		failures += _expect("Disposition persists for branch " + str(branch["disposition"]), player.world_state_flags.get("ch01.fragment.disposition", ""), branch["disposition"])
		failures += _expect("Pilgrim relationship matches branch " + str(branch["disposition"]), NPCRelationshipService.get_score(player, &"ch01.pilgrim"), branch["pilgrim"])
		failures += _expect("Scout relationship matches branch " + str(branch["disposition"]), NPCRelationshipService.get_score(player, &"ch01.scout"), branch["scout"])
		failures += _expect("A decision cannot be applied twice", QuestProgressService.record_dialogue_choice(player, quest, decision.node_id, branch["choice"], &"ch01.pilgrim"), false)

		var saved := player.create_game_state()
		var restored := player_scene.instantiate() as KaelController
		root.add_child(restored)
		failures += _expect("Branch save restores", restored.restore_game_state(GameState.from_dictionary(saved.to_dictionary())), true)
		failures += _expect("Branch disposition survives save/load", restored.world_state_flags.get("ch01.fragment.disposition", ""), branch["disposition"])
		failures += _expect("Pilgrim relationship survives branch save/load", NPCRelationshipService.get_score(restored, &"ch01.pilgrim"), branch["pilgrim"])
		failures += _expect("Scout relationship survives branch save/load", NPCRelationshipService.get_score(restored, &"ch01.scout"), branch["scout"])
		var restored_progress := QuestProgressService.get_quest_progress(restored, &"ch01_witness_burden")
		var history: Array = restored_progress.get("choice_history", [])
		failures += _expect("Branch choice history survives save/load", history.size(), 1)
		player.queue_free()
		restored.queue_free()

	if failures == 0:
		print("Chapter 01 three-way decision branch tests passed.")
	else:
		push_error("Chapter 01 decision branch tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
