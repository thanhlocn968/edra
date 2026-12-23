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
	failures += _expect("Pilgrim examine is an action above locomotion", PixelCharacterVisual.priority_for_state(&"examine") > PixelCharacterVisual.priority_for_state(&"walk"))
	failures += _expect("Pilgrim record presentation outranks examine", PixelCharacterVisual.priority_for_state(&"present_record") > PixelCharacterVisual.priority_for_state(&"examine"))
	failures += _expect("dialogue is accepted as a loop state without art", visual.set_loop_state(&"dialogue"))
	failures += _expect("dialogue loop intent is retained without art", visual.get_loop_state() == &"dialogue")
	failures += _expect("one-shot state is rejected as a loop state", not visual.set_loop_state(&"examine"))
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

	# A terminal defeat action must hold its final frame instead of returning to locomotion.
	var terminal_frames := SpriteFrames.new()
	terminal_frames.add_animation(&"idle")
	terminal_frames.set_animation_loop(&"idle", true)
	terminal_frames.add_animation(&"defeat")
	terminal_frames.set_animation_loop(&"defeat", false)
	var pixel := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	pixel.fill(Color.WHITE)
	var pixel_texture := ImageTexture.create_from_image(pixel)
	terminal_frames.add_frame(&"idle", pixel_texture)
	terminal_frames.add_frame(&"defeat", pixel_texture)
	var terminal_visual := PixelCharacterVisual.new()
	terminal_visual.sprite_frames = terminal_frames
	root.add_child(terminal_visual)
	failures += _expect("defeat action can start when its animation exists", terminal_visual.request_action(&"defeat"))
	terminal_visual.call("_on_animation_finished")
	failures += _expect("defeat remains the current state after its one-shot finishes", terminal_visual.get_current_state() == &"defeat")
	terminal_visual.set_locomotion_state(true)
	failures += _expect("locomotion cannot overwrite terminal defeat", terminal_visual.get_current_state() == &"defeat")
	terminal_visual.free()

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

	var pilgrim_scene := load("res://scenes/world/pilgrim.tscn") as PackedScene
	failures += _expect("Pilgrim scene loads as a dedicated NPC", pilgrim_scene != null)
	if pilgrim_scene != null:
		var pilgrim := pilgrim_scene.instantiate() as PilgrimNPC
		failures += _expect("Pilgrim scene has its stable NPC identity", pilgrim != null and pilgrim.npc_id == &"ch01.pilgrim")
		if pilgrim != null:
			failures += _expect("Pilgrim scene contains shared pixel visual adapter", pilgrim.get_node_or_null("PixelCharacterVisual") is PixelCharacterVisual)
			pilgrim.free()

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
