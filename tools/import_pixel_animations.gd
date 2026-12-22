extends SceneTree

## Build SpriteFrames resources from approved horizontal PNG strips in the PixelLab manifest.
## Run after Godot has imported project textures:
## godot --headless --path . --script res://tools/import_pixel_animations.gd

const MANIFEST_PATH := "res://data/art/chapter_01_asset_manifest.json"
const OUTPUT_DIR := "res://resources/art/characters"

func _initialize() -> void:
	var exit_code := _run_import()
	quit(exit_code)

func _run_import() -> int:
	var manifest_file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if manifest_file == null:
		push_error("Pixel animation import: cannot open manifest: " + MANIFEST_PATH)
		return 1

	var parsed: Variant = JSON.parse_string(manifest_file.get_as_text())
	if not parsed is Dictionary or not parsed.get("assets", null) is Array:
		push_error("Pixel animation import: manifest must contain an assets array")
		return 1

	var grouped: Dictionary = {}
	var approved_count := 0
	for asset_variant in parsed["assets"]:
		if not asset_variant is Dictionary:
			continue
		var asset: Dictionary = asset_variant
		if asset.get("kind") != "animation" or asset.get("status") != "approved":
			continue
		var character_id := str(asset.get("character_id", "")).strip_edges()
		var animation_name := str(asset.get("animation", "")).strip_edges()
		var relative_path := str(asset.get("path", ""))
		var frame_size: Variant = asset.get("frame_size", [])
		var frame_count: Variant = asset.get("frame_count", 0)
		var fps: Variant = asset.get("fps", 0)
		if character_id.is_empty() or animation_name.is_empty():
			push_error("Pixel animation import: approved entry is missing character_id or animation")
			return 1
		if not frame_size is Array or frame_size.size() != 2 or int(frame_size[0]) <= 0 or int(frame_size[1]) <= 0:
			push_error("Pixel animation import: invalid frame_size for " + str(asset.get("id", "unknown")))
			return 1
		if int(frame_count) <= 0 or int(fps) <= 0 or int(fps) > 30:
			push_error("Pixel animation import: invalid frame_count/fps for " + str(asset.get("id", "unknown")))
			return 1
		if relative_path.is_empty() or relative_path.begins_with("/") or relative_path.contains("..") or relative_path.contains("\\"):
			push_error("Pixel animation import: unsafe asset path: " + relative_path)
			return 1

		var texture_path := "res://" + relative_path
		var texture := load(texture_path) as Texture2D
		if texture == null:
			push_error("Pixel animation import: cannot load approved texture: " + texture_path)
			return 1
		var cell_width := int(frame_size[0])
		var cell_height := int(frame_size[1])
		if texture.get_width() != cell_width * int(frame_count) or texture.get_height() != cell_height:
			push_error("Pixel animation import: strip dimensions do not match manifest: " + texture_path)
			return 1

		if not grouped.has(character_id):
			grouped[character_id] = []
		grouped[character_id].append({
			"name": animation_name,
			"texture": texture,
			"frame_width": cell_width,
			"frame_height": cell_height,
			"frame_count": int(frame_count),
			"fps": float(fps),
			"loop": bool(asset.get("loop", false)),
			"id": str(asset.get("id", animation_name))
		})
		approved_count += 1

	if approved_count == 0:
		print("Pixel animation import: no approved animation strips yet; no resources generated.")
		return 0

	var output_absolute := ProjectSettings.globalize_path(OUTPUT_DIR)
	var directory_error := DirAccess.make_dir_recursive_absolute(output_absolute)
	if directory_error != OK:
		push_error("Pixel animation import: cannot create output directory: " + output_absolute)
		return 1

	for character_id in grouped:
		var sprite_frames := SpriteFrames.new()
		sprite_frames.clear_all()
		var seen_animations: Dictionary = {}
		for animation_data in grouped[character_id]:
			var animation_name: String = animation_data["name"]
			if seen_animations.has(animation_name):
				push_error("Pixel animation import: duplicate animation '" + animation_name + "' for " + character_id)
				return 1
			seen_animations[animation_name] = true
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, animation_data["fps"])
			sprite_frames.set_animation_loop(animation_name, animation_data["loop"])
			for frame_index in range(animation_data["frame_count"]):
				var atlas_frame := AtlasTexture.new()
				atlas_frame.atlas = animation_data["texture"]
				atlas_frame.region = Rect2(
					frame_index * animation_data["frame_width"],
					0,
					animation_data["frame_width"],
					animation_data["frame_height"]
				)
				sprite_frames.add_frame(animation_name, atlas_frame)

		var safe_character_id := str(character_id).validate_filename()
		var output_path := OUTPUT_DIR + "/" + safe_character_id + ".tres"
		var save_error := ResourceSaver.save(sprite_frames, output_path)
		if save_error != OK:
			push_error("Pixel animation import: failed to save " + output_path + " (error " + str(save_error) + ")")
			return 1
		print("Generated " + output_path + " with " + str(seen_animations.size()) + " animation(s).")

	print("Pixel animation import complete: " + str(approved_count) + " approved strip(s), " + str(grouped.size()) + " character resource(s).")
	return 0
