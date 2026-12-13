class_name Fighter
extends Node2D
## One fighter: movement, attacks, air attacks, specials, ultra, blocking, damage,
## push boxes (fighters never overlap) and a simple CPU brain.
## The node's position is the point between the fighter's feet.

signal health_changed(fighter: Fighter, value: int)
signal knocked_out(fighter: Fighter)
signal landed_hit(fighter: Fighter, blocked: bool)
signal quake(amount: float)
signal ultra_requested(fighter: Fighter)
signal threw(fighter: Fighter, move_name: String)

const SPECIAL_COOLDOWN := 1.4
const KICK_SPECIAL_COOLDOWN := 1.2
const MOTION_WINDOW := 0.45   # seconds to finish down, down-forward, forward + button
const JUMP_TIME := 1.0
const HIT_TIME := 0.45
const BLOCKSTUN := 0.22
const CROUCH_POSE := 0.22     # where in the crouch-kick clip the crouch pose sits
const GUARD_POSE := 0.45      # where in the block clips the guard is fully up
const VICTORY_HOLD := {"rustam": 0.52, "babasher": 0.48, "tiago": 0.45, "meilin": 0.6, "jameel": 0.5, "samandar": 0.6, "finn": 0.7, "laxman": 0.8, "buck": 0.75, "lekan": 0.6}   # where each victory clip hits its pose
const METER_MAX := 100.0
## Close-range throws (Forward + Punch up close). Each fighter flings the opponent his own way:
## path = how the victim flies; grab/throw = this fighter's clips for the grab and the follow-through.
const THROW_RANGE := 0.62      # in body heights, between the two fighters
const THROW_GRAB := 0.3        # seconds holding the opponent before the throw
const THROW_CLIP_TIME := 1.35  # seconds a throw takes when the fighter has a proper throw clip
const THROW_BEATS := [0.2, 0.45, 0.58, 0.8]   # grab, overhead, release, landing: parts of the clip
const THROWS := {
	"boss": {"name": "DEMON'S GRIP", "path": "slam", "grab": "jab", "throw": "crouch_punch",
			"fly": 0.8, "damage": 240, "quake": 24.0, "vfx": "rock_burst", "hold": 0.92},
	"rustam": {"name": "PAHLAVAN SUPLEX", "path": "behind", "grab": "jab", "throw": "crouch_punch",
			"fly": 0.75, "damage": 140, "quake": 14.0, "vfx": "rock_burst"},
	"babasher": {"name": "SHER POWER SLAM", "path": "slam", "grab": "jab", "throw": "crouch_punch",
			"fly": 0.8, "damage": 150, "quake": 18.0, "vfx": "rock_burst"},
	"tiago": {"name": "CAPOEIRA LAUNCH", "path": "toss", "grab": "jab", "throw": "roundhouse",
			"fly": 0.85, "damage": 120, "quake": 8.0, "vfx": "fire_burst"},
	"meilin": {"name": "DRAGON PALM TOSS", "path": "palm", "grab": "jab", "throw": "special",
			"fly": 0.7, "damage": 120, "quake": 8.0, "vfx": "fire_burst"},
	"samandar": {"name": "BUZKASHI FLING", "path": "fling", "grab": "jab", "throw": "roundhouse",
			"fly": 0.85, "damage": 140, "quake": 12.0, "vfx": "rock_burst"},
	"finn": {"name": "HURLING LAUNCH", "path": "launch", "grab": "jab", "throw": "roundhouse",
			"fly": 0.9, "damage": 135, "quake": 12.0, "vfx": "fire_burst"},
	"buck": {"name": "HOG-TIE SLAM", "path": "slam", "grab": "jab", "throw": "crouch_punch",
			"fly": 0.8, "damage": 150, "quake": 18.0, "vfx": "rock_burst"},
	"laxman": {"name": "FORCE QUIT", "path": "slam", "grab": "jab", "throw": "crouch_punch",
			"fly": 0.75, "damage": 135, "quake": 12.0, "vfx": "fire_burst"},
	"lekan": {"name": "ADUMU LAUNCH", "path": "launch", "grab": "jab", "throw": "roundhouse",
			"fly": 0.9, "damage": 140, "quake": 14.0, "vfx": "rock_burst"},
	"jameel": {"name": "DAGESTAN SPIKE", "path": "spike", "grab": "crouch_punch", "throw": "jab",
			"fly": 0.85, "damage": 150, "quake": 16.0, "vfx": "rock_burst"},
}
const THROWN_STATES := ["thrown", "down", "getup"]
## Each fighter's knockdown clip, as a thrower uses it: the frame where he leaves his feet, the frame
## where he is flat in the air, and the first frame flat on the floor.
const THROWN_FRAMES := {
	"rustam": [0, 12, 19], "babasher": [18, 23, 28], "tiago": [2, 11, 15], "meilin": [0, 9, 12],
	"jameel": [2, 7, 13], "samandar": [7, 13, 20], "finn": [5, 7, 16], "laxman": [9, 13, 25],
	"buck": [0, 7, 15], "lekan": [0, 8, 12],
}
const EXTRA_JUMP := 0.4       # extra jump height on top of the clip's own, in body heights
const WALK_BOOST := 1.2       # extra walking speed on top of the global game speed
const JUMP_DRIFT := 2.1       # sideways jump speed, in walk speeds: enough to jump over the opponent

const GROUND_ATTACKS := ["jab", "roundhouse", "crouch_punch", "crouch_kick", "kick_special", "leap_special"]
const AIR_ATTACKS := ["jump_punch", "jump_kick"]
const AIR_STATES := ["jump", "jump_punch", "jump_kick"]
const ATTACKING := ["throw", "jab", "roundhouse", "crouch_punch", "crouch_kick", "kick_special",
		"leap_special", "jump_punch", "jump_kick", "special", "ultra"]

# Filled from Characters.DATA in setup()
var char_id := "rustam"
var display_name := "RUSTAM"
var max_health := 1000
var walk_speed := 240.0
var push_width := 0.27
var attacks := {}
var special_kind := "fireball"
var special_time := 0.95
var special_release := 0.5
var ultra_time := 3.2
var ultra_release := 0.6
var voice_id := "rustam"
var voice_pitch := 1.0
var def := {}

