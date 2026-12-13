class_name Vfx
extends AnimatedSprite2D
## Visual-effect animations (fire bursts, rock eruptions, energy beams, chi orbs).
## The effect frames were rendered on black, so they are drawn with additive blending:
## black adds nothing and only the glow shows.
## Sheets live in res://assets/vfx/<name>.png with <name>.json next to them.

static var _frames := {}
static var _meta := {}
static var _add_material: CanvasItemMaterial


static func available(fx_name: String) -> bool:
	return ResourceLoader.exists("res://assets/vfx/%s.png" % fx_name)


static func info(fx_name: String) -> Dictionary:
	_load(fx_name)
	return _meta.get(fx_name, {})


static func _load(fx_name: String) -> void:
	if _frames.has(fx_name) or not available(fx_name):
		return
	var meta: Dictionary = JSON.parse_string(
			FileAccess.get_file_as_string("res://assets/vfx/%s.json" % fx_name))
	var tex: Texture2D = load("res://assets/vfx/%s.png" % fx_name)
	var w := int(meta["frame_width"])
	var h := int(meta["frame_height"])
	var cols := int(meta["columns"])
	var sf := SpriteFrames.new()
	sf.set_animation_speed("default", float(meta["fps"]))
	sf.set_animation_loop("default", bool(meta["loop"]))
	for i in int(meta["frames"]):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2((i % cols) * w, int(i / cols) * h, w, h)
		sf.add_frame("default", at)
	_frames[fx_name] = sf
	_meta[fx_name] = meta


## Spawn an effect. For one-shot effects the node frees itself when done.
## anchor "bottom" puts the effect's bottom edge on `pos` (for things that erupt from the floor).
static func spawn(parent: Node, fx_name: String, pos: Vector2, scl := 1.0, flip := false,
		z := 5, speed := 1.0) -> Vfx:
	_load(fx_name)
	if not _frames.has(fx_name) or parent == null:
		return null
	if _add_material == null:
		_add_material = CanvasItemMaterial.new()
		_add_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var meta: Dictionary = _meta[fx_name]
	var v := Vfx.new()
	v.sprite_frames = _frames[fx_name]
	v.material = _add_material
	v.position = pos
	v.scale = Vector2(scl * (-1.0 if flip else 1.0), scl)
	v.z_index = z
	if str(meta.get("anchor", "center")) == "bottom":
		v.offset = Vector2(0, -float(meta["frame_height"]) * 0.5)
	parent.add_child(v)
	v.play("default", speed)
	if not bool(meta["loop"]):
		v.animation_finished.connect(v.queue_free)
	return v


# A short, deterministic brush burst. Never consume the combat random stream.
class Contact extends Node2D:
	var guard := false
	var age := 0.0

	func _process(delta: float) -> void:
		age += delta / 0.19
		if age >= 1.0:
			queue_free()
		else:
			queue_redraw()

	func _draw() -> void:
		var fade := 1.0 - age
		var ink := Color("56cdff") if guard else Color("ff8a26")
		var light := Color("deffff") if guard else Color("fff1ad")
		var reach := 0.58 + sqrt(age) * 0.72
		draw_circle(Vector2.ZERO, 30.0 * reach, Color(ink, 0.18 * fade))
		if guard:
			for i in 2:
				var r := (33.0 + i * 9.0) * reach
				draw_arc(Vector2(24, 0), r, 1.93, 4.35, 20, Color(ink if i else light, fade), (6.0 - i * 3.0) * fade, true)
		for i in (6 if guard else 11):
			var angle := 2.0 + 0.46 * i if guard else 0.15 + TAU * i / 11.0
			var axis := Vector2.from_angle(angle)
			var tip := axis * (34.0 + (i * 23) % 39) * reach
			var base := tip * age * 0.86
			var side := axis.orthogonal() * (3.0 + i % 4) * fade
			draw_colored_polygon(PackedVector2Array([base + side, tip, base - side]), Color(ink, fade))
			draw_line(base, tip * (0.9 + age * 0.09), Color(light, fade), 2.5 * fade, true)
		draw_circle(Vector2.ZERO, 11.0 * fade, Color(light, fade))


static func impact(parent: Node, at: Vector2, direction: int, damage: int, blocked: bool) -> void:
	var mark := Contact.new()
	mark.guard = blocked
	mark.position = at
	mark.z_index = 12
	var size := 0.84 if blocked else clampf(0.48 + damage / 150.0, 0.65, 1.48)
	mark.scale = Vector2(direction * size, size)
	parent.add_child(mark)


class Dust extends Node2D:
	var t := 0.0
	var snow := false

	func _process(delta: float) -> void:
		t += delta / 0.38
		if t >= 1.0:
			queue_free()
		else:
			queue_redraw()

	func _draw() -> void:
		var tone := Color("d9eeff") if snow else Color("ebc199")
		for i in 12:
			var sign_x := -1.0 if i % 2 else 1.0
			var x := sign_x * (17.0 + (1.0 - pow(1.0 - t, 3.0)) * (34.0 + i * 8.0))
			var y := -t * (8.0 + (i * 17) % 42)
			var r := (9.0 + i % 5 * 2.0) * (0.55 + t)
			draw_set_transform(Vector2(x, y), -sign_x * 0.2, Vector2(1.5, 0.62))
			for k in 3:
				draw_circle(Vector2.ZERO, r * (1.0 - k * 0.24), Color(tone, 0.10 * (1.0 - t)))


static func dust(parent: Node, at: Vector2, strength: float) -> void:
	var cloud := Dust.new()
	cloud.position = at
	cloud.scale = Vector2.ONE * strength
	cloud.z_index = 2
	for layer in parent.get_children():
		if layer is Ambience:
			cloud.snow = layer.snow
			break
	parent.add_child(cloud)
