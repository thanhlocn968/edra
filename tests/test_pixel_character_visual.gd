extends SceneTree

## Run with: godot --headless --path . --script res://tests/test_pixel_character_visual.gd
func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var failures := 0
	var visual := PixelCharacterVisual.new()
	root.add_child(visual)
	failures += _expect("adapter instantiates without art", visual != null)
	failures += _expect("missing SpriteFrames keeps visual unavailable", not visual.has_usable_visual())
	failures += _expect("idle has lowest visual priority", PixelCharacterVisual.priority_for_state(&"idle") < PixelCharacterVisual.priority_for_state(&"walk"))
	failures += _expect("Ashen Husk stalk shares locomotion priority", PixelCharacterVisual.priority_for_state(&"stalk") == PixelCharacterVisual.priority_for_state(&"walk"))
	failures += _expect("Ashen Husk approach shares locomotion priority", PixelCharacterVisual.priority_for_state(&"approach") == PixelCharacterVisual.priority_for_state(&"walk"))
	failures += _expect("NPC greet action is above locomotion", PixelCharacterVisual.priority_for_state(&"greet") > PixelCharacterVisual.priority_for_state(&"walk"))
	failures += _expect("NPC dialogue loop is above idle", PixelCharacterVisual.priority_for_state(&"dialogue") > PixelCharacterVisual.priority_for_state(&"idle"))
	failures += _expect("Ashen Husk attack is above locomotion", PixelCharacterVisual.priority_for_state(&"attack") > PixelCharacterVisual.priority_for_state(&"approach"))
	failures += _expect("walk is lower priority than guard", PixelCharacterVisual.priority_for_state(&"walk") < PixelCharacterVisual.priority_for_state(&"guard"))
	failures += _expect("guard is lower priority than attack", PixelCharacterVisual.priority_for_state(&"guard") < PixelCharacterVisual.priority_for_state(&"cane_attack"))
	failures += _expect("attack is lower priority than dodge", PixelCharacterVisual.priority_for_state(&"cane_attack") < PixelCharacterVisual.priority_for_state(&"dodge"))
	failures += _expect("dodge is lower priority than hit", PixelCharacterVisual.priority_for_state(&"dodge") < PixelCharacterVisual.priority_for_state(&"hit"))
	failures += _expect("hit is lower priority than defeat", PixelCharacterVisual.priority_for_state(&"hit") < PixelCharacterVisual.priority_for_state(&"defeat"))
	failures += _expect("unknown state has no priority", PixelCharacterVisual.priority_for_state(&"teleport") == 0)
	visual.set_facing_direction(-1.0)
	visual.set_locomotion_state(true)
	failures += _expect("missing art does not fabricate a visual state", visual.get_current_state() == &"idle")
	visual.free()

	var kael_scene := load("res://scenes/player/kael.tscn") as PackedScene
	failures += _expect("Kael scene loads with optional visual adapter", kael_scene != null)
	if kael_scene != null:
		var kael := kael_scene.instantiate()
		failures += _expect("Kael scene contains visual adapter", kael.get_node_or_null("PixelCharacterVisual") is PixelCharacterVisual)
		kael.free()

	var scout_scene := load("res://scenes/world/quest_giver.tscn") as PackedScene
	failures += _expect("Scout quest giver scene loads with optional visual adapter", scout_scene != null)
	if scout_scene != null:
		var scout := scout_scene.instantiate()
		failures += _expect("Scout scene contains visual adapter", scout.get_node_or_null("PixelCharacterVisual") is PixelCharacterVisual)
		scout.free()

	var husk_scene := load("res://scenes/enemies/ashen_husk.tscn") as PackedScene
	failures += _expect("Ashen Husk scene loads with optional visual adapter", husk_scene != null)
	if husk_scene != null:
		var husk := husk_scene.instantiate()
		failures += _expect("Ashen Husk scene contains visual adapter", husk.get_node_or_null("PixelCharacterVisual") is PixelCharacterVisual)
		husk.free()

	if failures == 0:
		print("Pixel character visual adapter tests passed.")
	else:
		push_error("Pixel character visual adapter tests failed: %d" % failures)
	quit(1 if failures > 0 else 0)

func _expect(label: String, condition: bool) -> int:
	if not condition:
		push_error(label)
		return 1
	return 0