var player := 1
var cpu := false
var cpu_level := 1        # 0 easy, 1 normal, 2 hard
var combo := 0            # hits taken in the current combo
var opponent: Fighter
var health := 1000
var meter := 0.0          # ultra meter, 0..METER_MAX
var facing := 1
var state := "idle"
var vel := Vector2.ZERO
var slide := 0.0
var floor_y := 640.0
var bounds := Vector2(70.0, 1210.0)
var locked := true
var frozen := false       # held still during the other fighter's ultra cut-in
var hit_landed := false
var special_spawned := false
var special_cd := 0.0
var kick_special_cd := 0.0
var flash := 0.0
var H := 300.0
## Set by main once the round is decided: nothing still in the air can hurt us.
var round_over := false

var _data := {}        # this character's sprite set (shared with a mirror-match twin)
var _counts := {}
var _fps := 12.0
var _visual: Node2D
var _sprite: AnimatedSprite2D
var _dir_log: Array = []      # [[token, time], ...]
var _last_dir := ""
var _time := 0.0
var _hits_done := 0
var _next_hit_at := 0.0
var _blockstun := 0.0
var _impact_done := false
var _props_hit: Array = []
var _throw_t := 0.0
var _throw_victim: Fighter
var _throw_from := 0.0     # where the victim stood when grabbed, relative to us (in facing units)

# CPU brain state
var _cpu_held := {}
var _cpu_pressed := {}
var _cpu_timer := 0.0
var _special_fx: Vfx        # a spirit or glow that travels with a charging special
var _lean := 0.0
var _dust_air := false
var _dash_dust := false
var _shadow := FootShadow.new()
var _cpu_retreat := 0.0     # seconds left of backing off to open up space


func setup(p: int, id: String, data: Dictionary, tint: Color, pitch := 1.0) -> void:
	player = p
	char_id = id
	def = Characters.get_def(id)
	display_name = def["name"]
	max_health = def["health"]
	health = max_health
	walk_speed = def["walk_speed"] * WALK_BOOST
	push_width = def.get("push_width", 0.3)
	attacks = def["attacks"]
	special_kind = def["special"]
	special_time = def["special_time"]
	special_release = def["special_release"]
	ultra_time = def.get("ultra_time", 3.2)
	ultra_release = def.get("ultra_release", 0.6)
	voice_id = def["voice"]
	voice_pitch = pitch
	H = data["body_height"]
	_data = data
	_counts = data["counts"]
	_fps = data["fps"]
	# moved in _physics_process: let Godot smooth it between physics ticks on fast screens
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_shadow.z_index = -4
	add_child(_shadow)
	_visual = Node2D.new()
	add_child(_visual)
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = data["frames"]
	_sprite.centered = false
	_sprite.offset = -data["anchor"]
	_sprite.self_modulate = tint
	_visual.add_child(_sprite)
	_sprite.animation_finished.connect(_on_animation_finished)
	_play("idle")


func reset_for_round(x: float) -> void:
	_lean = 0.0
	_sprite.rotation = 0.0
	_dust_air = false
	_dash_dust = false
	position = Vector2(x, floor_y)
	reset_physics_interpolation()
	health = max_health
	round_over = false
	vel = Vector2.ZERO
	slide = 0.0
	special_cd = 0.0
	kick_special_cd = 0.0
	combo = 0
	state = "idle"
	locked = true
	frozen = false
	_throw_victim = null
	_visual.rotation = 0.0
	_visual.position = Vector2.ZERO
	z_index = 0
	_play("idle")
	# the big rare clips are only kept while they are in use
	release_clip("victory")
	release_clip("ultra")
	gain_meter(0.0)
	health_changed.emit(self, health)


## Round-one entrance (Jameel takes off his papakha). Plays while the fighter is still locked,
## squeezed into `seconds` so it is over before FIGHT!
func play_intro(seconds: float) -> void:
	if not has_anim("intro"):
		return
	state = "intro"
	_play("intro", _length("intro") / seconds)


func has_anim(anim: String) -> bool:
	return _counts.has(anim)


func gain_meter(amount: float) -> void:
	meter = clamp(meter + amount, 0.0, METER_MAX)
	if meter >= METER_MAX * 0.7:
		prepare_clip("ultra")      # nearly full: get the ultra clip ready in the background


## Start loading one of the on-demand clips in the background, ahead of its moment.
func prepare_clip(anim: String) -> void:
	SpriteLibrary.request_anim(_data, anim)


## Let go of a clip once it is over (unless a mirror-match twin is showing it right now).
func release_clip(anim: String) -> void:
	if _sprite.animation == anim:
		return
	if opponent and is_same(opponent._data, _data) and opponent._sprite.animation == anim:
		return
	SpriteLibrary.drop_anim(_data, anim)


# ---------------------------------------------------------------- input layer

## Runs after the normal CPU choice for a giant: no jumping, no crouching, and a share of his
## punches become the two-fisted overhead smash (down + punch).
func _cpu_giant_think() -> void:
	_cpu_held.erase("up")
	_cpu_held.erase("down")
	if _cpu_pressed.get("punch", false) and randf() < 0.4:
		_cpu_held["down"] = true


func _held(a: String) -> bool:
	if cpu:
		return _cpu_held.get(a, false)
	return Input.is_action_pressed("p%d_%s" % [player, a])


func _pressed(a: String) -> bool:
	if cpu:
		return _cpu_pressed.get(a, false)
	return Input.is_action_just_pressed("p%d_%s" % [player, a])


func _forward() -> String:
	return "right" if facing == 1 else "left"


func _back() -> String:
	return "left" if facing == 1 else "right"


func _track_motion() -> void:
	var down := _held("down")
	var fwd := _held(_forward())
	var token := "df" if (down and fwd) else ("d" if down else ("f" if fwd else ""))
	if token != _last_dir and token != "":
		_dir_log.append([token, _time])
	_last_dir = token
	while _dir_log.size() > 0 and _time - _dir_log[0][1] > MOTION_WINDOW:
		_dir_log.pop_front()


func _did_quarter_circle() -> bool:
	var need := ["d", "df", "f"]
	var i := 0
	for e in _dir_log:
		if i < need.size() and e[0] == need[i]:
			i += 1
	return i == need.size()


# ---------------------------------------------------------------- main loop

