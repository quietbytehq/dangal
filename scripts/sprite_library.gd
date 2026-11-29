class_name SpriteLibrary
extends RefCounted
## Builds a SpriteFrames resource from the sprite sheets plus their JSON metadata.
##
## Sheets are trimmed (tools/trim_sheets.py): each frame is only its visible pixels,
## and its "rects" entry [x, y, w, h, offset_x, offset_y] says where the piece sits
## in the sheet and inside the full frame. An AtlasTexture margin puts the empty
## space back, so every frame still draws as a full frame_width x frame_height cell.


static func read_meta(dir: String, json_name: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(json_name)))


## The sheet files of a fighter, for loading them in the background ahead of time.
static func sheet_paths(dir: String, json_name: String) -> Array[String]:
	var out: Array[String] = []
	var meta := read_meta(dir, json_name)
	for anim_name in meta["animations"]:
		out.append(dir.path_join(str(meta["animations"][anim_name]["file"])))
	return out


## Light data for menus: feet anchor, body height and the first idle frame only.
static func load_card(dir: String, json_name: String) -> Dictionary:
	var meta := read_meta(dir, json_name)
	var anchor: Dictionary = meta["feet_anchor"]
	var card: Texture2D = null
	if meta.has("card") and ResourceLoader.exists(dir.path_join(str(meta["card"]))):
		card = load(dir.path_join(str(meta["card"])))
	return {
		"card": card,
		"anchor": Vector2(float(anchor["x"]), float(anchor["y"])),
		"body_height": float(meta.get("body_height", float(meta["frame_height"]) * 0.8)),
	}


## Load a resource, collecting it from the background loader if it was requested there
## (a threaded request holds its result until load_threaded_get collects it).
static func fetch(path: String) -> Resource:
	if ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		return ResourceLoader.load_threaded_get(path)
	return load(path)


static func load_character(dir: String, json_name: String) -> Dictionary:
	var meta := read_meta(dir, json_name)
	var w := int(meta["frame_width"])
	var h := int(meta["frame_height"])
	var fps := float(meta["fps"])

	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var counts := {}
	var anims: Dictionary = meta["animations"]
	for anim_name in anims:
		var a: Dictionary = anims[anim_name]
		var tex: Texture2D = fetch(dir.path_join(str(a["file"])))
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, fps)
		frames.set_animation_loop(anim_name, bool(a["loop"]))
		for i in int(a["frames"]):
			var at := AtlasTexture.new()
			at.atlas = tex
			if a.has("rects"):
				var r: Array = a["rects"][i]
				at.region = Rect2(r[0], r[1], r[2], r[3])
				# the empty space around the piece: left, top, and the extra width / height
				at.margin = Rect2(r[4], r[5], w - int(r[2]), h - int(r[3]))
			else:
				var cols := int(a["columns"])
				at.region = Rect2((i % cols) * w, int(i / cols) * h, w, h)
			frames.add_frame(anim_name, at)
		counts[anim_name] = int(a["frames"])

	var anchor: Dictionary = meta["feet_anchor"]
	return {
		"frames": frames,
		"fps": fps,
		"counts": counts,
		"anchor": Vector2(float(anchor["x"]), float(anchor["y"])),
		"body_height": float(meta.get("body_height", h * 0.8)),
	}
