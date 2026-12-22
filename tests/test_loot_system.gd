extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var shard := ItemCatalog.load_item(&"ashen_shard")
	failures += _expect("Ashen Shard definition loads", shard != null, true)
	if shard != null:
		failures += _expect("Ashen Shard has stable ID", shard.item_id, &"ashen_shard")
		failures += _expect("Ashen Shard is a material", shard.category, ItemDefinition.Category.MATERIAL)
		failures += _expect("Ashen Shard stack limit is 99", ItemCatalog.get_max_stack(&"ashen_shard"), 99)
	failures += _expect("unknown item has no stack limit", ItemCatalog.get_max_stack(&"unknown_item"), 0)

	var kael_scene := load("res://scenes/player/kael.tscn") as PackedScene
	var pickup_scene := load("res://scenes/items/loot_pickup.tscn") as PackedScene
	failures += _expect("Kael scene loads for loot collection", kael_scene != null, true)
	failures += _expect("Loot pickup scene loads", pickup_scene != null, true)
	if kael_scene != null and pickup_scene != null:
		var kael := kael_scene.instantiate() as KaelController
		var pickup := pickup_scene.instantiate() as LootPickup
		root.add_child(kael)
		root.add_child(pickup)
		var before := kael.inventory.get_quantity(&"ashen_shard")
		pickup._on_body_entered(kael)
		failures += _expect("player collects Ashen Shard", kael.inventory.get_quantity(&"ashen_shard"), before + 1)
		failures += _expect("collected pickup marks itself collected", pickup._collected, true)
		pickup._on_body_entered(kael)
		failures += _expect("same pickup cannot grant twice", kael.inventory.get_quantity(&"ashen_shard"), before + 1)
		kael.queue_free()
		pickup.queue_free()

	var enemy_scene := load("res://scenes/enemies/ashen_husk.tscn") as PackedScene
	failures += _expect("Ashen Husk scene loads for loot defaults", enemy_scene != null, true)
	if enemy_scene != null:
		var enemy := enemy_scene.instantiate() as EnemyController
		failures += _expect("Ashen Husk loot chance is 75 percent", enemy.loot_drop_chance, 0.75)
		failures += _expect("Ashen Husk minimum drop quantity", enemy.loot_min_quantity, 1)
		failures += _expect("Ashen Husk maximum drop quantity", enemy.loot_max_quantity, 3)
		enemy.free()

	if failures == 0:
		print("Loot system tests passed.")
	else:
		push_error("Loot system tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, actual: Variant, expected: Variant) -> int:
	if actual != expected:
		push_error("%s: expected %s, got %s" % [label, str(expected), str(actual)])
		return 1
	return 0