func _physics_process(delta: float) -> void:
	if frozen:
		_sprite.speed_scale = 0.0
		return
	_sprite.speed_scale = 1.0
	_time += delta
	special_cd = max(special_cd - delta, 0.0)
	kick_special_cd = max(kick_special_cd - delta, 0.0)
	if _special_fx != null and (state != "special"
			or _progress() > float(def["special_fx"].get("until", 1.0))):
		_drop_special_fx()
	if cpu and not locked:
		_cpu_think(delta)
		if def.get("giant", false):
			_cpu_giant_think()
	_track_motion()

	match state:
		"idle", "walk", "crouch", "block", "crouch_block":
			_grounded(delta)
		"jump":
			_airborne(delta)
		"jump_punch", "jump_kick":
			_airborne(delta)
			_attacking()
		"jab", "roundhouse", "crouch_punch", "crouch_kick", "kick_special", "leap_special":
			_attacking()
			_move_during_attack(delta)
		"special":
			if special_kind in ["dash", "snare"]:
				# Jaguar Shot: the special is a charging attack, not a projectile
				_attacking()
				_move_during_attack(delta)
			else:
				_special()
		"ultra":
			_ultra()
		"throw":
			_throwing(delta)
		"thrown":
			# the thrower got interrupted: drop to the floor
			if opponent == null or opponent.state != "throw":
				land_from_throw(0)
		"victory":
			# play into the pose, then hold it
			if has_anim("victory") and _sprite.animation == "victory" \
					and _progress() >= float(VICTORY_HOLD.get(char_id, 0.5)):
				_sprite.pause()

	# knockback slide
	if slide != 0.0:
		position.x += slide * delta
		slide = move_toward(slide, 0.0, 1400.0 * delta)
	_bump_props()
	position.x = clamp(position.x, bounds.x, bounds.y)
	_separate_from_opponent()

	flash = max(flash - delta, 0.0)
	_update_tint()
	if state != "thrown":
		_visual.position.y = -_extra_lift()
	# Rotate the reaction pose around the existing feet anchor only.
	# A local rotation is reflected when the parent faces left.
	if state in ["hit", "block", "crouch_block"]:
		_lean = move_toward(_lean, 0.0, delta * 0.24)
	else:
		_lean = 0.0
	_sprite.rotation = _lean
	_ground_shadow()
	_cpu_pressed.clear()


func _grounded(delta: float) -> void:
	if opponent:
		facing = 1 if opponent.position.x >= position.x else -1
		_visual.scale.x = facing
	if locked:
		_set_idle()
		return
	if _blockstun > 0.0:
		_blockstun -= delta
		return

	var fwd_held := _held(_forward())
	if _pressed("ultra") and meter >= METER_MAX and has_anim("ultra"):
		_request_ultra()
	elif _pressed("special") and _held("down") and kick_special_cd <= 0.0 and has_leap_special():
		_start_leap_special()
	elif _pressed("special") and fwd_held and kick_special_cd <= 0.0 and has_anim("kick_special"):
		_start_kick_special()
	elif _pressed("special") and special_cd <= 0.0:
		_start_special()
	elif _pressed("punch"):
		if _did_quarter_circle() and special_cd <= 0.0:
			_start_special()
		elif fwd_held and _can_throw():
			_start_throw()
		elif _held("down"):
			_start_attack("crouch_punch" if has_anim("crouch_punch") else "crouch_kick")
		else:
			_start_attack("jab")
	elif _pressed("kick"):
		if _did_quarter_circle() and kick_special_cd <= 0.0 and has_anim("kick_special"):
			_start_kick_special()
		else:
			_start_attack("crouch_kick" if _held("down") and has_anim("crouch_kick") else "roundhouse")
	elif _held("up") and has_anim("jump"):
		# The jump clip already contains the vertical motion, so the node stays
		# on the floor and only drifts sideways. The hurtbox follows the arc.
		var dir := int(_held("right")) - int(_held("left"))
		vel = Vector2(dir * walk_speed * JUMP_DRIFT, 0.0)
		state = "jump"
		_play("jump", _length("jump") / JUMP_TIME)
	elif _held(_back()) and _under_threat():
		_guard(_held("down"))
	elif _held("down") and has_anim("crouch_kick"):
		if state != "crouch":
			state = "crouch"
			_hold_pose("crouch_kick", CROUCH_POSE)
	else:
		var dir := int(_held("right")) - int(_held("left"))
		if dir != 0:
			var backwards := dir != facing
			position.x += dir * walk_speed * (0.75 if backwards else 1.0) * delta
			var speed := -1.0 if backwards else 1.0
			if state != "walk" or _sprite.animation != "walk" or sign(_sprite.get_playing_speed()) != sign(speed):
				state = "walk"
				_play("walk", speed)
		else:
			_set_idle()


## True when something is about to hit us, so holding back shows the guard.
func _under_threat() -> bool:
	if opponent == null:
		return false
	var dist: float = abs(opponent.position.x - position.x)
	if opponent.state in ATTACKING and dist < H * 1.6:
		return true
	for n in get_parent().get_children():
		if n is Fireball and n.owner_fighter == opponent:
			if abs(n.position.x - position.x) < H * 2.0:
				return true
	return false


func _guard(crouching: bool) -> void:
	var s := "crouch_block" if crouching and (has_anim("crouch_block") or has_anim("crouch_kick")) else "block"
	if state != s:
		state = s
		var anim := s if has_anim(s) else ("crouch_kick" if crouching else "idle")
		_hold_pose(anim, GUARD_POSE if has_anim(s) else CROUCH_POSE)


func _hold_pose(anim: String, at: float) -> void:
	SpriteLibrary.add_anim(_data, anim)
	_sprite.play(anim)
	_sprite.pause()
	_sprite.frame = int(_counts.get(anim, 1) * at)


func _set_idle() -> void:
	if state != "idle" or _sprite.animation != "idle" or not _sprite.is_playing():
		state = "idle"
		_play("idle")


func _airborne(delta: float) -> void:
	var p := _progress()
	if p > 0.15 and p < 0.85:
		position.x += vel.x * delta
	# attack in the air: punch / kick switch to the matching jump attack mid-flight
	if state == "jump" and not locked:
		var air := ""
		if _pressed("punch"):
			air = "jump_punch"
		elif _pressed("kick"):
			air = "jump_kick"
		if air != "" and has_anim(air):
			state = air
			hit_landed = false
			_hits_done = 0
			_props_hit.clear()
			_play(air, _length(air) / float(attacks[air]["time"]))
			_sprite.frame = int(clampf(p, 0.0, 0.4) * _counts[air])
			Sound.sfx("whoosh", -4.0)


func _jump_lift() -> float:
	## How far above the floor the body is right now: the clip's own arc plus the extra lift.
	if state == "leap_special":
		return _leap_arc() * H * float(attacks["leap_special"].get("lift", 0.0))
	if not state in AIR_STATES:
		return 0.0
	var p := clampf((_progress() - 0.15) / 0.7, 0.0, 1.0)
	return sin(p * PI) * H * (0.75 + EXTRA_JUMP)


