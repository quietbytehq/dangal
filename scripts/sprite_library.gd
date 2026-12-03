class_name SpriteLibrary
extends RefCounted
## Builds a SpriteFrames resource from the sprite sheets plus their JSON metadata.
##
## Sheets are trimmed (tools/trim_sheets.py): each frame is only its visible pixels,
## and its "rects" entry [x, y, w, h, offset_x, offset_y] says where the piece sits
## in the sheet and inside the full frame. An AtlasTexture margin puts the empty
## space back, so every frame still draws as a full frame_width x frame_height cell.

## Big clips that play rarely. Their sheets are loaded when first needed (asked for a
## little ahead of time with request_anim) and let go again afterwards with drop_anim.
const ON_DEMAND := ["victory", "ultra"]

## Sheets asked for from the background loader and not collected yet: path -> true.
static var _requested := {}


static func read_meta(dir: String, json_name: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(dir.path_join(json_name)))


## The sheet files a fighter needs from the first frame of a match (not the on-demand
## clips), for loading them in the background ahead of time.
static func sheet_paths(dir: String, json_name: String) -> Array[String]:
	var out: Array[String] = []
	var meta := read_meta(dir, json_name)
	for anim_name in meta["animations"]:
		if not anim_name in ON_DEMAND:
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


## Start loading a sheet on a background thread. fetch() collects it later.
static func request(path: String) -> void:
	if _requested.has(path) or ResourceLoader.has_cached(path):
		return
	if ResourceLoader.load_threaded_request(path) == OK:
		_requested[path] = true


## Load a resource, collecting it from the background loader if it was requested there
## (a threaded request holds its result until load_threaded_get collects it).
static func fetch(path: String) -> Resource:
	if _requested.has(path):
		_requested.erase(path)
		return ResourceLoader.load_threaded_get(path)
	return load(path)


## Collect and let go of every background load that is not under one of `keep_dirs`
## (fighters that were picked and then changed, clips that were never played).
static func flush_requests(keep_dirs: Array) -> void:
	for path in _requested.keys():
		var keep := false
		for d in keep_dirs:
			if str(path).begins_with(str(d) + "/"):
				keep = true
		if not keep:
			_requested.erase(path)
			ResourceLoader.load_threaded_get(path)


static func load_character(dir: String, json_name: String) -> Dictionary:
	var meta := read_meta(dir, json_name)
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var counts := {}
	var anims: Dictionary = meta["animations"]
	var anchor: Dictionary = meta["feet_anchor"]
	var data := {
		"frames": frames,
		"fps": float(meta["fps"]),
		"counts": counts,
		"anchor": Vector2(float(anchor["x"]), float(anchor["y"])),
		"body_height": float(meta.get("body_height", float(meta["frame_height"]) * 0.8)),
		# kept so single clips can be loaded later
		"dir": dir,
		"anims": anims,
		"cell": Vector2i(int(meta["frame_width"]), int(meta["frame_height"])),
	}
	for anim_name in anims:
		# every clip's length is known up front, loaded or not
		counts[anim_name] = int(anims[anim_name]["frames"])
		if not anim_name in ON_DEMAND:
			add_anim(data, anim_name)
	return data


static func _sheet(data: Dictionary, anim_name: String) -> String:
	return str(data["dir"]).path_join(str(data["anims"][anim_name]["file"]))


## Ask for an on-demand clip a moment before it is needed, so add_anim finds it ready.
static func request_anim(data: Dictionary, anim_name: String) -> void:
	if data["anims"].has(anim_name) and not (data["frames"] as SpriteFrames).has_animation(anim_name):
		request(_sheet(data, anim_name))


## Make sure a clip is loaded (does nothing when it already is).
static func add_anim(data: Dictionary, anim_name: String) -> void:
	var frames: SpriteFrames = data["frames"]
	if frames.has_animation(anim_name) or not data["anims"].has(anim_name):
		return
	var a: Dictionary = data["anims"][anim_name]
	var cell: Vector2i = data["cell"]
	var tex: Texture2D = fetch(_sheet(data, anim_name))
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, float(data["fps"]))
	frames.set_animation_loop(anim_name, bool(a["loop"]))
	for i in int(a["frames"]):
		var at := AtlasTexture.new()
		at.atlas = tex
		if a.has("rects"):
			var r: Array = a["rects"][i]
			at.region = Rect2(r[0], r[1], r[2], r[3])
			# the empty space around the piece: left, top, and the extra width / height
			at.margin = Rect2(r[4], r[5], cell.x - int(r[2]), cell.y - int(r[3]))
		else:
			var cols := int(a["columns"])
			at.region = Rect2((i % cols) * cell.x, int(i / cols) * cell.y, cell.x, cell.y)
		frames.add_frame(anim_name, at)


## Let go of a clip's sheet. The clip's length stays known, and add_anim brings it back.
static func drop_anim(data: Dictionary, anim_name: String) -> void:
	var frames: SpriteFrames = data["frames"]
	if frames.has_animation(anim_name):
		frames.remove_animation(anim_name)
