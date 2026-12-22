extends SceneTree

## Builds SpriteFrames resources only from manifest entries explicitly marked approved.
## Run: godot --headless --path . --script res://tools/build_pixel_sprite_frames.gd
## CI validation only: add -- --validate-only

const MANIFEST_PATH := "res://data/art/chapter_01_asset_manifest.json"
const OUTPUT_DIR := "res://resources/characters/animated"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var manifest_file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if manifest_file == null:
		_fail("Cannot open asset manifest: " + MANIFEST_PATH)
		return
	var parsed: Variant = JSON.parse_string(manifest_file.get_as_text())
	if not parsed is Dictionary or not parsed.get("assets", []) is Array:
		_fail("Asset manifest must contain an assets array.")
		return

	var groups: Dictionary = {}
	var approved_count := 0
	for entry_variant in parsed["assets"]:
		if not entry_variant is Dictionary:
			_fail("Manifest contains a non-object asset entry.")
			return
		var entry: Dictionary = entry_variant
		if String(entry.get("kind", "")) != "animation" or String(entry.get("status", "")) != "approved":
			continue
		if not _validate_entry(entry):
			return

		var character_id := String(entry["character_id"])
		var animation_name := String(entry["animation"])
		if not groups.has(character_id):
			var sprite_frames := SpriteFrames.new()
			if sprite_frames.has_animation("default"):
				sprite_frames.remove_animation("default")
			groups[character_id] = {"resource": sprite_frames, "animations": {}}
		var group: Dictionary = groups[character_id]
		if group["animations"].has(animation_name):
			_fail("Duplicate approved animation for %s: %s" % [character_id, animation_name])
			return

		var image := Image.new()
		var image_error: Error = image.load(String(entry["path"]))
		if image_error != OK:
			_fail("Cannot load approved PNG: %s (error %d)" % [String(entry["path"]), image_error])
			return

		var frame_size: Array = entry["frame_size"]
		var frame_width := int(frame_size[0])
		var frame_height := int(frame_size[1])
		var frame_count := int(entry["frame_count"])
		var texture := ImageTexture.create_from_image(image)
		var frames: SpriteFrames = group["resource"]
		frames.add_animation(animation_name)
		frames.set_animation_speed(animation_name, float(entry["fps"]))
		frames.set_animation_loop(animation_name, bool(entry["loop"]))
		for frame_index in range(frame_count):
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = texture
			atlas_frame.region = Rect2(
				Vector2(frame_index * frame_width, 0),
				Vector2(frame_width, frame_height)
			)
			frames.add_frame(animation_name, atlas_frame)
		group["animations"][animation_name] = true
		groups[character_id] = group
		approved_count += 1

	if approved_count == 0:
		print("SpriteFrames builder: no approved animation strips; no resources generated.")
		quit(0)
		return

	if OS.get_cmdline_user_args().has("--validate-only"):
		print("SpriteFrames builder: validated %d approved animation strips across %d characters." % [approved_count, groups.size()])
		quit(0)
		return

	var absolute_output_dir := ProjectSettings.globalize_path(OUTPUT_DIR)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(absolute_output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		_fail("Cannot create SpriteFrames output directory (error %d)." % mkdir_error)
		return

	for character_id in groups.keys():
		var safe_id := String(character_id).replace(".", "_").replace("/", "_")
		var output_path := OUTPUT_DIR.path_join(safe_id + ".tres")
		var save_error: Error = ResourceSaver.save(groups[character_id]["resource"], output_path)
		if save_error != OK:
			_fail("Cannot save SpriteFrames resource %s (error %d)." % [output_path, save_error])
			return
		print("Generated SpriteFrames: " + output_path)
	print("SpriteFrames builder: generated %d character resources from %d approved strips." % [groups.size(), approved_count])
	quit(0)

func _validate_entry(entry: Dictionary) -> bool:
	var required := ["path", "character_id", "animation", "frame_size", "frame_count", "fps", "loop"]
	for key in required:
		if not entry.has(key):
			_fail("Approved animation entry is missing field: " + key)
			return false
	var frame_size: Variant = entry["frame_size"]
	if not frame_size is Array or frame_size.size() != 2:
		_fail("Invalid frame_size for approved animation: " + String(entry.get("id", "unknown")))
		return false
	var frame_width := int(frame_size[0])
	var frame_height := int(frame_size[1])
	var frame_count := int(entry["frame_count"])
	if frame_width <= 0 or frame_height <= 0 or frame_count <= 0 or float(entry["fps"]) <= 0.0:
		_fail("Invalid frame dimensions, count or FPS for approved animation: " + String(entry.get("id", "unknown")))
		return false
	if String(entry["character_id"]).is_empty() or String(entry["animation"]).is_empty():
		_fail("Approved animation requires character_id and animation names.")
		return false
	var image := Image.new()
	var image_error: Error = image.load(String(entry["path"]))
	if image_error != OK:
		_fail("Approved animation PNG is missing or unreadable: %s (error %d)" % [String(entry["path"]), image_error])
		return false
	if image.get_width() != frame_width * frame_count or image.get_height() != frame_height:
		_fail("Approved animation strip dimensions do not match metadata: " + String(entry.get("id", "unknown")))
		return false
	return true

func _fail(message: String) -> void:
	push_error("SpriteFrames builder: " + message)
	quit(1)