## A leaping special's arc, 0 on the floor to 1 at the top: it starts just before the hit
## comes out and is back down shortly after it ends.
func _leap_arc() -> float:
	var span: Vector2 = attacks["leap_special"]["active"]
	var q := clampf((_progress() - span.x * 0.7) / maxf(span.y + 0.12 - span.x * 0.7, 0.01), 0.0, 1.0)
	return sin(q * PI)


## The part of the jump height the clip doesn't contain: the sprite is raised by this much.
func _extra_lift() -> float:
	if state == "leap_special":
		return _leap_arc() * H * float(attacks["leap_special"].get("rise", 0.0))
	if not state in AIR_STATES:
		return 0.0
	var p := clampf((_progress() - 0.15) / 0.7, 0.0, 1.0)
	return sin(p * PI) * H * EXTRA_JUMP


## Fighters stay quiet on ordinary punches and kicks: they only call out their
## special moves and ultra, and speak when they win.
func _start_attack(atk_name: String) -> void:
	state = atk_name
	hit_landed = false
	_hits_done = 0
	_impact_done = false
	_props_hit.clear()
	_play(atk_name, _length(atk_name) / float(attacks[atk_name]["time"]))
	Sound.sfx("whoosh", -4.0)


func _start_kick_special() -> void:
	_start_attack("kick_special")
	kick_special_cd = KICK_SPECIAL_COOLDOWN
	say("kick_special_shout")
	if char_id == "rustam":
		Sound.sfx("spin_whoosh", 0.0, 0.05)


## Down + Special: the fighter's leaping move (a rising uppercut, a flying headbutt...),
## for the fighters who have one. The clip carries part of the leap and "rise" lifts the sprite the
## rest of the way; "lift" is the whole height, for the hit and hurt boxes.
func has_leap_special() -> bool:
	return attacks.has("leap_special") and has_anim("leap_special")


func _start_leap_special() -> void:
	_start_attack("leap_special")
	kick_special_cd = KICK_SPECIAL_COOLDOWN
	say("kick_special_shout")
	Sound.sfx("spin_whoosh", -1.0, 0.05)


## Speak one of this fighter's voice lines.
func say(line: String, chance := 1.0) -> void:
	Sound.voice(voice_id, player, line, chance, voice_pitch)


func _move_during_attack(delta: float) -> void:
	var atk: Dictionary = attacks.get(state, {})
	if not atk.has("move"):
		return
	var active: Vector2 = atk["active"]
	var p := _progress()
	if p >= active.x * 0.8 and p <= active.y:
		if not _dash_dust and state == "special" and special_kind == "dash":
			Vfx.dust(get_parent(), position, 0.72)
			_dash_dust = true
		position.x += facing * float(atk["move"]) * delta


func _attacking() -> void:
	var atk: Dictionary = attacks[state]
	var p := _progress()
	var active: Vector2 = atk["active"]
	if p < active.x or p > active.y or opponent == null:
		return
	var box := get_hitbox(atk["box"])
	box.position.y -= _jump_lift()
	# heavy kicks shake the ground once when they land
	if atk.has("quake") and not _impact_done:
		_impact_done = true
		quake.emit(float(atk["quake"]))
		Sound.sfx("ground_pound", -4.0, 0.05)
		if atk.has("vfx"):
			Vfx.spawn(get_parent(), str(atk["vfx"]), Vector2(box.get_center().x, floor_y), 0.7, facing < 0)
	# attacks also smash stage props
	for prop in get_tree().get_nodes_in_group("props"):
		if not prop.broken and not _props_hit.has(prop) and box.intersects(prop.get_rect()):
			_props_hit.append(prop)
			prop.hit(Vector2(facing * float(atk["push"]) * 2.2, -260.0), int(atk["damage"]))
	var hits := int(atk.get("hits", 1))
	if _hits_done >= hits or _time < _next_hit_at:
		return
	if box.intersects(opponent.get_hurtbox()):
		_hits_done += 1
		_next_hit_at = _time + 0.18
		hit_landed = true
		var contact := box.intersection(opponent.get_hurtbox()).get_center()
		var landed := opponent.take_hit(atk["damage"], atk["push"], atk["hitstun"], facing,
				bool(atk.get("low", false)), contact)
		if landed:
			Sound.sfx(atk["sfx"])
			gain_meter(9.0)
			if atk.has("vfx"):
				Vfx.spawn(get_parent(), str(atk["vfx"]), contact, 0.55)
		else:
			gain_meter(3.0)


func _start_special() -> void:
	_dash_dust = false
	state = "special"
	special_spawned = false
	special_cd = SPECIAL_COOLDOWN
	hit_landed = false
	_hits_done = 0
	_impact_done = false
	_props_hit.clear()
	if special_kind in ["dash", "snare"]:
		Sound.sfx("spin_whoosh", -2.0, 0.05)
	_play("special", _length("special") / special_time)
	say("special_shout")
	_show_special_fx()


## Some charging specials carry an effect with them: Jameel's mountain eagle, Finn's green fist.
func _show_special_fx() -> void:
	_drop_special_fx()
	if not def.has("special_fx"):
		return
	var fx: Dictionary = def["special_fx"]
	var at: Vector2 = fx["at"]
	_special_fx = Vfx.spawn(_visual, str(fx["name"]), at * H, float(fx["scale"]), false, 1)
	if _special_fx:
		_special_fx.modulate.a = 0.0
		create_tween().tween_property(_special_fx, "modulate:a", float(fx.get("alpha", 1.0)), 0.12)


func _drop_special_fx() -> void:
	if _special_fx == null or not is_instance_valid(_special_fx):
		_special_fx = null
		return
	var gone := _special_fx
	_special_fx = null
	var tw := create_tween()
	tw.tween_property(gone, "modulate:a", 0.0, 0.18)
	tw.tween_callback(gone.queue_free)


func _special() -> void:
	if not special_spawned and _progress() >= special_release:
		special_spawned = true
		var shot := Fireball.new()
		shot.owner_fighter = self
		shot.direction = facing
		shot.kind = special_kind
		if special_kind == "shockwave":
			# rolls along the floor from where his fists hit the ground
			shot.position = Vector2(position.x + facing * H * 0.45, floor_y)
			Sound.sfx("ground_pound", 0.0, 0.03)
			quake.emit(14.0)
		else:
			shot.position = position + Vector2(facing * H * 0.55, -H * float(def.get("special_height", 0.62)))
			Sound.sfx("fireball_launch", -2.0, 0.03)
		get_parent().add_child(shot)


