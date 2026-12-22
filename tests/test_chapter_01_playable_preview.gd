extends SceneTree

const PreviewScene := preload("res://scenes/chapter_01_proposal_preview.tscn")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var preview := PreviewScene.instantiate() as Chapter01ProposalPreview
	failures += _expect("Proposal preview scene instantiates", preview != null, true)
	if preview == null:
		quit(1)
		return
	root.add_child(preview)
	await process_frame
	failures += _expect("Proposal preview bootstrap has no error", preview.get("_preview_error"), "")
	var world := preview.get_node_or_null("PrototypeWorld") as Node2D
	failures += _expect("Prototype world is present", world != null, true)
	if world != null:
		failures += _expect("Layered Ashen Wastes blockout is present", world.get_node_or_null("AshenWastesEnvironment") != null, true)
		var old_background := world.get_node_or_null("Background") as CanvasItem
		var old_ground_visual := world.get_node_or_null("GroundVisual") as CanvasItem
		failures += _expect("Prototype flat background is hidden", old_background == null or not old_background.visible, true)
		failures += _expect("Prototype flat ground visual is hidden", old_ground_visual == null or not old_ground_visual.visible, true)
	if world == null:
		preview.queue_free()
		quit(1)
		return

	var players := get_nodes_in_group("player")
	failures += _expect("Kael is present in preview", players.size(), 1)
	var player := players[0] as KaelController if not players.is_empty() else null
	var scout := world.get_node_or_null("QuestGiver") as QuestGiver
	var pilgrim := world.get_node_or_null("Pilgrim") as QuestGiver
	failures += _expect("Scout proposal identity is bound", scout != null and scout.npc_id == &"ch01.scout", true)
	failures += _expect("Pilgrim proposal identity is bound", pilgrim != null and pilgrim.npc_id == &"ch01.pilgrim", true)
	failures += _expect("Scout receives three proposed quests", scout.get_quests().size() if scout != null else 0, 3)
	failures += _expect("Pilgrim receives two proposed quests", pilgrim.get_quests().size() if pilgrim != null else 0, 2)
	failures += _expect("Scout first-contact dialogue is connected", scout.pre_acceptance_dialogue.size() if scout != null else 0, 5)
	failures += _expect("Pilgrim first-contact dialogue is connected", pilgrim.pre_acceptance_dialogue.size() if pilgrim != null else 0, 2)
	if player != null and scout != null and pilgrim != null:
		failures += _expect("Pilgrim conversation is blocked before inscription evidence", NPCDialogueProgressService.begin(player, pilgrim.npc_id, pilgrim.pre_acceptance_dialogue), false)
		failures += _expect("Scout conversation can begin without prior facts", NPCDialogueProgressService.begin(player, scout.npc_id, scout.pre_acceptance_dialogue), true)
		NPCDialogueProgressService.get_current_node(player, scout.npc_id, scout.pre_acceptance_dialogue)
		failures += _expect("Scout dialogue reveals Ashen Husk fact", StoryFactService.has_fact(player, &"fact_ashen_husk_hunts_near_marker"), true)
		scout.conversation_started.emit(player, scout.npc_id)
		failures += _expect("Scout meeting world event is recorded", WorldEventService.has_triggered(player, &"ch01_event_scout_met"), true)
		var triggered_before_repeat := player.world_event_ids.size()
		scout.conversation_started.emit(player, scout.npc_id)
		failures += _expect("Repeated Scout conversation does not duplicate world event", player.world_event_ids.size(), triggered_before_repeat)

	var journal := world.get_node_or_null("QuestJournal") as QuestJournal
	failures += _expect("Quest Journal receives all five proposal quests", journal._catalog.get_quests().size() if journal != null and journal._catalog != null else 0, 5)
	var save_manager := world.get_node_or_null("SaveManager") as SaveManager
	failures += _expect("Preview SaveManager exists", save_manager != null, true)
	if save_manager != null:
		failures += _expect("Preview uses isolated primary save", save_manager.save_path, "user://elyndra_ch01_proposal_preview_save.json")
		failures += _expect("Preview uses isolated backup save", save_manager.backup_path, "user://elyndra_ch01_proposal_preview_save.backup.json")
		failures += _expect("Preview uses isolated temporary save", save_manager.temp_path, "user://elyndra_ch01_proposal_preview_save.tmp")

	var target_ids := {}
	for node in get_nodes_in_group("quest_world_interactables"):
		if node is QuestWorldInteractable:
			target_ids[String(node.target_id)] = node
	for target_id in ["ch01.damaged_waymarker", "ch01.echo_site", "ch01.inscription_trace_a", "ch01.inscription_trace_b", "ch01.inscription_trace_c", "ch01.memory_fragment"]:
		failures += _expect("Preview target exists: " + target_id, target_ids.has(target_id), true)

	if player != null and scout != null and pilgrim != null:
		var all_quests := journal._catalog as QuestCatalog
		var q1 := all_quests.get_quest(&"ch01_ashes_that_remember")
		var q2 := all_quests.get_quest(&"ashen_wastes_first_hunt")
		var q3 := all_quests.get_quest(&"ch01_voice_beneath_cinders")
		var q4 := all_quests.get_quest(&"ch01_missing_inscription")
		var q5 := all_quests.get_quest(&"ch01_witness_burden")

		failures += _expect("Quest 1 starts", QuestProgressService.start_quest(player, q1), true)
		failures += _expect("Waymarker interaction advances Quest 1", (target_ids["ch01.damaged_waymarker"] as QuestWorldInteractable).interact(player), true)
		failures += _expect("Quest 1 reward can be claimed", QuestRewardService.grant_reward(player, q1), true)
		failures += _expect("Quest-completion world event is recorded after reward claim", WorldEventService.has_triggered(player, &"ch01_event_waymarker_claimed"), true)
		failures += _expect("Quest-completion event reveals damaged inscription fact", StoryFactService.has_fact(player, &"fact_waymarker_inscription_is_damaged"), true)

		failures += _expect("Quest 2 unlocks after Quest 1 reward", QuestProgressService.can_start_quest(player, q2), true)
		for enemy in get_nodes_in_group("enemies"):
			enemy.queue_free()
		await process_frame
		failures += _expect("Quest 2 starts", QuestProgressService.start_quest(player, q2), true)
		await process_frame
		failures += _expect("Preview restores Ashen Husk if it was defeated before the hunt", get_nodes_in_group("enemies").size(), 1)
		for enemy in get_nodes_in_group("enemies"):
			enemy.queue_free()
		player.record_quest_event(&"defeat_enemy", &"ashen_husk")
		failures += _expect("Ashen Husk event completes Quest 2", QuestProgressService.is_quest_complete(player, q2), true)
		failures += _expect("Ashen Husk world event is recorded", WorldEventService.has_triggered(player, &"ch01_event_husk_defeated"), true)
		failures += _expect("Ashen Husk world event reveals post-hunt fact", StoryFactService.has_fact(player, &"fact_husk_threat_ended"), true)
		failures += _expect("Quest 2 reward can be claimed", QuestRewardService.grant_reward(player, q2), true)

		failures += _expect("Quest 3 starts after the hunt", QuestProgressService.start_quest(player, q3), true)
		var after_hunt_dialogue := QuestProgressService.get_current_dialogue_node(player, q3)
		failures += _expect("Post-hunt Scout dialogue unlocks after enemy defeat event", after_hunt_dialogue != null and after_hunt_dialogue.node_id == &"scout_after_hunt", true)
		if after_hunt_dialogue != null:
			failures += _expect("Post-hunt Scout dialogue choice records", QuestProgressService.record_dialogue_choice(player, q3, after_hunt_dialogue.node_id, &"scout_after_hunt_end", &"ch01.scout"), true)
		failures += _expect("Echo site advances Quest 3", (target_ids["ch01.echo_site"] as QuestWorldInteractable).interact(player), true)
		failures += _expect("Echo site reveals broken voice fact", StoryFactService.has_fact(player, &"fact_echo_contains_a_broken_voice"), true)
		failures += _expect("Echo site reveals memory-bearing fragment fact", StoryFactService.has_fact(player, &"fact_fragment_is_memory_bearing"), true)
		failures += _expect("Echo world event is recorded after its prerequisite fact", WorldEventService.has_triggered(player, &"ch01_event_echo_heard"), true)
		failures += _expect("Quest 3 reward can be claimed", QuestRewardService.grant_reward(player, q3), true)

		failures += _expect("Quest 4 starts after the echo", QuestProgressService.start_quest(player, q4), true)
		for target_id in ["ch01.inscription_trace_a", "ch01.inscription_trace_b", "ch01.inscription_trace_c"]:
			failures += _expect("Quest 4 trace advances: " + target_id, (target_ids[target_id] as QuestWorldInteractable).interact(player), true)
			if target_id == "ch01.inscription_trace_a":
				failures += _expect("First inscription trace reveals missing name fact", StoryFactService.has_fact(player, &"fact_inscription_name_is_missing"), true)
				failures += _expect("Inscription world event is recorded", WorldEventService.has_triggered(player, &"ch01_event_inscription_examined"), true)
				failures += _expect("Pilgrim conversation unlocks after inscription evidence", NPCDialogueProgressService.begin(player, pilgrim.npc_id, pilgrim.pre_acceptance_dialogue), true)
				var first_pilgrim_node := NPCDialogueProgressService.get_current_node(player, pilgrim.npc_id, pilgrim.pre_acceptance_dialogue)
				failures += _expect("Pilgrim first line reveals record-seeking fact", StoryFactService.has_fact(player, &"fact_pilgrim_seeks_a_record"), true)
				if first_pilgrim_node != null:
					failures += _expect("Pilgrim asks about the record", NPCDialogueProgressService.record_choice(player, pilgrim.npc_id, pilgrim.pre_acceptance_dialogue, first_pilgrim_node.node_id, &"pilgrim_ask_record"), true)
					var reply_node := NPCDialogueProgressService.get_current_node(player, pilgrim.npc_id, pilgrim.pre_acceptance_dialogue)
					if reply_node != null:
						failures += _expect("Pilgrim record reply is now available", reply_node.node_id, &"pilgrim_record_reply")
						failures += _expect("Pilgrim first-contact conversation completes", NPCDialogueProgressService.record_choice(player, pilgrim.npc_id, pilgrim.pre_acceptance_dialogue, reply_node.node_id, &"pilgrim_record_end"), true)
		var interaction_controller := world.get_node_or_null("NPCInteractionController") as NPCInteractionController
		player.global_position = pilgrim.global_position
		if interaction_controller != null:
			interaction_controller.call("_open_dialogue", pilgrim)
			interaction_controller.call("_close_dialogue")
		failures += _expect("Pilgrim meeting event completes Quest 4 through real NPC interaction", QuestProgressService.is_quest_complete(player, q4), true)
		failures += _expect("Quest 4 reward can be claimed", QuestRewardService.grant_reward(player, q4), true)

		failures += _expect("Quest 5 starts after the inscription", QuestProgressService.start_quest(player, q5), true)
		failures += _expect("Quest 5 decision is available after echo fact was discovered", QuestProgressService.get_current_dialogue_node(player, q5) != null, true)
		var decision := q5.dialogue_nodes[0] if not q5.dialogue_nodes.is_empty() else null
		failures += _expect("Quest 5 exposes three-way decision", decision != null and decision.choices.size() == 3, true)
		if decision != null:
			failures += _expect("Disclose choice is recorded", QuestProgressService.record_dialogue_choice(player, q5, decision.node_id, &"fragment_disclose", &"ch01.pilgrim"), true)
			failures += _expect("Disclose choice persists fragment disposition", player.world_state_flags.get("ch01.fragment.disposition", ""), "disclosed")
			failures += _expect("Disclose choice changes Pilgrim relationship", NPCRelationshipService.get_score(player, &"ch01.pilgrim"), 8)
		failures += _expect("Memory fragment completes Quest 5", (target_ids["ch01.memory_fragment"] as QuestWorldInteractable).interact(player), true)
		failures += _expect("Quest 5 reward can be claimed", QuestRewardService.grant_reward(player, q5), true)

	preview.queue_free()
	await process_frame
	if failures == 0:
		print("Chapter 01 playable proposal preview tests passed.")
	else:
		push_error("Chapter 01 playable proposal preview tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
