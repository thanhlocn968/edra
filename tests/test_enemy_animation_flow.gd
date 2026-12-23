extends SceneTree

## Run with: godot --headless --path . --script res://tests/test_enemy_animation_flow.gd
func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	failures += _expect("far detected target selects stalk", EnemyController.locomotion_state_for_distance(240.0, 520.0, 38.0) == &"stalk")
	failures += _expect("near detected target selects approach", EnemyController.locomotion_state_for_distance(70.0, 520.0, 38.0) == &"approach")
	failures += _expect("target inside strike threshold selects idle", EnemyController.locomotion_state_for_distance(20.0, 520.0, 38.0) == &"idle")
	failures += _expect("target outside detection selects idle", EnemyController.locomotion_state_for_distance(600.0, 520.0, 38.0) == &"idle")
	failures += _expect("stalk speed is deliberately slower", is_equal_approx(EnemyController.movement_speed_for_state(&"stalk", 100.0), 55.0))
	failures += _expect("approach uses full pursuit speed", is_equal_approx(EnemyController.movement_speed_for_state(&"approach", 100.0), 100.0))
	failures += _expect("idle has no pursuit speed", is_equal_approx(EnemyController.movement_speed_for_state(&"idle", 100.0), 0.0))
	var enemy_scene := load("res://scenes/enemies/ashen_husk.tscn") as PackedScene
	failures += _expect("Ashen Husk scene loads after combat animation integration", enemy_scene != null)
	if enemy_scene != null:
		var enemy := enemy_scene.instantiate() as EnemyController
		failures += _expect("Ashen Husk scene uses the enemy controller", enemy != null)
		if enemy != null:
			failures += _expect("Ashen Husk still has optional pixel visual", enemy.get_node_or_null("PixelCharacterVisual") is PixelCharacterVisual)
			enemy.free()
	if failures == 0:
		print("Ashen Husk animation flow tests passed.")
	else:
		push_error("Ashen Husk animation flow tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, condition: bool) -> int:
	if not condition:
		push_error(label)
		return 1
	return 0
