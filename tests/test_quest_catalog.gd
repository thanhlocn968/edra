extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var catalog := load("res://resources/quests/ashen_wastes_prototype_catalog.tres") as QuestCatalog
	failures += _expect("Prototype quest catalog loads", catalog != null, true)
	if catalog == null:
		quit(1)
		return
	var quests := catalog.get_quests()
	failures += _expect("Catalog exposes two quest definitions", quests.size(), 2)
	var first := catalog.get_quest(&"ashen_wastes_first_hunt")
	var second := catalog.get_quest(&"ashen_wastes_waymarker_inspection")
	failures += _expect("Catalog resolves First Hunt by stable ID", first != null, true)
	failures += _expect("Catalog resolves waymarker quest by stable ID", second != null, true)
	if first == null or second == null:
		quit(1)
		return
	failures += _expect("Follow-up quest declares First Hunt prerequisite", second.prerequisite_quest_ids.has(first.quest_id), true)

	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	var journal_scene := load("res://scenes/ui/quest_journal.tscn") as PackedScene
	var giver_scene := load("res://scenes/world/quest_giver.tscn") as PackedScene
	var player := player_scene.instantiate() as KaelController
	var journal := journal_scene.instantiate() as QuestJournal
	var giver := giver_scene.instantiate() as QuestGiver
	root.add_child(player)
	root.add_child(journal)
	root.add_child(giver)
	await process_frame

	failures += _expect("Quest giver exposes the catalog", giver.get_quests().size(), 2)
	failures += _expect("Follow-up quest is locked before First Hunt claim", QuestProgressService.can_start_quest(player, second), false)
	journal.call("_open_journal")
	var journal_content := journal.get("_content") as VBoxContainer
	var found_first := false
	var found_second := false
	for child in journal_content.get_children():
		if child is Label:
			found_first = found_first or child.text.contains(first.display_name.to_upper())
			found_second = found_second or child.text.contains(second.display_name.to_upper())
	failures += _expect("Journal renders First Hunt entry", found_first, true)
	failures += _expect("Journal renders follow-up quest entry", found_second, true)
	journal.call("_on_filter_pressed", &"locked")
	var locked_first := false
	var locked_second := false
	for child in journal_content.get_children():
		if child is Label:
			locked_first = locked_first or child.text.contains(first.display_name.to_upper())
			locked_second = locked_second or child.text.contains(second.display_name.to_upper())
	failures += _expect("Locked filter hides available quests", locked_first, false)
	failures += _expect("Locked filter shows prerequisite-locked quest", locked_second, true)
	journal.call("_on_filter_pressed", &"all")
	journal.call("_close_journal")

	failures += _expect("First Hunt can be accepted", QuestProgressService.start_quest(player, first), true)
	player.record_quest_event(&"defeat_enemy", &"ashen_husk")
	failures += _expect("First Hunt reward can be claimed", QuestRewardService.grant_reward(player, first), true)
	journal.call("_open_journal")
	journal.call("_on_filter_pressed", &"completed")
	var completed_first := false
	var completed_second := false
	for child in journal_content.get_children():
		if child is Label:
			completed_first = completed_first or child.text.contains(first.display_name.to_upper())
			completed_second = completed_second or child.text.contains(second.display_name.to_upper())
	failures += _expect("Claimed filter shows rewarded First Hunt", completed_first, true)
	failures += _expect("Claimed filter hides unclaimed follow-up", completed_second, false)
	journal.call("_close_journal")
	failures += _expect("Follow-up unlocks after reward claim", QuestProgressService.can_start_quest(player, second), true)
	failures += _expect("Follow-up can now be accepted", QuestProgressService.start_quest(player, second), true)
	failures += _expect("Waymarker interaction advances follow-up objective", player.record_quest_event(&"interact", &"damaged_waymarker"), 1)
	failures += _expect("Waymarker follow-up completes", QuestProgressService.is_quest_complete(player, second), true)
	failures += _expect("Waymarker reward can be claimed", QuestRewardService.grant_reward(player, second), true)
	failures += _expect("Second quest is marked claimed", player.has_claimed_quest(second.quest_id), true)
	failures += _expect("Claimed quest cannot be accepted a second time", QuestProgressService.can_start_quest(player, second), false)

	player.queue_free()
	journal.queue_free()
	giver.queue_free()
	if failures == 0:
		print("Quest catalog tests passed.")
	else:
		push_error("Quest catalog tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
