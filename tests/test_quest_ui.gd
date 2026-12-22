extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	var journal_scene := load("res://scenes/ui/quest_journal.tscn") as PackedScene
	var tracker_scene := load("res://scenes/ui/quest_tracker_hud.tscn") as PackedScene
	failures += _expect("Kael scene loads", player_scene != null, true)
	failures += _expect("Quest journal scene loads", journal_scene != null, true)
	failures += _expect("Quest tracker HUD scene loads", tracker_scene != null, true)
	if player_scene == null or journal_scene == null or tracker_scene == null:
		quit(1)
		return

	var player := player_scene.instantiate() as KaelController
	var journal := journal_scene.instantiate() as QuestJournal
	var tracker := tracker_scene.instantiate() as QuestTrackerHUD
	root.add_child(player)
	root.add_child(journal)
	root.add_child(tracker)
	await process_frame

	failures += _expect("Journal registers J input", InputMap.has_action(QuestJournal.JOURNAL_ACTION), true)
	failures += _expect("Journal begins hidden", bool(journal.get("_is_open")), false)
	var quest := load("res://resources/quests/ashen_wastes_first_hunt.tres") as QuestDefinition
	failures += _expect("First Hunt resource loads", quest != null, true)
	if quest != null:
		failures += _expect("Journal quest can be accepted", QuestProgressService.start_quest(player, quest), true)
		tracker.call("_refresh")
		var tracker_panel := tracker.get("_panel") as Control
		var objective_list := tracker.get("_objectives") as VBoxContainer
		failures += _expect("Tracker becomes visible for active quest", tracker_panel.visible, true)
		failures += _expect("Tracker shows quest and objective", objective_list.get_child_count() >= 2, true)
		journal.call("_open_journal")
		var overlay := journal.get("_overlay") as Control
		failures += _expect("Journal opens", overlay.visible, true)
		failures += _expect("Journal pauses world", get_tree().paused, true)
		journal.call("_close_journal")
		failures += _expect("Journal closes", overlay.visible, false)
		failures += _expect("Journal restores pause state", get_tree().paused, false)
		player.record_quest_event(&"defeat_enemy", &"ashen_husk")
		tracker.call("_refresh")
		failures += _expect("Completed quest remains on tracker until reward claim", tracker_panel.visible, true)
		failures += _expect("Journal can grant completed quest reward", QuestRewardService.grant_reward(player, quest), true)
		tracker.call("_refresh")
		failures += _expect("Rewarded quest is removed from active tracker", tracker_panel.visible, false)

	player.queue_free()
	journal.queue_free()
	tracker.queue_free()
	if failures == 0:
		print("Quest journal and tracker HUD tests passed.")
	else:
		push_error("Quest journal and tracker HUD tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
