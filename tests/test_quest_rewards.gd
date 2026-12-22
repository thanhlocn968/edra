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
	failures += _expect("Quest grants five Ashen Shards", quest.reward_item_quantity, 5)
	failures += _expect("Quest grants 40 experience", quest.experience_reward, 40)

	var player_scene := load("res://scenes/player/kael.tscn") as PackedScene
	failures += _expect("Kael scene loads", player_scene != null, true)
	if player_scene != null:
		var player := player_scene.instantiate() as KaelController
		root.add_child(player)
		var initial_shards: int = player.inventory.get_quantity(&"ashen_shard")
		var initial_xp: int = player.experience
		var granted: bool = QuestRewardService.grant_reward(player, quest)
		failures += _expect("First quest reward grants", granted, true)
		failures += _expect("Five shards added", player.inventory.get_quantity(&"ashen_shard"), initial_shards + 5)
		failures += _expect("Forty XP added", player.experience, initial_xp + 40)
		var duplicate: bool = QuestRewardService.grant_reward(player, quest)
		failures += _expect("Reward cannot be claimed twice", duplicate, false)
		failures += _expect("Duplicate does not grant extra shards", player.inventory.get_quantity(&"ashen_shard"), initial_shards + 5)
		failures += _expect("Duplicate does not grant extra XP", player.experience, initial_xp + 40)

		var gained_levels: int = player.add_experience(60)
		failures += _expect("100 total XP reaches level two", player.player_level, 2)
		failures += _expect("XP overflow is retained", player.experience, 0)
		failures += _expect("XP gain reports one level", gained_levels, 1)

		var snapshot: GameState = player.create_game_state()
		failures += _expect("Claimed quest is included in save", snapshot.claimed_quest_ids.has(String(quest.quest_id)), true)
		var restored := player_scene.instantiate() as KaelController
		root.add_child(restored)
		restored.restore_game_state(snapshot)
		failures += _expect("Claimed quest survives restore", restored.has_claimed_quest(quest.quest_id), true)
		failures += _expect("XP survives restore", restored.experience, player.experience)
		failures += _expect("Level survives restore", restored.player_level, player.player_level)
		failures += _expect("Current XP progress survives restore", restored.experience, player.experience)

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
		failures += _expect("Restored player cannot claim same reward", QuestRewardService.grant_reward(restored, quest), false)
		player.queue_free()
		restored.queue_free()

	if failures == 0:
		print("Quest reward tests passed.")
	else:
		push_error("Quest reward tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