# ---------------------------------------------------------------- ultra

## Hit flash, or the glowing aura while an ultra powers up.
## Up close, grounded, and the opponent is standing or crouching (not mid-air, not already down).
func _can_throw() -> bool:
	if opponent == null or not THROWS.has(char_id) or opponent.def.get("unthrowable", false):
		return false
	if opponent.state in AIR_STATES or opponent.state in THROWN_STATES or opponent.state in ["ko", "throw", "ultra", "intro"]:
		return false
	return abs(opponent.position.x - position.x) < H * THROW_RANGE + opponent.H * 0.3


func _start_throw() -> void:
	var th: Dictionary = THROWS[char_id]
	state = "throw"
	_throw_t = 0.0
	_throw_victim = opponent
	_throw_from = maxf(abs(opponent.position.x - position.x), H * 0.38)
	if has_anim("throw"):
		_play("throw", _length("throw") / THROW_CLIP_TIME)
	else:
		_hold_pose(str(th["grab"]), 0.5)
	Sound.sfx("block", -2.0)
	say("kick_special_shout")
	opponent.get_thrown(self)
	threw.emit(self, str(th["name"]))


## Called on the victim: let go of whatever he was doing and hang in our grip.
func get_thrown(by: Fighter) -> void:
	state = "thrown"
	slide = 0.0
	vel = Vector2.ZERO
	_blockstun = 0.0
	z_index = by.z_index + 1
	prepare_clip("knockdown")
	_hold_pose("hit", 0.1)
	say("hurt1", 1.0)


func _throwing(_delta: float) -> void:
	var v := _throw_victim
	if v == null or v.state != "thrown":
		# the victim is down (or got away): let the follow-through finish
		if not _sprite.animation in [str(THROWS[char_id]["throw"]), "throw"]:
			_set_idle()
		return
	var th: Dictionary = THROWS[char_id]
	_throw_t += get_physics_process_delta_time()
	var d0 := _throw_from
	if has_anim("throw"):
		_throw_with_clip(v, th)
		return
	if _throw_t < THROW_GRAB:
		# the grab: pull him in close
		v._place_thrown(position.x + facing * lerpf(d0, H * 0.38, _throw_t / THROW_GRAB), 0.0, 0.0)
		return
	if _sprite.animation != str(th["throw"]):
		_play(str(th["throw"]), _length(str(th["throw"])) / (float(th["fly"]) + 0.25))
		Sound.sfx("spin_whoosh", -2.0, 0.05)
	d0 = H * 0.38
	var u := clampf((_throw_t - THROW_GRAB) / float(th["fly"]), 0.0, 1.0)
	var dx := d0
	var lift := 0.0
	var rot := 0.0
	match str(th["path"]):
		"behind":   # suplex: over our head, lands behind us head-first
			dx = lerpf(d0, -d0 * 1.6, u)
			lift = sin(u * PI) * H * 0.8
			rot = -facing * PI * u
		"slam":     # power slam: lifted high in front, driven straight down
			var up := minf(u / 0.55, 1.0)
			lift = H * 0.7 * (sin(up * PI * 0.5) if u < 0.55 else 1.0 - pow((u - 0.55) / 0.45, 2.0))
			dx = d0 + H * 0.25 * u
			rot = facing * PI * 0.5 * up
		"spike":    # wrestler's lift: hoisted over the shoulder, one full turn, spiked down
			lift = sin(u * PI) * H * 0.75
			dx = d0 + H * 0.5 * u
			rot = facing * TAU * u * 0.75
		"toss":     # kicked up and away, spinning
			dx = d0 + H * 2.3 * u
			lift = sin(u * PI) * H * 0.6
			rot = facing * TAU * 1.5 * u
		"fling":    # buzkashi: slung around and hurled far behind, spinning like the goat
			dx = lerpf(d0, -H * 2.2, u)
			lift = sin(u * PI) * H * 0.55
			rot = -facing * TAU * 1.25 * u
		"launch":   # hurled up and over like a sliotar, landing far away
			dx = d0 + H * 2.0 * u
			lift = sin(u * PI) * H * 0.85
			rot = facing * TAU * u
		"palm":     # blasted flat across the stage
			dx = d0 + H * 2.8 * (1.0 - pow(1.0 - u, 2.0))
			lift = sin(u * PI) * H * 0.3
			rot = facing * PI * 0.5 * minf(u * 3.0, 1.0)
	v._place_thrown(position.x + facing * dx, lift, rot)
	if u >= 1.0:
		_throw_land(v, th)


## The throw clip shows him seize the opponent, heave him overhead and slam him down in front.
## The victim rides those hands: beats = when the clip grabs, has him overhead, lets go, and he lands.
## He is not a stiff figure being moved about: he flinches when seized, is swept off his feet onto
## his back as he is hoisted (the falling frames of his own knockdown clip), kicks and twists while
## he is held up, and comes down flat, where the knockdown clip carries straight on.
func _throw_with_clip(v: Fighter, th: Dictionary) -> void:
	var beats: Array = th.get("beats", THROW_BEATS)
	var q := clampf(_throw_t / THROW_CLIP_TIME, 0.0, 1.0)
	var near := H * 0.36
	var fall: Array = v._thrown_frames()       # knockdown frames: leaving his feet, flat in the air, flat on the floor
	var grip := Vector2(position.x + facing * near, floor_y - v.H * 0.5)             # seized, chest to chest
	var above := Vector2(position.x + facing * H * 0.04,
			floor_y - H * float(th.get("hold", 1.2)) - v.H * 0.08)                         # lying on his raised hands
	var drop_x := clampf(position.x + facing * H * 0.62, bounds.x, bounds.y)        # where his feet point lands
	if q < beats[0]:
		# reaching in: he is pulled into the grip and flinches
		var u := q / float(beats[0])
		v._hold_pose("hit", lerpf(0.1, 0.5, u))
		v._carry(position.x + facing * lerpf(_throw_from, near, smoothstep(0.0, 1.0, u)), Vector2.INF, 0.0)
	elif q < beats[1]:
		# hoisted: his feet leave the floor and he tips onto his back on the thrower's hands
		var u := smoothstep(0.0, 1.0, (q - float(beats[0])) / (float(beats[1]) - float(beats[0])))
		v._hold_frame("knockdown", int(round(lerpf(fall[0], fall[1], u))))
		var c := grip.lerp(above, u) + Vector2(facing * H * 0.2 * sin(u * PI), 0.0)
		v._carry(grip.x, c, -facing * 0.3 * sin(u * PI))
	elif q < beats[2]:
		# held up there for a beat: he kicks and twists
		v._hold_frame("knockdown", int(fall[1]) + int(round(sin(_time * 24.0))))
		v._carry(grip.x, above + Vector2(0.0, H * 0.02 * sin(_time * 26.0)), 0.1 * sin(_time * 17.0))
	else:
		# driven down flat in front of the thrower
		var u := clampf((q - float(beats[2])) / (float(beats[3]) - float(beats[2])), 0.0, 1.0)
		v._hold_frame("knockdown", int(round(lerpf(fall[1], fall[2], u * u))))
		var rest := Vector2(drop_x, floor_y) + v._frame_centre() * Vector2(v._visual.scale.x, 1.0)
		var c := Vector2(lerpf(above.x, rest.x, pow(u, 0.7)), lerpf(above.y, rest.y, u * u))
		v._carry(drop_x, c, facing * 0.35 * sin(u * PI))
	if q >= beats[3]:
		_throw_land(v, th)


