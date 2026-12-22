extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var quest := load("res://resources/quests/ashen_wastes_first_hunt.tres") as QuestDefinition
	failures += _expect("First Hunt quest resource loads", quest != null, true)
	if quest == null:
		quit(1)
		return
	failures += _expect("Quest has stable ID", quest.quest_id, &"ashen_wastes_first_hunt")
	failures += _expect("First Hunt has one provisional objective", quest.objectives.size(), 1)
	failures += _expect("Quest grants five Ashen Shards", quest.reward_item_quantity, 5)
	failures += _expect("Quest grants 40 experience", quest.experience_reward, 40)

	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	failures += _expect("Kael scene loads", player_scene != null, true)
	if player_scene != null:
		var player := player_scene.instantiate() as KaelController
		root.add_child(player)
		var initial_shards: int = player.inventory.get_quantity(&"ashen_shard")
		var initial_xp: int = player.experience
		failures += _expect("Quest can be accepted once", QuestProgressService.start_quest(player, quest), true)
		failures += _expect("Duplicate quest acceptance is rejected", QuestProgressService.start_quest(player, quest), false)
		failures += _expect("Reward is blocked before objectives complete", QuestRewardService.grant_reward(player, quest), false)
		failures += _expect("Wrong event does not advance objective", player.record_quest_event(&"collect_item", &"ashen_shard"), 0)
		failures += _expect("Matching enemy defeat advances objective", player.record_quest_event(&"defeat_enemy", &"ashen_husk"), 1)
		failures += _expect("Quest completes after required objective", QuestProgressService.is_quest_complete(player, quest), true)
		failures += _expect("Completed objective ignores duplicate events", player.record_quest_event(&"defeat_enemy", &"ashen_husk"), 0)

		var snapshot: GameState = player.create_game_state()
		failures += _expect("Objective progress is included in save", snapshot.quest_progress.has(String(quest.quest_id)), true)
		var restored := player_scene.instantiate() as KaelController
		root.add_child(restored)
		failures += _expect("Player restores objective progress", restored.restore_game_state(snapshot), true)
		failures += _expect("Quest remains complete after restore", QuestProgressService.is_quest_complete(restored, quest), true)
		failures += _expect("Completed quest reward grants", QuestRewardService.grant_reward(restored, quest), true)
		failures += _expect("Five shards added", restored.inventory.get_quantity(&"ashen_shard"), initial_shards + 5)
		failures += _expect("Forty XP added", restored.experience, initial_xp + 40)
		var duplicate: bool = QuestRewardService.grant_reward(restored, quest)
		failures += _expect("Reward cannot be claimed twice", duplicate, false)
		failures += _expect("Reward status is persisted in runtime state", QuestProgressService.get_quest_progress(restored, quest.quest_id).get("status"), QuestProgressService.STATUS_REWARDED)

		var gained_levels: int = restored.add_experience(60)
		failures += _expect("100 total XP reaches level two", restored.player_level, 2)
		failures += _expect("XP overflow is retained", restored.experience, 0)
		failures += _expect("XP gain reports one level", gained_levels, 1)
		var claimed_snapshot: GameState = restored.create_game_state()
		var restored_again := player_scene.instantiate() as KaelController
		root.add_child(restored_again)
		restored_again.restore_game_state(claimed_snapshot)
		failures += _expect("Claimed quest survives restore", restored_again.has_claimed_quest(quest.quest_id), true)
		failures += _expect("Restored player cannot claim same reward", QuestRewardService.grant_reward(restored_again, quest), false)
		player.queue_free()
		restored.queue_free()
		restored_again.queue_free()

	# Exercise independent counters and event matching without changing the provisional story quest.
	var multi_quest := QuestDefinition.new()
	multi_quest.quest_id = &"test_multi_objective"
	var first := QuestObjectiveDefinition.new()
	first.objective_id = &"two_husks"
	first.event_type = &"defeat_enemy"
	first.target_id = &"ashen_husk"
	first.required_count = 2
	var second := QuestObjectiveDefinition.new()
	second.objective_id = &"collect_three_shards"
	second.event_type = &"collect_item"
	second.target_id = &"ashen_shard"
	second.required_count = 3
	multi_quest.objectives = [first, second]
	if player_scene != null:
		var tracker_player := player_scene.instantiate() as KaelController
		root.add_child(tracker_player)
		failures += _expect("Multi-objective quest starts", QuestProgressService.start_quest(tracker_player, multi_quest), true)
		failures += _expect("Event amount is capped at objective requirement", tracker_player.record_quest_event(&"defeat_enemy", &"ashen_husk", 5), 2)
		failures += _expect("Quest waits for all objectives", QuestProgressService.is_quest_complete(tracker_player, multi_quest), false)
		failures += _expect("Second objective advances independently", tracker_player.record_quest_event(&"collect_item", &"ashen_shard", 2), 2)
		failures += _expect("Partial second objective remains incomplete", QuestProgressService.is_quest_complete(tracker_player, multi_quest), false)
		failures += _expect("Remaining amount completes second objective", tracker_player.record_quest_event(&"collect_item", &"ashen_shard", 1), 1)
		failures += _expect("All objectives complete the quest", QuestProgressService.is_quest_complete(tracker_player, multi_quest), true)
		tracker_player.queue_free()

	# Quest-chain acceptance requires every prerequisite reward to be claimed.
	var chain_player := player_scene.instantiate() as KaelController
	root.add_child(chain_player)
	var predecessor := QuestDefinition.new()
	predecessor.quest_id = &"test_chapter01_predecessor"
	var predecessor_objective := QuestObjectiveDefinition.new()
	predecessor_objective.objective_id = &"predecessor_task"
	predecessor_objective.event_type = &"interact"
	predecessor_objective.target_id = &"test_waymarker"
	predecessor_objective.required_count = 1
	predecessor.objectives = [predecessor_objective]
	var successor := QuestDefinition.new()
	successor.quest_id = &"test_chapter01_successor"
	var successor_objective := QuestObjectiveDefinition.new()
	successor_objective.objective_id = &"successor_task"
	successor_objective.event_type = &"interact"
	successor_objective.target_id = &"test_archive"
	successor_objective.required_count = 1
	successor.objectives = [successor_objective]
	successor.prerequisite_quest_ids = [&"test_chapter01_predecessor"]

	failures += _expect("Quest without prerequisites can start", QuestProgressService.can_start_quest(chain_player, predecessor), true)
	failures += _expect("Successor is locked before predecessor is claimed", QuestProgressService.can_start_quest(chain_player, successor), false)
	failures += _expect("Locked successor cannot be accepted", QuestProgressService.start_quest(chain_player, successor), false)
	failures += _expect("Predecessor can be accepted", QuestProgressService.start_quest(chain_player, predecessor), true)
	failures += _expect("Predecessor event completes quest", chain_player.record_quest_event(&"interact", &"test_waymarker"), 1)
	failures += _expect("Completed predecessor is still locked until turn-in", QuestProgressService.can_start_quest(chain_player, successor), false)
	failures += _expect("Predecessor reward can be claimed", QuestRewardService.grant_reward(chain_player, predecessor), true)
	failures += _expect("Successor unlocks after predecessor reward claim", QuestProgressService.can_start_quest(chain_player, successor), true)
	failures += _expect("Successor can now be accepted", QuestProgressService.start_quest(chain_player, successor), true)
	var chain_snapshot: GameState = chain_player.create_game_state()
	var restored_chain_player := player_scene.instantiate() as KaelController
	root.add_child(restored_chain_player)
	failures += _expect("Quest chain save restores", restored_chain_player.restore_game_state(chain_snapshot), true)
	failures += _expect("Claimed prerequisite survives save/load", restored_chain_player.has_claimed_quest(&"test_chapter01_predecessor"), true)
	failures += _expect("Accepted successor survives save/load", restored_chain_player.quest_progress.has("test_chapter01_successor"), true)
	var invalid_chain := QuestDefinition.new()
	invalid_chain.quest_id = &"invalid_self_prerequisite"
	invalid_chain.objectives = [successor_objective]
	invalid_chain.prerequisite_quest_ids = [&"invalid_self_prerequisite"]
	failures += _expect("Self-dependent quest definition is rejected", QuestProgressService.can_start_quest(restored_chain_player, invalid_chain), false)
	chain_player.queue_free()
	restored_chain_player.queue_free()

	var legacy_v4 := GameState.from_dictionary({
		"schema_version": 4,
		"player_level": 2,
		"experience": 15,
		"player_health": 80,
		"inventory": {},
		"equipped_item_ids": {},
		"claimed_quest_ids": ["old_quest"]
	})
	failures += _expect("Legacy schema v4 migrates", legacy_v4 != null, true)
	if legacy_v4 != null:
		failures += _expect("Legacy v4 preserves claimed quest IDs", legacy_v4.claimed_quest_ids.has("old_quest"), true)
		failures += _expect("Legacy v4 defaults objective progress to empty", legacy_v4.quest_progress.size(), 0)
	var legacy_v3 := GameState.from_dictionary({
		"schema_version": 3,
		"player_level": 2,
		"experience": 15,
		"player_health": 80,
		"inventory": {},
		"equipped_item_ids": {}
	})
	failures += _expect("Legacy schema v3 migrates", legacy_v3 != null, true)
	if legacy_v3 != null:
		failures += _expect("Legacy v3 defaults claimed quests to empty", legacy_v3.claimed_quest_ids.size(), 0)
		failures += _expect("Legacy v3 level is preserved", legacy_v3.player_level, 2)
		failures += _expect("Legacy v3 defaults objective progress to empty", legacy_v3.quest_progress.size(), 0)

	if failures == 0:
		print("Quest objective and reward tests passed.")
	else:
		push_error("Quest objective and reward tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