func _throw_land(v: Fighter, th: Dictionary) -> void:
	_throw_victim = null
	quake.emit(float(th["quake"]))
	Sound.sfx("ground_pound", 0.0, 0.05)
	Sound.sfx("body_fall", 0.0, 0.02)
	Sound.sfx("punch")
	Vfx.spawn(get_parent(), str(th["vfx"]), Vector2(v.position.x, floor_y - v.H * 0.15), 0.8)
	gain_meter(12.0)
	v.land_from_throw(int(th["damage"]))


## Called on the victim by the thrower each frame: x on the floor, height above it, body spin.
func _place_thrown(x: float, lift: float, rot: float) -> void:
	position.x = clampf(x, bounds.x, bounds.y)
	position.y = floor_y
	# spin around the middle of the body, not the feet
	var pivot := Vector2(0, -H * 0.5)
	_visual.rotation = rot
	_visual.position = pivot - pivot.rotated(rot) + Vector2(0, -lift)


func _thrown_frames() -> Array:
	var n := int(_counts.get("knockdown", 1))
	return THROWN_FRAMES.get(char_id, [0, int(n * 0.4), int(n * 0.6)])


func _hold_frame(anim: String, index: int) -> void:
	SpriteLibrary.add_anim(_data, anim)
	_sprite.play(anim)
	_sprite.pause()
	_sprite.frame = clampi(index, 0, int(_counts.get(anim, 1)) - 1)


## Where the visible part of the frame now showing sits, measured from the feet point (not flipped).
func _frame_centre() -> Vector2:
	var tex := _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	if tex is AtlasTexture:
		var at := tex as AtlasTexture
		return at.margin.position + at.region.size * 0.5 + _sprite.offset
	return Vector2(0, -H * 0.5)


## Called on the victim by the thrower each frame while a throw clip plays: feet point at x on the
## floor, the middle of his body at `centre` on screen, turned by rot. Vector2.INF = standing as he is.
func _carry(x: float, centre: Vector2, rot: float) -> void:
	position.x = clampf(x, bounds.x, bounds.y)
	position.y = floor_y
	if centre == Vector2.INF:
		_visual.rotation = 0.0
		_visual.position = Vector2.ZERO
		return
	var c := _frame_centre() * Vector2(_visual.scale.x, 1.0)
	_visual.rotation = rot
	_visual.position = centre - position - c.rotated(rot)


func land_from_throw(damage: int) -> void:
	Vfx.dust(get_parent(), position, 1.45)
	_visual.rotation = 0.0
	_visual.position = Vector2.ZERO
	z_index = 0
	combo = 1
	if round_over:
		damage = 0
	health = max(health - damage, 0)
	flash = 0.1
	gain_meter(6.0)
	health_changed.emit(self, health)
	landed_hit.emit(self, false)
	if health <= 0:
		state = "ko"
		_play("knockdown", 2.0)
		_sprite.frame = int(_thrown_frames()[2])
		say("ko_cry")
		knocked_out.emit(self)
	else:
		state = "down"
		# carry on with the fall clip from where he is already flat on the floor
		_play("knockdown", 1.6)
		_sprite.frame = int(_thrown_frames()[2])


func _update_tint() -> void:
	if flash > 0.0:
		_sprite.modulate = Color(2.2, 2.2, 2.2)
	elif state in ["ultra", "ultra_wait"] and not special_spawned:
		var pulse := 0.75 + 0.25 * sin(_time * 22.0)
		var auras := {"beam": Color(0.55, 0.8, 1.6), "quake": Color(1.6, 1.15, 0.45), "rush": Color(0.75, 1.6, 0.6), "dragon": Color(1.7, 1.35, 0.4), "lion": Color(1.8, 1.4, 0.45), "avalanche": Color(1.1, 1.4, 1.9), "banshee": Color(0.5, 1.8, 0.8), "crash": Color(0.4, 1.3, 2.0), "stampede": Color(1.8, 1.3, 0.4), "tembo": Color(1.9, 1.55, 0.6)}
		var aura: Color = auras.get(str(def.get("ultra", "beam")), Color(1.6, 1.15, 0.45))
		_sprite.modulate = Color.WHITE.lerp(aura, pulse * 0.5)
	else:
		_sprite.modulate = Color.WHITE


func _request_ultra() -> void:
	meter = 0.0
	state = "ultra_wait"
	special_spawned = false
	_hold_pose("ultra", 0.0)
	_update_tint()
	ultra_requested.emit(self)


## Called by main after the cut-in: play the ultra animation for real.
func begin_ultra() -> void:
	state = "ultra"
	special_spawned = false
	_play("ultra", _length("ultra") / ultra_time)
	say("ultra_shout")
	Sound.sfx("ultra_charge", 0.0, 0.0)


func _ultra() -> void:
	if not special_spawned and _progress() >= ultra_release:
		special_spawned = true
		var fx := UltraFx.new()
		fx.owner_fighter = self
		fx.kind = str(def.get("ultra", "beam"))
		fx.damage = int(def.get("ultra_damage", 300))
		get_parent().add_child(fx)


## Round won: strike this fighter's own victory pose.
func celebrate() -> void:
	if state == "ko":
		return
	locked = true
	state = "victory"
	vel = Vector2.ZERO
	slide = 0.0
	if opponent:
		facing = 1 if opponent.position.x >= position.x else -1
		_visual.scale.x = facing
	_play("victory" if has_anim("victory") else "idle")


# ---------------------------------------------------------------- getting hit

## Returns true if the hit connected, false if it was blocked or ignored.
## Every attack can be blocked by holding back, standing or crouching.
func take_hit(damage: int, push: float, hitstun: float, from_dir: int, low := false, contact := Vector2.INF) -> bool:
	if state == "ko" or state in THROWN_STATES or round_over:
		return false
	var can_guard: bool = state in ["idle", "walk", "crouch", "block", "crouch_block"] and not locked
	# any attack can be blocked by holding back, standing or crouching
	var blocking: bool = can_guard and _held(_back())
	if contact == Vector2.INF:
		contact = position + Vector2(-from_dir * H * 0.15, -H * (0.22 if low else 0.55))
	Vfx.impact(get_parent(), contact, from_dir, damage, blocking)
	if blocking:
		health = max(health - int(damage * 0.1), 1)
		slide = push * 0.6 * from_dir
		_lean = 0.017 * facing * from_dir
		flash = 0.05
		_blockstun = BLOCKSTUN
		_guard(_held("down"))
		gain_meter(2.0)
		Sound.sfx("block")
		landed_hit.emit(self, true)
		health_changed.emit(self, health)
		return false

	# a giant shrugs off light blows: they hurt him but do not stop what he is doing
	if damage < int(def.get("armor", 0)) and health - damage > 0 and state != "hit":
		health -= damage
		flash = 0.08
		gain_meter(5.0)
		health_changed.emit(self, health)
		landed_hit.emit(self, false)
		return true

	# hits that land while already stunned chain into a combo
	combo = combo + 1 if state == "hit" else 1
	health = max(health - damage, 0)
	slide = push * from_dir
	flash = 0.08
	vel = Vector2.ZERO
	position.y = floor_y
	gain_meter(5.0)
	health_changed.emit(self, health)
	landed_hit.emit(self, false)
	if health <= 0:
		state = "ko"
		_play("knockdown")
		say("ko_cry")
		_after(_length("knockdown") * 0.55, func():
			Sound.sfx("body_fall", 0.0, 0.02)
			if state == "ko":
				Vfx.dust(get_parent(), position, 1.25))
		knocked_out.emit(self)
	else:
		state = "hit"
		_lean = facing * from_dir * clampf(damage / 2500.0, 0.021, 0.044)
		_play("hit", _length("hit") / max(hitstun, HIT_TIME))
		say("hurt1" if randf() < 0.5 else "hurt2", 0.7)
	return true


## Run `fn` after `seconds`, on a timer owned by this fighter: if the fighter is removed
## first (back to the menu mid-fall), the timer goes with it and nothing fires.
func _after(seconds: float, fn: Callable) -> void:
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = maxf(seconds, 0.01)
	t.timeout.connect(fn)
	t.timeout.connect(t.queue_free)
	add_child(t)
	t.start()


func _on_animation_finished() -> void:
	if state == "intro":
		state = "idle"
		_play("idle")
		return
	if state == "down":
		# lie there a beat, then get up by playing the fall backwards
		_after(0.35, func():
			if state == "down":
				state = "getup"
				_play("knockdown", -2.2))
		return
	if state == "getup" or state == "throw":
		state = "idle"
		_play("idle")
		return
	if state in GROUND_ATTACKS or state in AIR_STATES or state in ["special", "hit", "ultra"]:
		var was_ultra := state == "ultra"
		state = "idle"
		_play("idle")
		if was_ultra:
			release_clip("ultra")


# ---------------------------------------------------------------- boxes

func get_hurtbox() -> Rect2:
	var low: bool = state in ["crouch", "crouch_kick", "crouch_punch", "crouch_block"]
	var h := H * (0.62 if low else 0.95)
	if state == "ko" or state in THROWN_STATES:
		h = H * 0.25
	if state in AIR_STATES:
		h = H * 0.6   # tucked
	var lift := _jump_lift()
	return Rect2(position.x - H * 0.2, position.y - h - lift, H * 0.4, h)


func get_hitbox(box: Rect2) -> Rect2:
	var x := box.position.x * H
	var w := box.size.x * H
	var left := position.x + (x if facing == 1 else -x - w)
	return Rect2(left, position.y + box.position.y * H, w, box.size.y * H)


## A fighter sent flying crashes through props; a walking fighter nudges them along.
func _bump_props() -> void:
	var me := get_hurtbox()
	for prop in get_tree().get_nodes_in_group("props"):
		if prop.broken or not me.intersects(prop.get_rect()):
			continue
		if state in ["hit", "ko"] and abs(slide) > 120.0:
			prop.hit(Vector2(slide * 1.4, -320.0), 45)
		elif state == "walk":
			var dir: float = sign(prop.position.x - position.x)
			prop.hit(Vector2(dir * 90.0, -40.0), 0, true)


## Push boxes: the two fighters never overlap, on the ground or in the air.
## Each pushes half the overlap; against a wall the other one takes all of it.
func _separate_from_opponent() -> void:
	if opponent == null or state == "ko" or opponent.state == "ko":
		return
	if state in ["throw", "thrown"] or opponent.state in ["throw", "thrown"]:
		return
	# a jumping fighter sails over the other one's head; push apart only once he lands
	if _jump_lift() > H * 0.3 or opponent._jump_lift() > opponent.H * 0.3:
		return
	var min_gap: float = H * push_width + opponent.H * opponent.push_width
	var gap := position.x - opponent.position.x
	if abs(gap) >= min_gap:
		return
	var side := 1.0 if gap > 0.0 else (-1.0 if gap < 0.0 else float(-facing))
	var overlap: float = min_gap - abs(gap)
	var mine := clampf(position.x + side * overlap * 0.5, bounds.x, bounds.y)
	var moved: float = abs(mine - position.x)
	position.x = mine
	var theirs := clampf(opponent.position.x - side * (overlap - moved), opponent.bounds.x, opponent.bounds.y)
	opponent.position.x = theirs


# ---------------------------------------------------------------- animation helpers

func _play(anim: String, speed := 1.0) -> void:
	# A negative speed plays the clip backwards (used for walking backwards).
	if not has_anim(anim):
		anim = "idle"
	SpriteLibrary.add_anim(_data, anim)     # on-demand clips load here if they weren't asked for ahead
	_sprite.play(anim, speed, speed < 0.0)


func _length(anim: String) -> float:
	return float(_counts.get(anim, 12)) / _fps


func _progress() -> float:
	var n := float(_counts.get(_sprite.animation, 1))
	return (_sprite.frame + _sprite.frame_progress) / n


# ---------------------------------------------------------------- CPU brain

func _cpu_think(delta: float) -> void:
	_cpu_timer -= delta
	if _cpu_timer > 0.0 or opponent == null:
		return
	var think: Array = [[0.35, 0.70], [0.18, 0.45], [0.10, 0.26]][cpu_level]
	var block_chance: float = [0.25, 0.55, 0.82][cpu_level]
	var special_chance: float = [0.15, 0.30, 0.40][cpu_level]
	_cpu_timer = randf_range(think[0], think[1]) * float(def.get("cpu_pace", 1.0))
	_cpu_held.clear()
	var dist: float = abs(opponent.position.x - position.x)
	# its ranges are measured in body heights; a giant's are shortened to what his arms really reach
	var R: float = H * float(def.get("cpu_range", 1.0))
	if def.get("giant", false):
		block_chance *= 0.35            # he trusts his hide more than his guard
	var fwd := _forward()
	var back := _back()

	if meter >= METER_MAX and randf() < 0.6:
		_cpu_pressed["ultra"] = true
		return

	# Deal with incoming specials: jump a shockwave, block a fireball.
	for n in get_parent().get_children():
		if n is Fireball and n.owner_fighter == opponent:
			var gap: float = (n.position.x - position.x) * -n.direction
			if gap > 0.0 and gap < R * 1.3 and randf() < block_chance:
				if n.kind == "shockwave" and has_anim("jump"):
					_cpu_held["up"] = true
				else:
					_cpu_held[back] = true
				return

	# Block when the opponent is attacking up close.
	if opponent.state in ATTACKING and dist < R * 1.1 and randf() < block_chance:
		_cpu_held[back] = true
		if opponent.state == "crouch_kick":
			_cpu_held["down"] = true
		return

	# Fighters with a leaping move use it to knock a jumping opponent out of the air.
	var can_leap: bool = has_leap_special() and kick_special_cd <= 0.0 and state in ["idle", "walk"]
	if can_leap and opponent.state in AIR_STATES and dist < R * 1.2 \
			and randf() < [0.2, 0.45, 0.7][cpu_level]:
		_cpu_held["down"] = true
		_cpu_pressed["special"] = true
		return

	# The CPU fights from a distance: it likes about a body-length and a half of space, steps in
	# to strike, then backs out again, so special moves get room to be thrown and seen.
	var keep: float = R * 1.45
	var wall_behind: bool = (position.x - bounds.x < R * 0.5) if facing == 1 else (bounds.y - position.x < R * 0.5)
	_cpu_retreat -= _cpu_timer
	if _cpu_retreat > 0.0 and not wall_behind and dist < keep:
		_cpu_held[back] = true
		if dist < R * 0.9 and randf() < 0.25:
			_cpu_held["up"] = true          # hop back out of trouble
		return
	_cpu_retreat = 0.0

	if dist > R * 1.9:
		# far away: throw the special, otherwise walk up to fighting distance
		if special_cd <= 0.0 and randf() < special_chance * 2.0:
			_cpu_pressed["special"] = true
		elif randf() < 0.12:
			_cpu_held["up"] = true
			_cpu_held[fwd] = true
		else:
			_cpu_held[fwd] = true
	elif dist > R * 1.0:
		# its favourite range: specials, a lunge in, or a little footwork
		var r := randf()
		if r < special_chance and special_cd <= 0.0:
			_cpu_pressed["special"] = true
		elif r < special_chance + 0.16 and kick_special_cd <= 0.0:
			_cpu_held[fwd] = true
			_cpu_pressed["special"] = true
		elif r < special_chance + 0.30:
			_cpu_held["up"] = true
			_cpu_held[fwd] = true
		elif r < special_chance + 0.50 or dist > keep:
			_cpu_held[fwd] = true           # step in to strike
		elif r < special_chance + 0.62 and not wall_behind:
			_cpu_held[back] = true
	elif dist > R * 0.72:
		var r := randf()
		if r < 0.30:
			_cpu_pressed["kick"] = true
		elif r < 0.45:
			_cpu_held["down"] = true
			_cpu_pressed["kick"] = true
		elif r < 0.60:
			_cpu_held[fwd] = true
		elif r < 0.72 and kick_special_cd <= 0.0:
			_cpu_held[fwd] = true
			_cpu_pressed["special"] = true
		elif r < 0.84 and can_leap:
			_cpu_held["down"] = true
			_cpu_pressed["special"] = true
		else:
			_cpu_retreat = randf_range(0.5, 1.0)
			_cpu_held[back] = true
	else:
		if _can_throw() and randf() < [0.10, 0.18, 0.28][cpu_level]:
			_cpu_held[fwd] = true
			_cpu_pressed["punch"] = true
			_cpu_retreat = 0.9
			return
		var r := randf()
		if r < 0.22:
			_cpu_pressed["punch"] = true
		elif r < 0.38:
			_cpu_pressed["kick"] = true
		elif r < 0.49:
			_cpu_held["down"] = true
			_cpu_pressed["punch"] = true
		elif r < 0.60:
			_cpu_held["down"] = true
			_cpu_pressed["kick"] = true
		else:
			# done trading blows up close: back out to its own range
			_cpu_retreat = randf_range(0.7, 1.3)
			_cpu_held[back] = true
	# press an attack while already airborne
	if state == "jump" and randf() < 0.5:
		_cpu_pressed["kick" if randf() < 0.5 else "punch"] = true


# The painted jump already contains part of the arc. Use the whole lift here.
class FootShadow extends Node2D:
	var height_ratio := 0.0
	var grounded_width := 1.0

	func _draw() -> void:
		var strength := 1.0 - height_ratio * 0.72
		draw_set_transform(Vector2(0, 2), 0.0, Vector2(grounded_width * (1.0 - height_ratio * 0.34), 0.14))
		for i in 7:
			draw_circle(Vector2.ZERO, 118.0 - i * 12.0, Color(0.045, 0.026, 0.04, strength * (0.035 + i * 0.014)))


func _ground_shadow() -> void:
	var lift := _jump_lift()
	if state == "thrown":
		lift = maxf(0.0, -_visual.position.y)
	var above := lift > 12.0 and state != "thrown"
	if above != _dust_air and state != "thrown":
		Vfx.dust(get_parent(), position, 0.54 if above else 0.86)
	_dust_air = above
	_shadow.height_ratio = clampf(lift / H, 0.0, 1.0)
	_shadow.grounded_width = H / 346.0 * (1.32 if state in ["ko", "down"] else 1.0)
	_shadow.queue_redraw()
