extends Node2D
## DANGAL — game flow:
## title -> character select -> stage select -> versus close-ups -> rounds (intro, fight, ko)
## -> victory close-ups. Also: pause menu, hit-stop, combo counter, ultra meter + in-fight ultra name,
## animated stage backgrounds, CPU difficulty.

const GAME_TITLE := "DANGAL"
## Overall fight speed: 1.0 is the clips' natural pace; higher is snappier arcade action.
const GAME_SPEED := 1.04
const FLOOR_Y := 640.0
const ROUND_TIME := 99.0
const WINS_NEEDED := 2
const STAGES := [
	{"name": "KARACHI ROOFTOP", "image": "res://assets/stage/karachi_rooftop.png", "music": "stage_karachi",
		"video": "res://assets/stage/karachi_crowd_loop.ogv",
		"props": [["crate", 105.0], ["matka", 235.0], ["drum", 1165.0], ["crate", 1045.0]]},
	{"name": "HUNZA VALLEY", "home": "babasher", "image": "res://assets/stage/hunza_valley.png", "music": "stage_hunza",
		"video": "res://assets/stage/hunza_crowd_loop.ogv",
		"props": [["firewood", 120.0], ["basket", 250.0], ["copper_pot", 1170.0], ["basket", 1050.0]]},
	{"name": "AMAZON JUNGLE", "home": "tiago", "image": "res://assets/stage/amazon_jungle.png", "music": "stage_amazon",
		"video": "res://assets/stage/amazon_loop.ogv",
		"props": [["crate", 110.0], ["basket", 240.0], ["firewood", 1160.0], ["crate", 1040.0]]},
	{"name": "CHINA TEMPLE", "home": "meilin", "image": "res://assets/stage/china_temple.png", "music": "stage_china",
		"video": "res://assets/stage/china_loop.ogv",
		"props": [["copper_pot", 115.0], ["crate", 245.0], ["matka", 1165.0], ["basket", 1045.0]]},
	{"name": "DAGESTAN VILLAGE", "home": "jameel", "image": "res://assets/stage/dagestan_village.png", "music": "stage_dagestan",
		"video": "res://assets/stage/dagestan_loop.ogv",
		"props": [["matka", 110.0], ["firewood", 240.0], ["basket", 1165.0], ["copper_pot", 1045.0]]},
	{"name": "SHIRAZ PINK MOSQUE", "home": "rustam", "image": "res://assets/stage/iran_mosque.png", "music": "stage_iran",
		"video": "res://assets/stage/iran_loop.ogv", "crowd": "res://assets/audio/sfx/crowd_iran.ogg",
		"props": [["copper_pot", 115.0], ["basket", 245.0], ["matka", 1165.0], ["copper_pot", 1045.0]]},
	{"name": "KABUL KITE ROOFTOP", "image": "res://assets/stage/kabul_rooftop.png", "music": "stage_kabul",
		"video": "res://assets/stage/kabul_loop.ogv", "crowd": "res://assets/audio/sfx/crowd_kabul.ogg",
		"props": [["matka", 112.0], ["basket", 242.0], ["crate", 1162.0], ["copper_pot", 1042.0]]},
	{"name": "OLD KABUL AIRFIELD", "home": "samandar", "image": "res://assets/stage/afghan_airfield.png", "music": "stage_kabul",
		"video": "res://assets/stage/afghan_airfield_loop.ogv", "crowd": "res://assets/audio/sfx/crowd_kabul.ogg",
		"props": [["drum", 110.0], ["crate", 240.0], ["drum", 1165.0], ["crate", 1045.0]]},
	{"name": "WILD ATLANTIC COAST", "home": "finn", "image": "res://assets/stage/irish_beach.png", "music": "stage_ireland",
		"video": "res://assets/stage/irish_beach_loop.ogv", "crowd": "res://assets/audio/sfx/crowd_beach.ogg",
		"props": [["basket", 115.0], ["crate", 245.0], ["firewood", 1160.0], ["basket", 1045.0]]},
	{"name": "GANGA GHAT, VARANASI", "home": "laxman", "image": "res://assets/stage/ganga_ghat.png", "music": "stage_india",
		"video": "res://assets/stage/ganga_ghat_loop.ogv", "crowd": "res://assets/audio/sfx/crowd_ganga.ogg",
		"props": [["matka", 115.0], ["basket", 245.0], ["copper_pot", 1160.0], ["matka", 1045.0]]},
	{"name": "TEXAS RANCH, AMARILLO", "home": "buck", "image": "res://assets/stage/texas_ranch.png", "music": "stage_texas",
		"video": "res://assets/stage/texas_ranch_loop.ogv", "crowd": "res://assets/audio/sfx/crowd_ranch.ogg",
		"props": [["crate", 115.0], ["firewood", 245.0], ["crate", 1160.0], ["basket", 1045.0]]},
	{"name": "MAASAI VILLAGE, NAROK", "home": "lekan", "image": "res://assets/stage/maasai_village.png", "music": "stage_kenya",
		"video": "res://assets/stage/maasai_village_loop.ogv", "crowd": "res://assets/audio/sfx/crowd_maasai.ogg",
		"props": [["basket", 115.0], ["firewood", 245.0], ["basket", 1160.0], ["firewood", 1045.0]]},
	# the arcade's last fight only: not offered when choosing a stage
	{"name": "THE DEMON'S PEAK, DAMAVAND", "home": "boss", "hidden": true, "snow": true,
		"image": "res://assets/stage/demon_peak.png", "music": "stage_dagestan", "props": []},
]
const LEVELS := ["EASY", "NORMAL", "HARD"]
const TITLE_ITEMS := ["ARCADE", "VERSUS", "OPTIONS", "HOW TO PLAY", "QUIT"]
const TITLE_HINTS := {"ARCADE": "Travel the world and beat every fighter", "VERSUS": "Two players, head to head",
		"OPTIONS": "CPU level, display and sound", "HOW TO PLAY": "Controls and every fighter's moves",
		"QUIT": "Leave the game"}
const OPTION_ITEMS := ["CPU LEVEL", "DISPLAY", "MUSIC", "SOUND", "BACK"]
const OPTION_HINTS := {"CPU LEVEL": "How hard the computer fights", "DISPLAY": "F11 switches at any time",
		"MUSIC": "Music volume", "SOUND": "Voices, hits and crowd volume", "BACK": "Return to the menu"}
const SETTINGS_PATH := "user://settings.cfg"
## Screens that show the stage; on every other screen the HUD covers it completely.
const STAGE_PHASES := ["stage", "intro", "fight", "ko"]
## Menu colours: gold on near-black, with an ember-red highlight (matches the logo).
const GOLD := Color(1.0, 0.82, 0.32)
const INK := Color(0.03, 0.02, 0.04)
const PAUSE_ITEMS := ["RESUME", "HOW TO PLAY", "CHARACTER SELECT", "TITLE SCREEN"]

## How to Play: [action, player 1 keys, player 2 keys, joypad]
const HELP_CONTROLS := [
	["Move / jump / crouch", "W A S D", "Arrow keys", "D-pad or left stick"],
	["Punch", "J", "Numpad 1", "X  /  Square"],
	["Kick", "K", "Numpad 2", "A  /  Cross"],
	["Special", "L", "Numpad 3", "B  /  Circle"],
	["Ultra (meter full)", "I", "Numpad 4", "Y  /  Triangle"],
	["Pause / menu", "Enter", "Enter", "Start"],
]
## [move, how to do it]. "Forward" means towards your opponent.
const HELP_PAGES := 3
const HELP_MOVES := [
	["Jab / Palm strike", "Punch"],
	["Roundhouse / Push kick", "Kick"],
	["Crouch punch", "Hold Down + Punch"],
	["Low sweep", "Hold Down + Kick"],
	["Jump attack", "Jump (Up), then Punch or Kick in the air"],
	["Jump over", "Jump towards your opponent to land behind him"],
	["Block", "Hold Back (away from your opponent). Hold Back + Down to block crouching"],
	["Special", "Special   or   Down, Down-Forward, Forward + Punch"],
	["Kick special", "Forward + Special   or   Down, Down-Forward, Forward + Kick"],
	["Leaping special", "Down + Special  (fighters with a rising or flying move)"],
	["Throw", "Up close: Forward + Punch  (every fighter has his own slam)"],
	["Ultra", "Fill the blue meter, then press Ultra"],
]

var p1: Fighter
var p2: Fighter
var phase := "title"   # title, select, stage, versus, intro, fight, ko, victory
var phase_time := 0.0
var round_num := 1
var wins := {1: 0, 2: 0}
var clock := ROUND_TIME
var banner := ""
var winner_text := ""
var shake := 0.0
var hud: Control
var _fps_label: Label
var world: Node2D
var _shown_banner := ""
var _banner_age := 0.0
var _pan := 0.0
var bg: Sprite2D
var bg_video: VideoStreamPlayer
## Crowd noise of the current stage, played under the music during a match
var _crowd: AudioStreamPlayer
var ambience: Ambience
## Title screen: one action shot per fighter (assets/title/<id>.jpg) and the logo
var _slides: Array[String] = []
var _slide_ids: Array[String] = []
## Big pictures (title shots, close-ups) are loaded when first drawn and only the
## few most recently used stay in memory: path -> texture, path -> last frame used.
var _art := {}
var _art_used := {}
const ART_KEEP := 6
## Country flag per fighter (assets/flags/<code>.png)
var _flags := {}
var _logo_tex: Texture2D
var _match_time := 0.0
## Small square face per fighter for the select grid (tools/make_faces.py)
var _faces := {}
var _ultra_user: Fighter
var _ultra_t := -1.0
var _ultra_text_t := -1.0     # the ultra's name slams onto the screen over the fight
var _ultra_text := ""
var _ultra_col := Color(1.0, 0.8, 0.3)
var _champ: Fighter
var _help_open := false
var _shot_n := 0
var _help_page := 0
var p2_cpu := true
var cpu_level := 1
var stage_idx := 0
var paused := false
var _menu_idx := 0
## Options sub-menu on the title screen
var _options_open := false
var _opt_idx := 0
## Menu font (Rajdhani, SIL OFL); falls back to the engine font
var _ui_font: Font
var _ui_bold: Font
## Display face for menus and name plates (Barlow Condensed Bold Italic, SIL OFL)
var _disp_font: Font
## The bold UI face with wider letter spacing, for small capital labels
var _caps_font: FontVariation
## Soft shading for the title screen: dark at the left / right / bottom, and the menu highlight bar
var _shade_left: GradientTexture2D
var _shade_down: GradientTexture2D
var _bar_tex: GradientTexture2D
var _cap_box: StyleBoxFlat
var _bubble_box: StyleBoxFlat
var fullscreen := false
var vol_music := 10      # 0..10
var vol_sound := 10      # 0..10
var _pause_idx := 0
var _cues := {}
var _round_winner: Fighter
## Full sprite sets, only for the fighters in (or about to be in) a match.
var _sprite_cache := {}
## Light per-fighter data for menus: first idle frame, feet anchor, body height.
var _cards := {}
var _combo := {1: [0, 0.0], 2: [0, 0.0]}   # player -> [hits, time left on screen]
var _trail := [0.0, 1.0, 1.0]
var _trail_delay := [0.0, 0.0, 0.0]
var _hitstop_token := 0

# character select state
var _cursor := {1: 0, 2: 1}
## Arcade: player 1 travels the world and fights every other fighter in turn
var _arcade := false
var _ladder: Array[String] = []
var _ladder_i := 0
## Arcade story: each fighter's comic. assets/story/story.json holds the words (opening, the reason
## for each fight in the order they come, ending); the pictures sit beside it in assets/story/<id>/.
var _story_all := {}
var _panels: Array = []          # the pictures being shown now: [{"img", "tag", "text"}]
var _panel_i := 0
var _panel_at := 0.0             # phase_time when the current picture came up
var _story_done := Callable()    # what happens after the last picture
var _story_seen := {}            # opponents whose fight picture has been shown this run
var _boss_on := false            # the arcade's last fight, against the White Demon, is under way
## Arcade continues: three diamonds a run. Losing a match offers one with a ten-second countdown.
const CONTINUES := 3
const CONTINUE_COUNT := 10
var _continues := CONTINUES
var _continue_state := ""      # "count" (deciding), "yes" (taken), "over" (out of time or diamonds)
var _continue_shown := -1      # the countdown digit last announced
var _grey_mat: ShaderMaterial
var _continue_fade: GradientTexture2D
var _beaten: Array[String] = []
var _map_from := ""
var _map_to := ""
var _map_tex: Texture2D
var _locked_in := {1: false, 2: false}
var _cpu_pick_at := -1.0


func _ready() -> void:
	randomize()
	Engine.time_scale = GAME_SPEED
	process_mode = Node.PROCESS_MODE_ALWAYS     # menus keep working while paused
	world = Node2D.new()
	# the screen shake moves this node every frame, so it must not be smoothed itself
	world.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)

	bg = Sprite2D.new()
	bg.centered = false
	bg.z_index = -11          # behind the video, props (-1) and fighters (0)
	world.add_child(bg)
	# looping animated background on top of the still image (falls back to the image)
	_crowd = AudioStreamPlayer.new()
	_crowd.volume_db = -10.0
	add_child(_crowd)
	bg_video = VideoStreamPlayer.new()
	bg_video.z_index = -10
	bg_video.size = Vector2(1280, 720)
	bg_video.expand = true
	bg_video.loop = true
	bg_video.volume_db = -80.0
	bg_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(bg_video)
	# code-drawn life on top of the background: kites, birds, petals, lights
	ambience = Ambience.new()
	world.add_child(ambience)
	# A translucent wash behind the play area keeps costumes untouched.
	var wash := TextureRect.new()
	wash.z_index = -8
	wash.position = Vector2(-48, 0)
	wash.size = Vector2(1376, 720)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wash.texture = _gradient([0.0, 0.41, 0.72, 0.9, 1.0], [
			Color(INK, 0.20), Color(INK, 0.09), Color(INK, 0.19),
			Color(INK, 0.025), Color(INK, 0.29)], Vector2.DOWN)
	world.add_child(wash)
	_crowd.bus = "SFX"
	bg_video.bus = "SFX"
	_set_stage(0)

	_ui_font = load("res://assets/fonts/rajdhani-latin-600-normal.woff2") if ResourceLoader.exists("res://assets/fonts/rajdhani-latin-600-normal.woff2") else ThemeDB.fallback_font
	_ui_bold = load("res://assets/fonts/rajdhani-latin-700-normal.woff2") if ResourceLoader.exists("res://assets/fonts/rajdhani-latin-700-normal.woff2") else _ui_font
	_disp_font = load("res://assets/fonts/barlow-condensed-latin-700-italic.woff2") if ResourceLoader.exists("res://assets/fonts/barlow-condensed-latin-700-italic.woff2") else _ui_bold
	# the menu fonts only hold Latin letters: anything else falls back to the engine font
	for f in [_ui_font, _ui_bold, _disp_font]:
		if f is FontFile and f != ThemeDB.fallback_font:
			(f as FontFile).fallbacks = [ThemeDB.fallback_font]
	_caps_font = FontVariation.new()
	_caps_font.base_font = _ui_bold
	_caps_font.spacing_glyph = 3
	_shade_left = _gradient([0.0, 0.42, 1.0], [Color(INK, 0.96), Color(INK, 0.82), Color(INK, 0.0)], Vector2(1, 0))
	_shade_down = _gradient([0.0, 1.0], [Color(INK, 0.0), Color(INK, 0.95)], Vector2(0, 1))
	_bar_tex = _gradient([0.0, 0.45, 1.0], [Color(0.86, 0.14, 0.05, 0.92), Color(1.0, 0.42, 0.1, 0.5),
			Color(1.0, 0.5, 0.1, 0.0)], Vector2(1, 0))
	_cap_box = StyleBoxFlat.new()
	_cap_box.bg_color = Color(1, 1, 1, 0.10)
	_cap_box.border_color = Color(1, 1, 1, 0.5)
	_cap_box.set_border_width_all(1)
	_cap_box.set_corner_radius_all(4)
	_bubble_box = StyleBoxFlat.new()
	_map_tex = load("res://assets/map/world.png") if ResourceLoader.exists("res://assets/map/world.png") else null
	_logo_tex = load("res://assets/title/logo.png") if ResourceLoader.exists("res://assets/title/logo.png") else null
	# newest fighter first, so a new character greets the player
	var ids: Array = Characters.ROSTER.duplicate()
	ids.reverse()
	for id in ids:
		var sp := "res://assets/title/%s.jpg" % id
		if ResourceLoader.exists(sp):
			_slides.append(sp)
			_slide_ids.append(id)
	for id in Characters.ROSTER:
		var fp := "res://assets/flags/%s.png" % Characters.get_def(id).get("flag", "")
		_flags[id] = load(fp) if ResourceLoader.exists(fp) else null
	for id in Characters.ROSTER:
		var def := Characters.get_def(id)
		_cards[id] = SpriteLibrary.load_card(def["sprites"], def["json"])
		var face := "res://assets/portraits/%s_face.jpg" % id
		_faces[id] = load(face) if ResourceLoader.exists(face) else null

	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	layer.add_child(hud)
	# F3 shows the frame rate, top right
	_fps_label = Label.new()
	_fps_label.position = Vector2(1180, 4)
	_fps_label.add_theme_font_size_override("font_size", 16)
	_fps_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_fps_label.add_theme_constant_override("outline_size", 4)
	_fps_label.visible = false
	layer.add_child(_fps_label)

	_load_settings()
	if "--smoke" in OS.get_cmdline_user_args():
		_smoke_test()
	elif "--shots" in OS.get_cmdline_user_args():
		_shots()
	elif "--continue-shots" in OS.get_cmdline_user_args():
		_continue_shots()
	elif "--story-shots" in OS.get_cmdline_user_args():
		_story_shots()
	elif "--boss-shots" in OS.get_cmdline_user_args():
		_boss_shots()
	elif "--boss-sim" in OS.get_cmdline_user_args():
		_boss_sim()
	elif "--fx-shots" in OS.get_cmdline_user_args() or "--move-shots" in OS.get_cmdline_user_args():
		_fx_shots()
	else:
		_enter_title()


## A two- or three-stop gradient as a texture, running along `dir` ((1,0) across, (0,1) down).
func _gradient(offsets: Array, colors: Array, dir: Vector2) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offsets)
	g.colors = PackedColorArray(colors)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256 if dir.x > 0 else 4
	tex.height = 256 if dir.y > 0 else 4
	tex.fill_from = Vector2.ZERO
	tex.fill_to = dir
	return tex


## A big picture by path, loaded on first use. Only the ART_KEEP most recently drawn stay loaded.
func _art_tex(path: String) -> Texture2D:
	_art_used[path] = Engine.get_frames_drawn()
	if _art.has(path):
		return _art[path]
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_art[path] = tex
	while _art.size() > ART_KEEP:
		var oldest := ""
		for k in _art:
			if oldest == "" or int(_art_used[k]) < int(_art_used[oldest]):
				oldest = k
		_art.erase(oldest)
		_art_used.erase(oldest)
	return tex


## A fighter's close-up: kind is "callout", "win" or "beaten".
func _portrait_tex(id: String, kind: String) -> Texture2D:
	return _art_tex("res://assets/portraits/%s_%s.jpg" % [id, kind])


# ---------------------------------------------------------------- settings

## Options are kept between runs in a small text file in the game's own user folder.
func _load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load(SETTINGS_PATH) == OK:
		cpu_level = _cfg_int(cf, "cpu_level", cpu_level, 0, LEVELS.size() - 1)
		vol_music = _cfg_int(cf, "music", vol_music, 0, 10)
		vol_sound = _cfg_int(cf, "sound", vol_sound, 0, 10)
		fullscreen = _cfg_int(cf, "fullscreen", 0, 0, 1) == 1
	_apply_settings()


## One whole number from the settings file, ignored unless it really is a number in range.
func _cfg_int(cf: ConfigFile, key: String, fallback: int, lo: int, hi: int) -> int:
	var v: Variant = cf.get_value("options", key, fallback)
	if typeof(v) != TYPE_INT and typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_BOOL:
		return fallback
	return clampi(int(v), lo, hi)


func _save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("options", "cpu_level", cpu_level)
	cf.set_value("options", "music", vol_music)
	cf.set_value("options", "sound", vol_sound)
	cf.set_value("options", "fullscreen", 1 if fullscreen else 0)
	cf.save(SETTINGS_PATH)


func _apply_settings() -> void:
	Sound.set_levels(vol_music, vol_sound)
	if DisplayServer.get_name() == "headless" or "--shots" in OS.get_cmdline_user_args():
		return
	var want := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != want and \
			not (not fullscreen and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED):
		DisplayServer.window_set_mode(want)


func _toggle_fullscreen() -> void:
	fullscreen = not fullscreen
	_apply_settings()
	_save_settings()


## CI self-test: CPU vs CPU on every stage for a few seconds each, then quit.
## Any script/runtime error shows up in the log and fails the build.
func _smoke_test() -> void:
	var t := 0.0
	for st in STAGES.size():
		_clear_match()
		_set_stage(st)
		# newest fighter first: stage 0 is Jameel vs Rustam, then the others take turns
		var n := Characters.ROSTER.size()
		_cursor = {1: (st + n - 1) % n, 2: st % n}
		p2_cpu = true
		cpu_level = 2
		_start_match()
		p1.cpu = true
		p1.cpu_level = 2
		p1.meter = 100.0    # exercise the ultra path too
		p2.meter = 100.0
		phase = "fight"
		p1.locked = false
		p2.locked = false
		# every fighter throws once, right at the start
		p1.position.x = p2.position.x - p1.facing * p1.H * 0.45
		p1._start_throw()
		# throw some props around so their physics run too
		for prop in get_tree().get_nodes_in_group("props"):
			prop.hit(Vector2(randf_range(-600, 600), -500), 200)
		await get_tree().create_timer(8.0, true, false, true).timeout
		print("SMOKE stage %d ok: p1 %d hp, p2 %d hp, memory %d MB, textures %d MB" % [st, p1.health, p2.health,
				Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576,
				Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576])
	# and the arcade's last fight: the first fighter against the White Demon, on his mountain
	_clear_match()
	_cursor = {1: 0, 2: 1}
	_boss_on = true
	for st in STAGES.size():
		if STAGES[st].get("home", "") == Characters.BOSS:
			_set_stage(st)
	_start_match()
	p1.cpu = true
	p1.cpu_level = 2
	p1.meter = 100.0
	p2.meter = 100.0
	phase = "fight"
	p1.locked = false
	p2.locked = false
	p2.position.x = p1.position.x + p2.H * 0.4
	p2._start_throw()
	await get_tree().create_timer(10.0, true, false, true).timeout
	print("SMOKE boss ok: p1 %d hp, boss %d hp" % [p1.health, p2.health])
	_boss_on = false
	print("SMOKE PASSED")
	get_tree().quit()


## Memory in use right now, for the build log.
func _mem_report(label: String) -> void:
	print("MEM %s: %d MB static, %d MB textures" % [label,
			Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576,
			Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576])


## CI screenshot tour (needs a real renderer, e.g. under xvfb): plays the real flow
## CPU vs CPU and saves PNGs to the folder given after --shots.
## Developer check: every fighter's special, kick special and ultra, a few frames each.
##   -- --fx-shots <dir> [fighter ids...]
##   -- --move-shots <dir> [fighter ids...]   throw, leaping move and special instead
func _fx_shots() -> void:
	var args := OS.get_cmdline_user_args()
	var moves_only := args.has("--move-shots")   # throws, leaping moves and specials only
	var at := args.find("--move-shots") if moves_only else args.find("--fx-shots")
	var dir: String = args[at + 1] if args.size() > at + 1 else "/tmp/fxshots"
	var only: Array = Array(args.slice(at + 2))
	DirAccess.make_dir_recursive_absolute(dir)
	FileAccess.open(dir + "/.gdignore", FileAccess.WRITE)
	var snap := func(shot_name: String) -> void:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, shot_name])
	var wait := func(sec: float) -> void:
		# game time, so the frames land on the same moments however slowly this machine draws
		await get_tree().create_timer(sec * Engine.time_scale, true, false, false).timeout
	for i in Characters.ROSTER.size():
		var id: String = Characters.ROSTER[i]
		if not only.is_empty() and not id in only:
			continue
		_clear_match()
		_set_stage(i % STAGES.size())
		_cursor = {1: i, 2: (i + 1) % Characters.ROSTER.size()}
		p2_cpu = true
		_arcade = false
		_start_match()
		await wait.call(4.2)
		p2.cpu = false
		p2.locked = true
		p1.position.x = 420.0
		p2.position.x = 820.0
		p1.reset_physics_interpolation()
		p2.reset_physics_interpolation()
		await snap.call("%s_idle" % id)
		if moves_only:
			# the throw, start to finish, then the leaping move
			p2.position.x = p1.position.x + p1.H * 0.5
			p2.reset_physics_interpolation()
			await wait.call(0.1)
			if p1._can_throw():
				p1._start_throw()
				for k in 12:
					await wait.call(Fighter.THROW_CLIP_TIME / 11.0)
					await snap.call("%s_throw_%d" % [id, k])
				await wait.call(1.6)
			p1._set_idle()
			p1.position.x = 420.0
			p2.position.x = 620.0
			p2.health = p2.max_health
			if p1.has_leap_special():
				p1._start_leap_special()
				for k in 6:
					await wait.call(float(p1.attacks["leap_special"]["time"]) / 6.5)
					await snap.call("%s_leap_%d" % [id, k])
				await wait.call(1.2)
			p1._set_idle()
			p1.position.x = 420.0
			p2.position.x = 980.0
			p2.health = p2.max_health
			p1.special_cd = 0.0
			p1._start_special()
			for k in 4:
				await wait.call(p1.special_time * 0.3)
				await snap.call("%s_special_%d" % [id, k])
			await wait.call(0.8)
			continue
		p1._start_special()
		for k in 4:
			await wait.call(p1.special_time * 0.28)
			await snap.call("%s_special_%d" % [id, k])
		await wait.call(1.0)
		p1._set_idle()
		p1._start_kick_special()
		for k in 3:
			await wait.call(0.22)
			await snap.call("%s_kickspecial_%d" % [id, k])
		await wait.call(1.2)
		p1._set_idle()
		p1.position.x = 420.0
		p2.health = p2.max_health
		p1.meter = Fighter.METER_MAX
		p1._request_ultra()
		for k in 12:
			await wait.call(0.12 if k < 3 else p1.ultra_time / 9.0)
			await snap.call("%s_ultra_%02d" % [id, k])
		await wait.call(1.0)
		# and the other fighter's knockdown
		p2.take_hit(5000, 300.0, 0.5, p1.facing)
		for k in 6:
			await wait.call(0.22)
			await snap.call("%s_ko_%d" % [p2.char_id, k])
	print("FX SHOTS DONE")
	get_tree().quit()


## Developer check: every picture of one or more fighters' stories.   -- --story-shots <dir> [ids...]
func _story_shots() -> void:
	var args := OS.get_cmdline_user_args()
	var at := args.find("--story-shots")
	var dir: String = args[at + 1] if args.size() > at + 1 else "/tmp/storyshots"
	var only: Array = Array(args.slice(at + 2))
	DirAccess.make_dir_recursive_absolute(dir)
	FileAccess.open(dir + "/.gdignore", FileAccess.WRITE)
	_arcade = true
	for id in Characters.ROSTER:
		if not only.is_empty() and not id in only:
			continue
		_cursor = {1: Characters.ROSTER.find(id), 2: 0}
		var all: Array = _story_panels(id, "opening")
		for other in _story_for(id).get("order", []):
			all.append_array(_story_panels(id, "fight", other))
		all.append_array(_story_panels(id, "ending"))
		_enter_story(all, func(): pass)
		for k in all.size():
			_panel_i = k
			_panel_at = phase_time - 6.0
			await RenderingServer.frame_post_draw
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [dir, id, k])
	print("STORY SHOTS DONE")
	get_tree().quit()


## Developer check: how hard is the demon? Rounds of CPU fighters against him, results printed.
##   -- --boss-sim [rounds per fighter] [cpu level of the challenger 0-2] [fighter ids...]
func _boss_sim() -> void:
	var args := OS.get_cmdline_user_args()
	var at := args.find("--boss-sim")
	var rounds: int = int(args[at + 1]) if args.size() > at + 1 else 3
	var level: int = int(args[at + 2]) if args.size() > at + 2 else 2
	var only: Array = Array(args.slice(at + 3))
	Engine.time_scale = 8.0
	var wins := 0
	var total := 0
	for i in Characters.ROSTER.size():
		if not only.is_empty() and not Characters.ROSTER[i] in only:
			continue
		var line := ""
		for r in rounds:
			_clear_match()
			_cursor = {1: i, 2: 0}
			_boss_on = true
			p2_cpu = true
			_start_match()
			p1.cpu = true
			p1.cpu_level = level
			phase = "fight"
			p1.locked = false
			p2.locked = false
			var t := 0.0
			while p1.health > 0 and p2.health > 0 and t < 99.0:
				await get_tree().create_timer(1.0, true, false, false).timeout
				t += 1.0
			total += 1
			if p2.health <= 0:
				wins += 1
			line += "  %s %4d:%4d %2ds" % ["WIN " if p2.health <= 0 else ("lose" if p1.health <= 0 else "time"),
					p1.health, p2.health, int(t)]
		print("SIM %-9s%s" % [Characters.ROSTER[i], line])
	print("SIM challengers won %d of %d rounds" % [wins, total])
	get_tree().quit()


## Developer check: the arcade's last fight, from its story pictures to every move of the demon.
##   -- --boss-shots <dir> [player fighter id]
func _boss_shots() -> void:
	var args := OS.get_cmdline_user_args()
	var at := args.find("--boss-shots")
	var dir: String = args[at + 1] if args.size() > at + 1 else "/tmp/bossshots"
	var me: String = args[at + 2] if args.size() > at + 2 else "rustam"
	DirAccess.make_dir_recursive_absolute(dir)
	FileAccess.open(dir + "/.gdignore", FileAccess.WRITE)
	var snap := func(shot_name: String) -> void:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, shot_name])
	var wait := func(sec: float) -> void:
		await get_tree().create_timer(sec * Engine.time_scale, true, false, false).timeout
	_arcade = true
	p2_cpu = true
	_cursor = {1: Characters.ROSTER.find(me), 2: 0}
	_ladder.assign(Characters.ROSTER.filter(func(x): return x != me))
	_ladder_i = _ladder.size()
	_continues = CONTINUES
	_enter_boss()
	for k in _panels.size():
		_panel_i = k
		_panel_at = phase_time - 6.0
		await RenderingServer.frame_post_draw
		await snap.call("story_%d" % k)
	_go_versus()
	await wait.call(5.2)
	await snap.call("versus")
	_start_match()
	await wait.call(4.4)
	p1.cpu = false
	p2.cpu = false
	p1.locked = true
	p1.position.x = 760.0
	p2.position.x = 420.0
	p1.reset_physics_interpolation()
	p2.reset_physics_interpolation()
	await wait.call(0.2)
	await snap.call("idle")
	for move in ["jab", "roundhouse", "crouch_punch"]:
		p1.position.x = p2.position.x + p2.H * 0.55
		p1.health = p1.max_health
		p2._set_idle()
		p2._start_attack(move)
		for k in 5:
			await wait.call(float(p2.attacks[move]["time"]) / 5.5)
			await snap.call("%s_%d" % [move, k])
		await wait.call(1.0)
	p1.position.x = p2.position.x + p2.H * 0.45
	p1.health = p1.max_health
	p1._set_idle()
	p2._set_idle()
	await wait.call(0.1)
	if p2._can_throw():
		p2._start_throw()
		for k in 8:
			await wait.call(Fighter.THROW_CLIP_TIME / 7.0)
			await snap.call("throw_%d" % k)
		await wait.call(1.8)
	p1.health = p1.max_health
	p1._set_idle()
	p2._set_idle()
	p1.position.x = 1000.0
	p2.special_cd = 0.0
	p2._start_special()
	for k in 5:
		await wait.call(p2.special_time * 0.3)
		await snap.call("special_%d" % k)
	await wait.call(1.0)
	p1.health = p1.max_health
	p1._set_idle()
	p2._set_idle()
	p1.position.x = p2.position.x + p2.H * 0.6
	p2._start_kick_special()
	for k in 5:
		await wait.call(float(p2.attacks["kick_special"]["time"]) / 5.5)
		await snap.call("kickspecial_%d" % k)
	await wait.call(1.2)
	p1.health = p1.max_health
	p1._set_idle()
	p2._set_idle()
	p1.position.x = 900.0
	p2.meter = Fighter.METER_MAX
	p2._request_ultra()
	for k in 10:
		await wait.call(0.12 if k < 3 else p2.ultra_time / 7.0)
		await snap.call("ultra_%02d" % k)
	await wait.call(1.5)
	# how he takes a hit, blocks, and goes down
	p2._set_idle()
	p2.take_hit(120, 200.0, 0.5, -1)
	await wait.call(0.2)
	await snap.call("hit")
	await wait.call(0.8)
	p2._guard(false)
	await wait.call(0.1)
	await snap.call("block")
	p2._set_idle()
	p2.take_hit(9000, 300.0, 0.5, -1)
	for k in 6:
		await wait.call(0.25)
		await snap.call("ko_%d" % k)
	await wait.call(4.0)
	await snap.call("after_ko")
	print("BOSS SHOTS DONE")
	get_tree().quit()


## Developer check: the arcade continue screen.   -- --continue-shots <dir>
func _continue_shots() -> void:
	var args := OS.get_cmdline_user_args()
	var at := args.find("--continue-shots")
	var dir: String = args[at + 1] if args.size() > at + 1 else "/tmp/contshots"
	DirAccess.make_dir_recursive_absolute(dir)
	FileAccess.open(dir + "/.gdignore", FileAccess.WRITE)
	var snap := func(shot_name: String) -> void:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, shot_name])
	_arcade = true
	_cursor = {1: 4, 2: 0}
	_ladder.assign(Characters.ROSTER.filter(func(x): return x != _id(1)))
	_ladder_i = 0
	_map_from = _id(1)
	_continues = 2
	_enter_continue()
	await get_tree().create_timer(1.75 * Engine.time_scale, true, false, false).timeout
	await snap.call("continue_count_9")
	phase_time = 8.75
	await snap.call("continue_count_2")
	_continues -= 1
	_continue_state = "yes"
	phase_time = 0.0
	await get_tree().create_timer(0.8 * Engine.time_scale, true, false, false).timeout
	await snap.call("continue_yes")
	_continues = 0
	_enter_continue()
	await get_tree().create_timer(2.5 * Engine.time_scale, true, false, false).timeout
	await snap.call("continue_over")
	print("CONTINUE SHOTS DONE")
	get_tree().quit()


func _shots() -> void:
	var args := OS.get_cmdline_user_args()
	var dir: String = args[args.find("--shots") + 1] if args.size() > args.find("--shots") + 1 else "/tmp/shots"
	DirAccess.make_dir_recursive_absolute(dir)
	# keep the screenshots out of the game itself: without this marker the export that
	# follows a test run imports them and packs them into the build
	var marker := FileAccess.open(dir.path_join(".gdignore"), FileAccess.WRITE)
	if marker:
		marker.close()
	_enter_title()
	_shot_n = 0
	var snap := func(label: String) -> void:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/%02d_%s.png" % [dir, _shot_n, label])
		_shot_n += 1
	var wait := func(sec: float) -> void:
		await get_tree().create_timer(sec, true, false, true).timeout
	await wait.call(1.0)
	await snap.call("title")
	_mem_report("title")
	await wait.call(1.6)
	await snap.call("title_b")
	await wait.call(1.3)
	await snap.call("title_c")
	_menu_idx = TITLE_ITEMS.find("OPTIONS")
	_options_open = true
	await wait.call(0.3)
	await snap.call("title_options")
	_options_open = false
	_open_help()
	await wait.call(0.2)
	await snap.call("help_controls")
	_help_page = 1
	await wait.call(0.2)
	await snap.call("help_moves")
	_help_page = 2
	await wait.call(0.2)
	await snap.call("help_fighters")
	_help_open = false
	_enter_select()
	_cursor = {1: 4, 2: 3}
	p2_cpu = true
	await wait.call(0.5)
	await snap.call("select")
	_set_stage(5)
	phase = "stage"
	await wait.call(0.4)
	await snap.call("stage_select")
	# arcade world map, mid-flight, with one fighter already beaten
	_arcade = true
	_ladder.assign(Characters.ROSTER.filter(func(x): return x != _id(1)))
	_ladder_i = 2
	_beaten.assign([_ladder[0], _ladder[1]])
	_enter_map(_ladder[1])
	await wait.call(1.3)
	await snap.call("arcade_map")
	phase = "champion"
	phase_time = 2.5
	await wait.call(0.3)
	await snap.call("arcade_champion")
	_arcade = false
	for st in STAGES.size():
		_clear_match()
		_set_stage(st)
		# newest fighter first: stage 0 is Jameel vs Rustam, then the others take turns
		var n := Characters.ROSTER.size()
		_cursor = {1: (st + n - 1) % n, 2: st % n}
		p2_cpu = true
		cpu_level = 2
		phase = "versus"
		phase_time = 0.0
		_cues.clear()
		await wait.call(0.8)
		await snap.call("s%d_versus" % st)
		if st == 0:
			_mem_report("before match")
		_start_match()
		if st == 0:
			await wait.call(0.3)
			_mem_report("match loaded")
		p1.cpu = true
		p1.cpu_level = 2
		await wait.call(2.0)
		await snap.call("s%d_intro_b" % st)
		if st == 0:
			_mem_report("fight")
		await wait.call(1.2)
		# scripted throw: player 1 grabs player 2 and slams him his own way
		p1.locked = true
		p2.locked = true
		p1.position.x = p2.position.x - p1.facing * p1.H * 0.45
		p1.reset_physics_interpolation()
		p1._set_idle()
		p2._set_idle()
		p1._start_throw()
		await wait.call(Fighter.THROW_GRAB + float(Fighter.THROWS[p1.char_id]["fly"]) * 0.5)
		await snap.call("s%d_throw_mid" % st)
		await wait.call(float(Fighter.THROWS[p1.char_id]["fly"]) * 0.5 + 0.15)
		await snap.call("s%d_throw_land" % st)
		print("SHOTS throw %s: p2 state=%s hp=%d" % [p1.char_id, p2.state, p2.health])
		await wait.call(1.6)
		p1.locked = false
		p2.locked = false
		print("SHOTS stage %d video playing=%s pos=%.2f" % [st, bg_video.is_playing(), bg_video.stream_position])
		if st == 0:
			# scripted cross-up: player 1 jumps over a standing player 2
			p2.locked = true
			p1.locked = true
			p1.position.x = p2.position.x - 260.0
			p1.reset_physics_interpolation()
			var before := "p1 x=%d facing=%d | p2 x=%d" % [p1.position.x, p1.facing, p2.position.x]
			p1.state = "jump"
			p1.vel = Vector2(p1.facing * p1.walk_speed * Fighter.JUMP_DRIFT, 0.0)
			p1._play("jump", p1._length("jump") / Fighter.JUMP_TIME)
			await wait.call(0.35)
			await snap.call("s0_jump_over_mid")
			await wait.call(0.9)
			p1.locked = false
			p2.locked = false
			await wait.call(0.2)
			await snap.call("s0_jump_over_landed")
			print("SHOTS cross-up before: %s  after: p1 x=%d facing=%d | p2 x=%d facing=%d" % [
					before, p1.position.x, p1.facing, p2.position.x, p2.facing])
		for k in 2:
			if k == 1:
				p1.meter = 100.0
			await snap.call("s%d_fight_%d" % [st, k])
			if st == 0 and k == 0:
				_mem_report("mid-fight")
				_set_paused(true)
				await wait.call(0.2)
				await snap.call("pause")
				_set_paused(false)
			await wait.call(1.0)
		# finish the match: player 1 already has a round, knock player 2 out
		wins[1] = WINS_NEEDED - 1
		p2.locked = true      # can't block this one
		p2.take_hit(5000, 300.0, 0.5, p1.facing)
		await wait.call(0.6)
		await snap.call("s%d_ko" % st)
		await wait.call(3.4)
		await snap.call("s%d_after_ko" % st)
		await wait.call(2.6)
		await snap.call("s%d_victory_a" % st)
		await wait.call(3.5)
		await snap.call("s%d_victory_b" % st)
	print("SHOTS DONE %d" % _shot_n)
	get_tree().quit()


func _set_stage(i: int) -> void:
	stage_idx = i
	var path: String = STAGES[i]["image"]
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	bg.texture = tex
	if tex:
		bg.scale = Vector2(1280.0, 720.0) / tex.get_size()
	ambience.snow = STAGES[i].get("snow", false)
	ambience.setup(i)
	var vpath: String = STAGES[i].get("video", "")
	if vpath != "" and ResourceLoader.exists(vpath):
		bg_video.stream = load(vpath)
		bg_video.visible = true
		bg_video.play()
	else:
		bg_video.stop()
		bg_video.visible = false


func _crowd_start() -> void:
	var path: String = STAGES[stage_idx].get("crowd", "")
	if path == "" or not ResourceLoader.exists(path):
		_crowd.stop()
		return
	var st: AudioStream = load(path)
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	_crowd.stream = st
	_crowd.play()


func _pressed(action: String) -> bool:
	if action == "start" and Input.is_key_pressed(KEY_ALT):
		return false      # Alt+Enter is the full-screen switch
	return Input.is_action_just_pressed(action)


# ---------------------------------------------------------------- title

func _enter_title() -> void:
	_clear_match()
	_boss_on = false
	phase = "title"
	phase_time = 0.0
	_menu_idx = 0
	_options_open = false
	_keep_fighters([])
	# attract mode: a slideshow of the fighters' action shots (drawn in _draw_title)
	Sound.play_music("title")
	Sound.music_volume(-12.0)


func _process_title() -> void:
	if _help_open:
		_process_help()
		return
	if _options_open:
		_process_options()
		return
	if _pressed("p1_up") or _pressed("p2_up"):
		_menu_idx = (_menu_idx - 1 + TITLE_ITEMS.size()) % TITLE_ITEMS.size()
		Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p1_down") or _pressed("p2_down"):
		_menu_idx = (_menu_idx + 1) % TITLE_ITEMS.size()
		Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p1_punch") or _pressed("start"):
		match TITLE_ITEMS[_menu_idx]:
			"ARCADE":
				p2_cpu = true
				_arcade = true
				Sound.sfx("menu_select", -5.0, 0.0)
				_enter_select()
			"VERSUS":
				p2_cpu = false
				_arcade = false
				Sound.sfx("menu_select", -5.0, 0.0)
				_enter_select()
			"OPTIONS":
				_options_open = true
				_opt_idx = 0
				Sound.sfx("menu_select", -5.0, 0.0)
			"HOW TO PLAY":
				_open_help()
			"QUIT":
				get_tree().quit()


func _process_options() -> void:
	if _pressed("p1_kick") or _pressed("back"):
		_close_options()
		return
	var item: String = OPTION_ITEMS[_opt_idx]
	var step := int(_pressed("p1_right") or _pressed("p2_right")) - int(_pressed("p1_left") or _pressed("p2_left"))
	if _pressed("p1_up") or _pressed("p2_up"):
		_opt_idx = (_opt_idx - 1 + OPTION_ITEMS.size()) % OPTION_ITEMS.size()
		Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p1_down") or _pressed("p2_down"):
		_opt_idx = (_opt_idx + 1) % OPTION_ITEMS.size()
		Sound.sfx("menu_move", -4.0, 0.0)
	elif item == "BACK" and (_pressed("p1_punch") or _pressed("start")):
		_close_options()
	elif step != 0 or _pressed("p1_punch") or _pressed("start"):
		# Punch / Enter steps forward and wraps round, Left / Right step either way
		var wrap := step == 0
		if wrap:
			step = 1
		match item:
			"CPU LEVEL":
				cpu_level = (cpu_level + step + LEVELS.size()) % LEVELS.size()
			"DISPLAY":
				fullscreen = not fullscreen
			"MUSIC":
				vol_music = (vol_music + 1) % 11 if wrap else clampi(vol_music + step, 0, 10)
			"SOUND":
				vol_sound = (vol_sound + 1) % 11 if wrap else clampi(vol_sound + step, 0, 10)
		_apply_settings()
		Sound.sfx("menu_move", -4.0, 0.0)


func _close_options() -> void:
	_options_open = false
	_save_settings()
	Sound.sfx("menu_move", -4.0, 0.0)


# ---------------------------------------------------------------- character select

func _clear_match() -> void:
	_set_paused(false)
	_crowd.stop()
	_ultra_t = -1.0
	_ultra_text_t = -1.0
	_ultra_user = null
	_champ = null
	for f in [p1, p2]:
		if f:
			f.queue_free()
	p1 = null
	p2 = null
	for n in world.get_children():
		if n is Vfx.Dust or n is Vfx.Contact or n is Fireball or n is UltraFx or n is Vfx or n is Prop or n is PropPiece:
			n.queue_free()
	banner = ""
	winner_text = ""
	_cues.clear()


func _enter_select() -> void:
	_clear_match()
	_boss_on = false
	phase = "select"
	phase_time = 0.0
	_locked_in = {1: false, 2: false}
	_cpu_pick_at = -1.0
	Sound.music_volume(-14.0)


func _select_input(p: int) -> void:
	if _locked_in[p]:
		if _pressed("p%d_kick" % p):
			_locked_in[p] = false     # kick = back out
		return
	if p == 1 and not _locked_in[2] and (_pressed("p1_kick") or _pressed("back")):
		_enter_title()
		return
	var n := Characters.ROSTER.size()
	if _pressed("p%d_left" % p):
		_cursor[p] = (_cursor[p] - 1 + n) % n
		Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p%d_right" % p):
		_cursor[p] = (_cursor[p] + 1) % n
		Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p%d_up" % p) or _pressed("p%d_down" % p):
		var step := -SELECT_COLS if _pressed("p%d_up" % p) else SELECT_COLS
		var nxt: int = _cursor[p] + step
		if nxt >= 0 and nxt < n:
			_cursor[p] = nxt
			Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p%d_punch" % p) or (p == 1 and _pressed("start")):
		_locked_in[p] = true
		Sound.announce("name_%s" % _id(p))       # the announcer calls the chosen fighter's name,
		var id: String = Characters.ROSTER[_cursor[p]]
		var who: String = Characters.get_def(id)["voice"]
		get_tree().create_timer(1.05).timeout.connect(func():     # then he says his own line
			if phase == "select" and _locked_in[p]:
				Sound.voice(who, p, "intro"))


func _process_select() -> void:
	_select_input(1)
	if phase != "select":
		return
	if _arcade:
		if _locked_in[1]:
			if not _cues.has("go"):
				_cues["go"] = phase_time
			elif phase_time - float(_cues["go"]) > 1.5:      # long enough for his name to be called
				_cues.clear()
				_start_arcade()
		return
	if p2_cpu:
		if _locked_in[1] and _cpu_pick_at < 0.0:
			_cpu_pick_at = phase_time + 0.8
			# the CPU picks the other fighter most of the time
			_cursor[2] = (_cursor[1] + 1) % Characters.ROSTER.size() if randf() < 0.75 \
					else randi() % Characters.ROSTER.size()
		if _cpu_pick_at > 0.0 and phase_time >= _cpu_pick_at and not _locked_in[2]:
			_locked_in[2] = true
		if not _locked_in[1]:
			_locked_in[2] = false
			_cpu_pick_at = -1.0
	else:
		_select_input(2)

	if _locked_in[1] and _locked_in[2]:
		if not _cues.has("go"):
			_cues["go"] = phase_time
		elif phase_time - float(_cues["go"]) > 1.2:
			_cues.clear()
			phase = "stage"
			phase_time = 0.0
			# load both fighters in the background while the stage is picked
			_prefetch_fighters([_id(1), _id(2)])
			# the stage screen opens on player 1's home stage
			for i in STAGES.size():
				if STAGES[i].get("home", "") == _id(1):
					_set_stage(i)


# ---------------------------------------------------------------- stage select

func _process_stage() -> void:
	if _pressed("p1_left") or _pressed("p1_right"):
		var dir := 1 if _pressed("p1_right") else -1
		var pick := (stage_idx + dir + STAGES.size()) % STAGES.size()
		while STAGES[pick].get("hidden", false):
			pick = (pick + dir + STAGES.size()) % STAGES.size()
		_set_stage(pick)
		Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p1_kick") or _pressed("back"):
		_locked_in[1] = false
		_locked_in[2] = false
		phase = "select"
	elif phase_time > 0.2 and (_pressed("p1_punch") or _pressed("start")):
		Sound.sfx("menu_select", -5.0, 0.0)
		phase = "versus"
		phase_time = 0.0
		_cues.clear()
		_prefetch_fighters([_id(1), _id(2)])
		Sound.music_volume(-18.0)


# ---------------------------------------------------------------- versus close-ups

func _id(p: int) -> String:
	if p == 2 and _boss_on:
		return Characters.BOSS
	return Characters.ROSTER[_cursor[p]]


func _process_versus() -> void:
	var id1 := _id(1)
	var id2 := _id(2)
	if _cue("challenger", 0.05):
		Sound.announce("new_challenger")
	if _cue("slam", 0.45):
		Sound.sfx("ground_pound", -2.0, 0.0)
		shake = 10.0
	if _boss_on and _cue("bossname", 1.0):
		Sound.announce("name_boss")
	# the call-outs are shown as speech bubbles on the versus screen, not spoken
	var skip := phase_time > 0.6 and (_pressed("start") or _pressed("p1_punch"))
	if phase_time > 8.2 or skip:
		Sound.music_volume(-9.0)
		_start_match()


func _start_match() -> void:
	var id1: String = _id(1)
	var id2: String = _id(2)
	var mirror := id1 == id2
	_keep_fighters([id1, id2])
	p1 = _spawn(1, id1, Color.WHITE, 1.0)
	# mirror match: player 2 gets a cooler palette and a slightly deeper voice
	# the demon speaks with a voice far below any man's
	p2 = _spawn(2, id2, Color(0.78, 0.9, 1.25) if mirror else Color.WHITE,
			0.6 if _boss_on else (0.9 if mirror else 1.0))
	p1.opponent = p2
	p2.opponent = p1
	p2.cpu = p2_cpu
	p2.cpu_level = maxi(cpu_level, 1) if _boss_on else cpu_level
	wins = {1: 0, 2: 0}
	round_num = 1
	Sound.play_music(STAGES[stage_idx]["music"])
	_crowd_start()
	_start_round()


## A fighter's full sprite set, loaded on first use.
func _fighter_data(id: String) -> Dictionary:
	if not _sprite_cache.has(id):
		var def := Characters.get_def(id)
		_sprite_cache[id] = SpriteLibrary.load_character(def["sprites"], def["json"])
	return _sprite_cache[id]


## Start loading these fighters' sheets on background threads, so the match starts
## without a pause. The loader collects them when the fighters are built.
func _prefetch_fighters(ids: Array) -> void:
	for id in ids:
		if _sprite_cache.has(id):
			continue
		var def := Characters.get_def(id)
		for path in SpriteLibrary.sheet_paths(def["sprites"], def["json"]):
			SpriteLibrary.request(path)


## Let go of every fighter's sprites except these, so only one match is ever in memory.
func _keep_fighters(ids: Array) -> void:
	for id in _sprite_cache.keys():
		if not id in ids:
			_sprite_cache.erase(id)
	# and of background loads for fighters that were picked and then changed
	var dirs: Array = []
	for id in ids:
		dirs.append(Characters.get_def(id)["sprites"])
	SpriteLibrary.flush_requests(dirs)


func _spawn(p: int, id: String, tint: Color, pitch: float) -> Fighter:
	var f := Fighter.new()
	f.floor_y = FLOOR_Y
	world.add_child(f)
	f.setup(p, id, _fighter_data(id), tint, pitch)
	f.knocked_out.connect(_on_ko)
	f.landed_hit.connect(_on_hit)
	f.quake.connect(func(amount: float): shake = max(shake, amount))
	f.ultra_requested.connect(_on_ultra)
	return f


# ---------------------------------------------------------------- rounds

func _start_round() -> void:
	_pan = 0.0
	for n in world.get_children():
		if n is Vfx.Dust or n is Vfx.Contact or n is Fireball or n is UltraFx or n is Prop or n is PropPiece:
			n.queue_free()
	for spec in STAGES[stage_idx].get("props", []):
		var prop := Prop.new()
		world.add_child(prop)
		prop.setup(spec[0], spec[1], FLOOR_Y)
	_trail.fill(1.0)
	_trail_delay.fill(0.0)
	p1.reset_for_round(400.0)
	p2.reset_for_round(880.0)
	clock = ROUND_TIME
	_ultra_t = -1.0
	_ultra_text_t = -1.0
	_ultra_user = null
	phase = "intro"
	phase_time = 0.0
	_cues.clear()
	_combo = {1: [0, 0.0], 2: [0, 0.0]}
	var final: bool = wins[1] == WINS_NEEDED - 1 and wins[2] == WINS_NEEDED - 1
	banner = "FINAL ROUND" if final else "ROUND %d" % round_num
	winner_text = ""
	Sound.music_volume(-9.0)


## Runs a cue once, the first time phase_time passes `at` in the current phase.
func _cue(id: String, at: float) -> bool:
	if phase_time >= at and not _cues.has(id):
		_cues[id] = true
		return true
	return false


func _process(delta: float) -> void:
	# keep menus and timers in real time even during hit-stop
	var real: float = delta / max(Engine.time_scale, 0.001)
	if paused:
		_process_pause()
		hud.queue_redraw()
		return
	phase_time += real
	_match_time += real
	if _ultra_text_t >= 0.0:
		_ultra_text_t += real
		if _ultra_text_t > ULTRA_TEXT_TIME or not phase in ["fight", "ko"]:
			_ultra_text_t = -1.0
	match phase:
		"title":
			_process_title()
		"select":
			_process_select()
		"stage":
			_process_stage()
		"versus":
			_process_versus()
		"map":
			_process_map()
		"champion":
			if phase_time > 2.0 and (_pressed("start") or _pressed("p1_punch") or _pressed("p1_kick")):
				_enter_title()
		"continue":
			_process_continue()
		"story":
			_process_story()
		"intro":
			if round_num == 1 and _cue("entrance", 0.0):
				# Jameel takes off his papakha before the first round
				p1.play_intro(2.7)
				p2.play_intro(2.7)
			if _cue("round", 1.3 if round_num == 1 else 0.2):
				var final := banner == "FINAL ROUND"
				Sound.announce("final_round" if final else ("round1" if round_num == 1 else "round2"))
			if _cue("fight", 2.3):
				banner = "FIGHT!"
				Sound.announce("fight")
			if phase_time > 3.0:
				banner = ""
				phase = "fight"
				p1.locked = false
				p2.locked = false
				# the entrance clip is not needed again until the next match
				p1.release_clip("intro")
				p2.release_clip("intro")
		"fight":
			if _ultra_t >= 0.0:
				_process_ultra_cutin(real)
			else:
				clock = max(clock - real, 0.0)
				if clock <= 0.0:
					_end_round(_leader(), "TIME")
		"ko":
			var match_over: bool = wins[1] >= WINS_NEEDED or wins[2] >= WINS_NEEDED
			if _round_winner and _cue("celebrate", 1.0):
				_round_winner.celebrate()
				if match_over:
					_round_winner.say("win")     # the one time a fighter speaks outside a special
			if match_over and _cue("next", 2.0):
				# a rematch or the next arcade fight opens with the entrance again
				p1.prepare_clip("intro")
				p2.prepare_clip("intro")
			if match_over and _round_winner and _cue("result", 4.0):
				banner = _result_text(_round_winner)
				winner_text = ""
				if p2_cpu:
					Sound.announce("you_win" if _round_winner.player == 1 else "you_lose")
				else:
					Sound.announce("p%d_wins" % _round_winner.player)
			if phase_time > (6.4 if match_over else 3.6):
				if wins[1] >= WINS_NEEDED or wins[2] >= WINS_NEEDED:
					phase = "victory"
					phase_time = 0.0
					_cues.clear()
					_champ = p1 if wins[1] > wins[2] else p2
					banner = ""
					winner_text = ""
					Sound.music_volume(-18.0)
				else:
					round_num += 1
					_start_round()
		"victory":
			if phase_time > 1.5 and _arcade:
				_process_arcade_victory()
			elif phase_time > 1.5:
				if _pressed("start") or _pressed("p1_punch"):
					wins = {1: 0, 2: 0}
					round_num = 1
					_start_round()
				elif _pressed("p1_kick"):
					_enter_select()

	if phase in ["intro", "fight", "ko"] and _pressed("start"):
		_set_paused(true)

	for p in [1, 2]:
		_combo[p][1] = max(float(_combo[p][1]) - real, 0.0)

	# Hit-stop can start mid-frame. Use the frame delta for cosmetics only.
	var visual_delta := minf(delta / GAME_SPEED, 0.05)
	if banner != _shown_banner:
		_shown_banner = banner
		_banner_age = 0.0
	else:
		_banner_age += minf(real, 0.05)
	if phase in ["fight", "ko"]:
		for fighter: Fighter in [p1, p2]:
			var i := fighter.player
			var hp := float(fighter.health) / fighter.max_health
			_trail_delay[i] = maxf(0.0, _trail_delay[i] - visual_delta)
			if _trail_delay[i] <= 0.0:
				_trail[i] = move_toward(_trail[i], hp, visual_delta * 0.62)
			_trail[i] = maxf(hp, _trail[i])

	# the stage (and its video) only runs on the screens that show it
	var stage_on := phase in STAGE_PHASES
	if world.visible != stage_on:
		world.visible = stage_on
		bg_video.paused = not stage_on
		ambience.set_process(stage_on)

	shake = max(shake - real * 30.0, 0.0)
	var jitter := Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	_frame_stage(visual_delta, jitter)
	if _fps_label.visible:
		_fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	hud.queue_redraw()


# Follow the midpoint in display space only. The HUD stays on its own CanvasLayer.
func _frame_stage(real: float, jitter: Vector2) -> void:
	if phase not in ["intro", "fight", "ko"] or not p1 or not p2:
		_pan = 0.0
		world.position = Vector2.ZERO
		bg.position = Vector2.ZERO
		bg_video.position = Vector2.ZERO
		ambience.parallax = 0.0
		ambience.position = Vector2.ZERO
		bg_video.scale = Vector2.ONE
		ambience.scale = Vector2.ONE
		if bg.texture:
			bg.scale = Vector2(1280, 720) / bg.texture.get_size()
		return
	var mid := (p1.position.x + p2.position.x) * 0.5
	var target := clampf((640.0 - mid) * 0.09, -36.0, 36.0)
	_pan = lerpf(_pan, target, 1.0 - exp(-real * 5.8))
	# A fast cross-up must not push the other player's anchor off the screen.
	var left := minf(p1.position.x, p2.position.x)
	var right := maxf(p1.position.x, p2.position.x)
	_pan = clampf(_pan, minf(0.0, 70.0 - left), maxf(0.0, 1210.0 - right))
	world.position = jitter + Vector2(_pan, 0)
	# Keep the still, crowd film and painted lights registered to one another.
	# Overscan hides the edges even on the boss's hardest slam.
	var zoom := 1.08
	var offset := Vector2(640, 590) * (1.0 - zoom) - Vector2(_pan * 0.54, 0)
	offset.y -= jitter.y - clampf(jitter.y, -10.0, 10.0)
	offset.x -= jitter.x - clampf(jitter.x, -30.0, 30.0)
	bg.position = offset
	bg_video.position = offset
	ambience.parallax = _pan
	ambience.position = offset
	bg_video.scale = Vector2.ONE * zoom
	ambience.scale = bg_video.scale
	if bg.texture:
		bg.scale = Vector2(1280, 720) * zoom / bg.texture.get_size()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.physical_keycode == KEY_F3:
		_fps_label.visible = not _fps_label.visible
	elif event.physical_keycode == KEY_F11 or (event.physical_keycode == KEY_ENTER and event.alt_pressed):
		_toggle_fullscreen()
	elif event.physical_keycode == KEY_F2 and not _arcade:
		p2_cpu = not p2_cpu
		if p2:
			p2.cpu = p2_cpu
			p2.cpu_level = cpu_level
	elif event.physical_keycode == KEY_ESCAPE:
		if paused:
			_set_paused(false)
		elif phase in ["intro", "fight", "ko"]:
			_set_paused(true)


# ---------------------------------------------------------------- pause

func _set_paused(on: bool) -> void:
	paused = on
	_help_open = false
	get_tree().paused = on
	Engine.time_scale = GAME_SPEED
	_pause_idx = 0
	if on:
		Sound.music_volume(-20.0)
	elif phase in ["intro", "fight"]:
		Sound.music_volume(-9.0)


func _process_pause() -> void:
	if _help_open:
		_process_help()
		return
	if _pressed("p1_up"):
		_pause_idx = (_pause_idx - 1 + PAUSE_ITEMS.size()) % PAUSE_ITEMS.size()
	elif _pressed("p1_down"):
		_pause_idx = (_pause_idx + 1) % PAUSE_ITEMS.size()
	elif _pressed("p1_kick"):
		_set_paused(false)
	elif _pressed("p1_punch") or _pressed("start"):
		match PAUSE_ITEMS[_pause_idx]:
			"RESUME":
				_set_paused(false)
			"HOW TO PLAY":
				_open_help()
			"CHARACTER SELECT":
				_enter_select()
			"TITLE SCREEN":
				_enter_title()


# ---------------------------------------------------------------- how to play

func _open_help() -> void:
	_help_open = true
	_help_page = 0
	Sound.sfx("menu_select", -5.0, 0.0)


func _process_help() -> void:
	if _pressed("p1_left") or _pressed("p1_right") or _pressed("p2_left") or _pressed("p2_right"):
		var step := 1 if (_pressed("p1_right") or _pressed("p2_right")) else -1
		_help_page = (_help_page + step + HELP_PAGES) % HELP_PAGES
		Sound.sfx("menu_move", -4.0, 0.0)
	elif _pressed("p1_kick") or _pressed("p1_punch") or _pressed("start") or _pressed("back"):
		_help_open = false
		Sound.sfx("menu_move", -4.0, 0.0)


func _draw_help(font: Font) -> void:
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.01, 0.05))
	_heading(84, "HOW TO PLAY", 58)
	var tabs: Array[String] = ["CONTROLS", "MOVES", "FIGHTERS"]
	font = _ui_bold
	for i in HELP_PAGES:
		var col := GOLD if i == _help_page else Color(1, 1, 1, 0.4)
		hud.draw_string(_caps_font, Vector2(220 + i * 300, 132), tabs[i], HORIZONTAL_ALIGNMENT_CENTER, 240, 20, col)
	hud.draw_line(Vector2(250 + _help_page * 300, 144), Vector2(430 + _help_page * 300, 144), GOLD, 3.0)
	if _help_page == 0:
		var cols: Array[float] = [90.0, 470.0, 700.0, 930.0]
		var heads: Array[String] = ["", "PLAYER 1", "PLAYER 2", "JOYPAD"]
		for c in 4:
			hud.draw_string(font, Vector2(cols[c], 200), heads[c], HORIZONTAL_ALIGNMENT_LEFT, -1, 20,
					Color(0.3, 0.9, 1.0))
		for r in HELP_CONTROLS.size():
			var y := 250.0 + r * 56.0
			hud.draw_rect(Rect2(70, y - 32, 1140, 46), Color(1, 1, 1, 0.04 if r % 2 == 0 else 0.0))
			for c in 4:
				hud.draw_string(font, Vector2(cols[c], y), HELP_CONTROLS[r][c], HORIZONTAL_ALIGNMENT_LEFT,
						-1, 24 if c == 0 else 22, Color.WHITE if c == 0 else Color(1, 0.9, 0.6))
	elif _help_page == 1:
		for r in HELP_MOVES.size():
			var y := 192.0 + r * 39.0
			hud.draw_rect(Rect2(70, y - 28, 1140, 37), Color(1, 1, 1, 0.04 if r % 2 == 0 else 0.0))
			hud.draw_string(font, Vector2(90, y), HELP_MOVES[r][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
			hud.draw_string(font, Vector2(420, y), HELP_MOVES[r][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20,
					Color(1, 0.9, 0.6))
	else:
		# every fighter's named moves, straight from the character data
		var cols: Array[float] = [64.0, 232.0, 422.0, 624.0, 822.0, 1022.0]
		var heads: Array[String] = ["FIGHTER", "SPECIAL", "KICK SPECIAL", "LEAP", "ULTRA", "THROW"]
		for c in cols.size():
			hud.draw_string(font, Vector2(cols[c], 180), heads[c], HORIZONTAL_ALIGNMENT_LEFT, -1, 18,
					Color(0.3, 0.9, 1.0))
		for r in Characters.ROSTER.size():
			var id: String = Characters.ROSTER[r]
			var d := Characters.get_def(id)
			var y := 222.0 + r * 44.0
			hud.draw_rect(Rect2(60, y - 28, 1160, 40), Color(1, 1, 1, 0.04 if r % 2 == 0 else 0.0))
			var throw_name: String = str(Fighter.THROWS.get(id, {}).get("name", "-"))
			# first name only, unless it's a title like BABA (then BABA SHER)
			var words: PackedStringArray = str(d["name"]).split(" ")
			var short_name: String = words[0] if words[0].length() > 4 or words.size() == 1 \
					else words[0] + " " + words[1]
			var cells: Array = [short_name, d.get("special_name", "-"),
					d.get("kick_special_name", "-"), d.get("leap_special_name", "-"),
					d.get("ultra_name", "-"), throw_name]
			for c in cells.size():
				hud.draw_string(font, Vector2(cols[c], y), str(cells[c]), HORIZONTAL_ALIGNMENT_LEFT, 196,
						19 if c == 0 else 15, Color.WHITE if c == 0 else Color(1, 0.9, 0.6))
	_key_hints(486, 704, [["A", "D"], "Switch page", ["K"], "or", ["ESC"], "Back"])


# ---------------------------------------------------------------- hits, KO

func _leader() -> Fighter:
	var a := float(p1.health) / p1.max_health
	var b := float(p2.health) / p2.max_health
	if is_equal_approx(a, b):
		return null
	return p1 if a > b else p2


func _on_ko(loser: Fighter) -> void:
	if phase == "fight":
		_hitstop(0.35)
		# both down in the same moment: nobody takes the round
		var other := loser.opponent
		_end_round(other if other.health > 0 else null, "K.O.")


func _end_round(winner: Fighter, why: String) -> void:
	phase = "ko"
	phase_time = 0.0
	# shots and ultras still in the air can't land after the round is decided
	p1.round_over = true
	p2.round_over = true
	p1.locked = true
	p2.locked = true
	_cues.clear()
	_round_winner = winner
	if winner:
		winner.prepare_clip("victory")
	banner = why
	if winner and winner.health == winner.max_health:
		banner = "PERFECT!"
	if winner:
		wins[winner.player] += 1
		winner_text = "%s WINS THE ROUND" % winner.display_name
	else:
		winner_text = "DRAW"

	if why == "K.O.":
		Sound.announce("perfect" if banner == "PERFECT!" else "ko")
		Sound.sfx("crowd", -3.0, 0.0)
	elif winner == null:
		Sound.announce("draw")
	else:
		Sound.announce("time")
	Sound.music_volume(-15.0)


## "YOU WIN!" / "YOU LOSE!" against the CPU, "PLAYER 1 WINS!" in versus.
func _result_text(winner: Fighter) -> String:
	if p2_cpu:
		return "YOU WIN!" if winner.player == 1 else "YOU LOSE!"
	return "PLAYER %d WINS!" % winner.player


func _on_hit(target: Fighter, blocked: bool) -> void:
	_trail_delay[target.player] = 0.26
	shake = max(shake, 3.0 if blocked else 8.0)
	if blocked:
		_hitstop(0.04)
		return
	_hitstop(0.07 if target.combo < 3 else 0.1)
	if target.combo >= 2:
		var attacker := target.opponent.player
		_combo[attacker] = [target.combo, 1.4]


# ---------------------------------------------------------------- ultra

## The fight never leaves the screen for an ultra: both fighters hold still for a
## beat while the move's name slams in over them, then the ultra plays out.
const ULTRA_FREEZE := 0.5
const ULTRA_TEXT_TIME := 2.1
const ULTRA_COLORS := {
	"beam": Color(0.45, 0.82, 1.0), "quake": Color(1.0, 0.7, 0.25), "rush": Color(0.55, 1.0, 0.45),
	"dragon": Color(1.0, 0.72, 0.2), "lion": Color(1.0, 0.8, 0.3), "avalanche": Color(0.7, 0.9, 1.0),
	"banshee": Color(0.4, 1.0, 0.6), "crash": Color(0.35, 0.78, 1.0), "stampede": Color(1.0, 0.76, 0.25),
	"tembo": Color(1.0, 0.84, 0.4)}

func _on_ultra(f: Fighter) -> void:
	if phase != "fight" or _ultra_t >= 0.0:
		f.meter = Fighter.METER_MAX     # refund: not allowed right now
		f.state = "idle"
		return
	_ultra_user = f
	_ultra_t = 0.0
	_ultra_text_t = 0.0
	_ultra_text = str(f.def.get("ultra_name", "ULTRA")).to_upper()
	_ultra_col = ULTRA_COLORS.get(str(f.def.get("ultra", "")), Color(1.0, 0.8, 0.3))
	f.frozen = true
	f.opponent.frozen = true
	Sound.announce("ultra")
	Sound.sfx("ultra_charge", 0.0, 0.0)
	Sound.music_volume(-20.0)


func _process_ultra_cutin(real: float) -> void:
	_ultra_t += real
	var f := _ultra_user
	if f == null or not is_instance_valid(f):
		_ultra_t = -1.0
		return
	if f.frozen and _ultra_t > ULTRA_FREEZE:
		f.frozen = false
		f.begin_ultra()
	# the opponent is released the moment the ultra's blast comes out
	if not f.frozen and (f.special_spawned or f.state != "ultra"):
		f.opponent.frozen = false
		_ultra_t = -1.0
		Sound.music_volume(-9.0)


## Freeze the action for a moment on impact, the way arcade fighters do.
func _hitstop(seconds: float) -> void:
	_hitstop_token += 1
	var token := _hitstop_token
	Engine.time_scale = 0.05 * GAME_SPEED
	await get_tree().create_timer(seconds, true, false, true).timeout
	if token == _hitstop_token and not paused:
		Engine.time_scale = GAME_SPEED


# ---------------------------------------------------------------- HUD

func _draw_hud() -> void:
	var font := ThemeDB.fallback_font
	match phase:
		"title":
			_draw_title(font)
			if _help_open:
				_draw_help(font)
			return
		"versus":
			_draw_versus(font)
			return
		"victory":
			_draw_victory(font)
			return
		"select":
			_draw_select(font)
			return
		"map":
			_draw_map_screen(font)
			return
		"champion":
			_draw_champion(font)
			return
		"continue":
			_draw_continue(font)
			return
		"story":
			_draw_story(font)
			return
		"stage":
			_draw_stage_select(font)
			return
	var w := 1280.0
	for fighter: Fighter in [p1, p2]:
		var right := fighter.player == 2
		var x := 712.0 if right else 36.0
		var label := fighter.display_name
		if right and fighter.cpu:
			label += "   /   CPU " + str(LEVELS[cpu_level])
		var plate := PackedVector2Array([Vector2(30, 23), Vector2(582, 23), Vector2(564, 59),
				Vector2(482, 59), Vector2(461, 92), Vector2(30, 92)])
		if right:
			for i in plate.size():
				plate[i].x = w - plate[i].x
		hud.draw_colored_polygon(plate, Color(0.045, 0.037, 0.064, 0.91))
		hud.draw_line(plate[0], plate[1], GOLD, 2.0, true)
		_health_bar(Rect2(x, 30, 532, 23), fighter, right)
		var align := HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
		hud.draw_string(_disp_font, Vector2(x, 83), label, align, 532, 26, Color("fff4db"))
		_win_marks(Vector2(507 if not right else 729, 66), wins[fighter.player])
		_meter_bar(Rect2(36 if not right else 944, 99, 300, 9), fighter, right)
	var crest := PackedVector2Array([Vector2(588, 22), Vector2(692, 22), Vector2(681, 78),
			Vector2(640, 96), Vector2(599, 78), Vector2(588, 22)])
	hud.draw_colored_polygon(crest, Color("16131c"))
	hud.draw_polyline(crest, GOLD, 2.0, true)
	var clock_color := Color("ff654c") if clock <= 10.0 else Color("fff2d2")
	hud.draw_string(_disp_font, Vector2(589, 65), "%02d" % int(ceil(clock)),
			HORIZONTAL_ALIGNMENT_CENTER, 100, 52, clock_color)
	hud.draw_string(_caps_font, Vector2(590, 83), "KO", HORIZONTAL_ALIGNMENT_CENTER, 100, 17, GOLD)

	# combo counters, on the attacker's side
	for p in [1, 2]:
		if float(_combo[p][1]) > 0.0:
			var a: float = clamp(float(_combo[p][1]) / 0.4, 0.0, 1.0)
			var x := 60.0 if p == 1 else w - 360.0
			_neon(font, Vector2(x, 190), "%d HITS" % int(_combo[p][0]), 46,
					Color(1.0, 0.25, 0.8, a), 300, HORIZONTAL_ALIGNMENT_LEFT if p == 1 else HORIZONTAL_ALIGNMENT_RIGHT)

	if banner != "" and phase == "ko":
		_announce("TIME OVER" if banner == "TIME" else banner, _banner_age, banner == "K.O.")
	elif banner != "":
		_announce(banner, _banner_age, false)
	if winner_text != "" and _banner_age >= 0.28:
		_outlined(_ui_bold, Vector2(0, 422), winner_text, 30, Color.WHITE)

	if _ultra_text_t >= 0.0 and phase != "ko":
		_draw_ultra_text()

	if paused:
		_draw_pause(font)
		if _help_open:
			_draw_help(font)


const SLIDE_TIME := 4.0
const SLIDE_FADE := 1.0


# Animate letters only. Never change phase durations, hit-stop or input windows.
func _announce(label: String, age: float, knockout: bool) -> void:
	var settle := pow(1.0 - clampf(age / 0.22, 0.0, 1.0), 3.0)
	var base := 164 if knockout else 112
	var size := int(base * (1.0 + 0.32 * settle))
	var width := _disp_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var reach := minf(600, width * 0.5 + 88.0) * (1.0 - 0.44 * settle)
	var ink := Color("22131b")
	var accent := Color("ff6035") if knockout else GOLD
	for side in [-1.0, 1.0]:
		var root := Vector2(640 + side * width * 0.49, 307)
		hud.draw_colored_polygon(PackedVector2Array([root + Vector2(0, -5), Vector2(640 + side * reach, 305),
				root + Vector2(0, 5)]), accent)
	var pos := Vector2(0, 311 + size * 0.32)
	hud.draw_string_outline(_disp_font, pos + Vector2(0, 7), label, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, 16, ink)
	hud.draw_string(_disp_font, pos + Vector2(0, 6), label, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, Color("b72b19"))
	hud.draw_string_outline(_disp_font, pos, label, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, 8, ink)
	hud.draw_string(_disp_font, pos, label, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, accent.lerp(Color.WHITE, 0.22 + 0.78 * settle))


func _draw_slide(i: int, age: float, alpha: float) -> void:
	var tex := _art_tex(_slides[i % _slides.size()])
	if tex == null:
		return
	# slow push-in while the slide is on screen
	var z: float = 1.0 + 0.07 * clamp(age / (SLIDE_TIME + SLIDE_FADE), 0.0, 1.0)
	var sz: Vector2 = Vector2(1280, 720) * z
	hud.draw_texture_rect(tex, Rect2(Vector2(640, 360) - sz * 0.5, sz), false, Color(1, 1, 1, alpha))


func _draw_title(_font: Font) -> void:
	var t := phase_time
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color.BLACK)
	var k := int(t / SLIDE_TIME)
	var age := fmod(t, SLIDE_TIME)
	if not _slides.is_empty():
		if k > 0 and age < SLIDE_FADE:
			# dissolve from the previous shot into the new one
			_draw_slide(k - 1, age + SLIDE_TIME, 1.0)
			_draw_slide(k, age, age / SLIDE_FADE)
		else:
			_draw_slide(k, age, 1.0)
	# soft shading instead of a hard panel: dark on the left for the menu, darker towards the bottom
	hud.draw_texture_rect(_shade_left, Rect2(0, 0, 860, 720), false)
	hud.draw_texture_rect(_shade_down, Rect2(0, 420, 1280, 300), false)

	# logo settles in once, then stays put
	var intro: float = clamp(t / 0.45, 0.0, 1.0)
	var settle := 1.0 - pow(1.0 - intro, 3.0)
	var mid := 268.0
	if _logo_tex:
		var lsz := _logo_tex.get_size()
		var w: float = 452.0 * lerpf(1.12, 1.0, settle)
		var h := w * lsz.y / lsz.x
		hud.draw_texture_rect(_logo_tex, Rect2(Vector2(mid, 132) - Vector2(w, h) * 0.5, Vector2(w, h)),
				false, Color(1, 1, 1, intro))
	else:
		hud.draw_string(_disp_font, Vector2(mid - 220, 170), GAME_TITLE, HORIZONTAL_ALIGNMENT_CENTER, 440, 110,
				Color(GOLD, intro))
	# tag line between two hair lines
	var ta: float = clamp((t - 0.3) / 0.4, 0.0, 1.0)
	var tag := "STREET FIGHTS AROUND THE WORLD"
	var tw := _caps_font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	hud.draw_string(_caps_font, Vector2(mid - tw * 0.5, 258), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(GOLD, ta))
	hud.draw_line(Vector2(44, 252), Vector2(mid - tw * 0.5 - 14, 252), Color(GOLD, 0.4 * ta), 1.0)
	hud.draw_line(Vector2(mid + tw * 0.5 + 14, 252), Vector2(492, 252), Color(GOLD, 0.4 * ta), 1.0)

	# name plate of the fighter in the picture, bottom right
	if not _slides.is_empty():
		var id: String = _slide_ids[k % _slide_ids.size()]
		var d := Characters.get_def(id)
		var na: float = clamp((age - 0.5) / 0.4, 0.0, 1.0) * clamp((SLIDE_TIME - age) / 0.3, 0.0, 1.0)
		var nx: float = 1236.0 + (1.0 - clamp((age - 0.5) / 0.4, 0.0, 1.0)) * 26.0
		var fighter_name: String = d["name"]
		var nw := _disp_font.get_string_size(fighter_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x
		hud.draw_string(_disp_font, Vector2(nx - nw + 2, 636), fighter_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 38,
				Color(0, 0, 0, 0.6 * na))
		hud.draw_string(_disp_font, Vector2(nx - nw, 634), fighter_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 38,
				Color(1, 1, 1, na))
		var sub := ("%s  ·  %s" % [d.get("country", ""), d.get("style", "")]).to_upper()
		var sw := _caps_font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		hud.draw_string(_caps_font, Vector2(nx - sw + 1, 659), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.7 * na))
		hud.draw_string(_caps_font, Vector2(nx - sw, 658), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(GOLD, na))
		_flag(id, Rect2(nx - nw - 62, 606, 44, 33), na)
		# thin line that fills while this fighter is on screen
		hud.draw_rect(Rect2(nx - 180, 668, 180, 2), Color(1, 1, 1, 0.16 * na))
		hud.draw_rect(Rect2(nx - 180, 668, 180.0 * age / SLIDE_TIME, 2), Color(GOLD, 0.9 * na))

	# footer: what the buttons do on the left, version on the right
	hud.draw_rect(Rect2(0, 682, 1280, 38), Color(0, 0, 0, 0.6))
	hud.draw_line(Vector2(0, 682), Vector2(1280, 682), Color(GOLD, 0.22), 1.0)
	if _options_open:
		_key_hints(44, 708, [["W", "S"], "Choose", ["A", "D"], "Change", ["K"], "Back"])
	else:
		_key_hints(44, 708, [["W", "S"], "Choose", ["J"], "or", ["ENTER"], "Select", ["F11"], "Full screen"])
	hud.draw_string(_ui_font, Vector2(840, 707), "v%s   ·   © 2026 QuietByte" % ProjectSettings.get_setting(
			"application/config/version", ""), HORIZONTAL_ALIGNMENT_RIGHT, 396, 15, Color(1, 1, 1, 0.5))

	_draw_menu(t)


## A row of button hints: an Array is drawn as key caps, a String as plain text after them.
func _key_hints(x: float, y: float, parts: Array) -> void:
	for part in parts:
		if part is Array:
			for key in part:
				var kw: float = maxf(_ui_bold.get_string_size(str(key), HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 12.0, 22.0)
				_cap_box.draw(hud.get_canvas_item(), Rect2(x, y - 16, kw, 21))
				hud.draw_string(_ui_bold, Vector2(x, y - 1), str(key), HORIZONTAL_ALIGNMENT_CENTER, kw, 14,
						Color(1, 1, 1, 0.92))
				x += kw + 4.0
			x += 4.0
		else:
			hud.draw_string(_ui_font, Vector2(x, y), str(part), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, 0.66))
			x += _ui_font.get_string_size(str(part), HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 20.0


## One menu row: slim highlight bar with an accent edge, crisp text, optional small hint.
## One menu row: the chosen one sits on an ember bar with a gold edge, the others wait quietly.
func _menu_row(x: float, y: float, label: String, sel: bool, t: float, a: float, size := 40) -> void:
	if sel:
		var pulse := 0.9 + 0.1 * sin(t * 4.0)
		var bh := size * 1.25
		hud.draw_texture_rect(_bar_tex, Rect2(40, y - bh * 0.76, 450, bh), false, Color(1, 1, 1, a * pulse))
		hud.draw_rect(Rect2(40, y - bh * 0.76, 5, bh), Color(GOLD, a))
		hud.draw_string(_disp_font, Vector2(x + 16, y + 2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.55 * a))
		hud.draw_string(_disp_font, Vector2(x + 14, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(1, 0.96, 0.84, a))
	else:
		hud.draw_string(_disp_font, Vector2(x, y - 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size * 0.8),
				Color(0.92, 0.89, 0.84, 0.74 * a))


func _draw_menu(t: float) -> void:
	var hint := ""
	if _options_open:
		hint = OPTION_HINTS.get(OPTION_ITEMS[_opt_idx], "")
		var head := "OPTIONS"
		var hw := _caps_font.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		hud.draw_string(_caps_font, Vector2(64, 318), head, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
		hud.draw_line(Vector2(64 + hw + 14, 312), Vector2(490, 312), Color(GOLD, 0.4), 1.0)
		for j in OPTION_ITEMS.size():
			var lab: String = OPTION_ITEMS[j]
			var y := 370.0 + j * 50.0
			var sel := j == _opt_idx
			_menu_row(64, y, lab, sel, t, 1.0, 32)
			var col := Color(1, 0.96, 0.84) if sel else Color(0.92, 0.89, 0.84, 0.74)
			var right := 462.0
			var left := right
			if lab == "MUSIC" or lab == "SOUND":
				# ten pips
				var level := vol_music if lab == "MUSIC" else vol_sound
				left = right - 10 * 13.0 + 3.0
				for k in 10:
					hud.draw_rect(Rect2(left + k * 13.0, y - 17, 10, 16), Color(GOLD, col.a) if k < level else Color(1, 1, 1, 0.16))
			elif lab == "CPU LEVEL" or lab == "DISPLAY":
				var val: String = LEVELS[cpu_level] if lab == "CPU LEVEL" else ("FULL SCREEN" if fullscreen else "WINDOW")
				var vw := _ui_bold.get_string_size(val, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
				left = right - vw
				hud.draw_string(_ui_bold, Vector2(left, y - 2), val, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)
			if sel and lab != "BACK":
				# little arrows either side (drawn: the fonts have no arrow glyphs)
				var cy := y - 9.0
				hud.draw_colored_polygon(PackedVector2Array([Vector2(left - 8, cy - 6), Vector2(left - 8, cy + 6), Vector2(left - 17, cy)]), GOLD)
				hud.draw_colored_polygon(PackedVector2Array([Vector2(right + 8, cy - 6), Vector2(right + 8, cy + 6), Vector2(right + 17, cy)]), GOLD)
	else:
		hint = TITLE_HINTS.get(TITLE_ITEMS[_menu_idx], "")
		for i in TITLE_ITEMS.size():
			# rows slide in one after another the first time
			var ia: float = clamp((t - 0.25 - i * 0.06) / 0.3, 0.0, 1.0)
			_menu_row(64.0 - (1.0 - ia) * 28.0, 344.0 + i * 54.0, TITLE_ITEMS[i], i == _menu_idx, t, ia)
	hud.draw_string(_ui_font, Vector2(66, 628), hint, HORIZONTAL_ALIGNMENT_LEFT, 440, 19,
			Color(0.9, 0.87, 0.8, 0.8 * clamp((t - 0.6) / 0.3, 0.0, 1.0)))


const SELECT_COLS := 5
const TILE := 86.0


func _tile_rect(i: int) -> Rect2:
	var n := Characters.ROSTER.size()
	var gap := 6.0
	var w := SELECT_COLS * TILE + (SELECT_COLS - 1) * gap
	var x0 := 640.0 - w / 2.0
	var y0 := 482.0
	return Rect2(x0 + (i % SELECT_COLS) * (TILE + gap), y0 + (i / SELECT_COLS) * (TILE + gap), TILE, TILE)


## Square crop of a fighter's close-up around his face.
func _face_tile(id: String, r: Rect2, tint := Color.WHITE) -> void:
	var tex: Texture2D = _faces.get(id)
	if tex == null:
		_portrait(id, "callout", r, false, tint)
		return
	hud.draw_texture_rect(tex, r, false, tint)


## Compact fighter card in a bottom corner of the select screen.
func _draw_facts(font: Font, id: String, x: float, p: int) -> void:
	var def := Characters.get_def(id)
	var col := Color(0.3, 0.6, 1.0) if p == 1 else Color(1.0, 0.35, 0.35)
	var panel := Rect2(x, 470, 380, 236)
	hud.draw_rect(panel, Color(0.04, 0.03, 0.1, 0.9))
	hud.draw_rect(panel, Color(col.r, col.g, col.b, 0.85), false, 3.0)
	# fighter, full body, on the outer side of the card
	var tex: Texture2D = _cards[id]["card"]
	var body_x := x + 8.0 if p == 1 else x + 380.0 - 138.0
	if tex:
		var anchor: Vector2 = _cards[id]["anchor"]
		var bh: float = _cards[id]["body_height"]
		var src := Rect2(anchor.x - bh * 0.6, anchor.y - bh * 1.08, bh * 1.2, bh * 1.12)
		var sc: float = 200.0 / src.size.y
		var size := src.size * sc
		var pos := Vector2(body_x + (130 - size.x) / 2.0, 496)
		if p == 2:
			hud.draw_set_transform(Vector2(pos.x + size.x, pos.y), 0.0, Vector2(-1, 1))
			hud.draw_texture_rect_region(tex, Rect2(Vector2.ZERO, size), src)
			hud.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			hud.draw_texture_rect_region(tex, Rect2(pos, size), src)
	var tx := x + 146.0 if p == 1 else x + 12.0
	var tw := 222.0
	var tag := ("%dP" % p) + (" CPU" if p == 2 and p2_cpu else "") + ("   READY" if _locked_in[p] else "")
	hud.draw_string(_ui_bold, Vector2(tx, 494), tag, HORIZONTAL_ALIGNMENT_LEFT, tw, 16, col)
	hud.draw_string(_ui_bold, Vector2(tx, 524), def["name"], HORIZONTAL_ALIGNMENT_LEFT, tw, 26, Color.WHITE)
	_flag(id, Rect2(tx, 534, 24, 18))
	hud.draw_string(_ui_font, Vector2(tx + 32, 549), "%s · %s" % [str(def["from"]).to_upper(), def.get("country", "")],
			HORIZONTAL_ALIGNMENT_LEFT, tw - 32, 14, Color(1, 0.85, 0.4))
	hud.draw_string(_ui_font, Vector2(tx, 570), "%s · Age %s · %s" % [def.get("style", ""), def.get("age", "?"),
			def.get("height", "")], HORIZONTAL_ALIGNMENT_LEFT, tw, 13, Color(0.85, 0.85, 0.95))
	var y := 580.0
	var stats: Dictionary = def.get("stats", {})
	for k in stats:
		y += 17
		hud.draw_string(_ui_font, Vector2(tx, y), str(k), HORIZONTAL_ALIGNMENT_LEFT, 80, 12, Color(0.8, 0.8, 0.9))
		for bb in 5:
			var on: bool = bb < int(stats[k])
			hud.draw_rect(Rect2(tx + 74 + bb * 29, y - 10, 25, 9),
					Color(col.r, col.g, col.b, 0.95) if on else Color(1, 1, 1, 0.12))
	hud.draw_multiline_string(_ui_font, Vector2(tx, y + 22), "%s · %s · %s" % [def["special_name"],
			def.get("kick_special_name", ""), def.get("ultra_name", "")], HORIZONTAL_ALIGNMENT_LEFT, tw, 12, 2,
			Color(0.4, 0.9, 1.0))


func _draw_select(font: Font) -> void:
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.03, 0.08, 1.0))
	_draw_map(MAP_SELECT)
	_draw_map_dots(MAP_SELECT, "select")
	_heading(54, "CHOOSE YOUR FIGHTER", 44)
	for side in [1, 2]:
		if side == 2 and _arcade:
			break
		var id := _id(side)
		var r := Rect2(14 if side == 1 else 1070, 93, 196, 348)
		var accent := Color("64bcff") if side == 1 else Color("ff775e")
		_portrait(id, "callout", r, _mirror_for(id, "callout", 1 if side == 1 else -1))
		hud.draw_texture_rect(_shade_down, Rect2(r.position.x, 322, 196, 119), false)
		hud.draw_rect(r, GOLD if _locked_in[side] else accent, false, 3)
		hud.draw_string(_caps_font, Vector2(r.position.x, 421), "READY" if _locked_in[side] else "P%d" % side,
				HORIZONTAL_ALIGNMENT_CENTER, 196, 19, GOLD if _locked_in[side] else accent)
	_draw_facts(font, Characters.ROSTER[_cursor[1]], 14, 1)
	if not _arcade:
		_draw_facts(font, Characters.ROSTER[_cursor[2]], 886, 2)
	for i in Characters.ROSTER.size():
		var id: String = Characters.ROSTER[i]
		var r := _tile_rect(i)
		hud.draw_rect(r.grow(3), Color(0, 0, 0, 0.85))
		_face_tile(id, r)
		hud.draw_rect(Rect2(r.position.x, r.end.y - 20, r.size.x, 20), Color(0, 0, 0, 0.65))
		hud.draw_string(_ui_bold, Vector2(r.position.x, r.end.y - 5), Characters.get_def(id)["name"],
				HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 12, Color.WHITE)
		for p in [1, 2]:
			if _cursor[p] != i or (p == 2 and _arcade):
				continue
			var col := Color(0.3, 0.6, 1.0) if p == 1 else Color(1.0, 0.3, 0.3)
			var pulse := 0.6 + 0.4 * sin(phase_time * 8.0)
			var g := 3.0 if p == 1 else 7.0
			hud.draw_rect(r.grow(g), Color(col.r, col.g, col.b, 1.0 if _locked_in[p] else pulse), false,
					4.0 if _locked_in[p] else 3.0)
			hud.draw_string(_ui_bold, Vector2(r.position.x + (4 if p == 1 else r.size.x - 28), r.position.y + 16),
					"%dP" % p, HORIZONTAL_ALIGNMENT_LEFT, 30, 13, col)
	if _arcade:
		hud.draw_rect(Rect2(1070, 93, 196, 348), Color("171422"))
		hud.draw_rect(Rect2(1070, 93, 196, 348), GOLD, false, 2)
		hud.draw_string(_disp_font, Vector2(1070, 242), "ARCADE", HORIZONTAL_ALIGNMENT_CENTER, 196, 42, GOLD)
		hud.draw_multiline_string(_ui_bold, Vector2(1070, 278), "Beat every fighter\naround the world",
				HORIZONTAL_ALIGNMENT_CENTER, 196, 19, 2, Color.WHITE)
	elif _locked_in[1] and _locked_in[2]:
		_neon(font, Vector2(0, 470), "VS", 36, Color(1, 0.85, 0.3))
	_outlined(font, Vector2(0, 714), "Arrows choose    Punch / Enter: select    Kick: back" +
			("" if _arcade else "    F2: toggle CPU"), 14, Color(1, 1, 1, 0.7))


# ---------------------------------------------------------------- world map

## Where each fighter's home is (longitude, latitude), for the world map.
const GEO := {"rustam": Vector2(51.39, 35.69), "babasher": Vector2(74.65, 36.32), "tiago": Vector2(-43.2, -22.9),
		"meilin": Vector2(104.07, 30.67), "jameel": Vector2(47.5, 42.98), "samandar": Vector2(69.17, 34.53),
		"finn": Vector2(-9.6, 53.0), "laxman": Vector2(83.0, 25.32), "buck": Vector2(-101.83, 35.22), "lekan": Vector2(35.87, -1.08)}
## Which side of the dot the flag goes, so neighbours (Kabul, Hunza, Tehran) don't overlap.
const GEO_LABEL := {"rustam": Vector2(-1, 1), "babasher": Vector2(1, -1), "tiago": Vector2(1, 0),
		"meilin": Vector2(1, 0), "jameel": Vector2(-1, -1), "samandar": Vector2(0, 1), "finn": Vector2(-1, -1), "laxman": Vector2(1, 1), "buck": Vector2(1, 1), "lekan": Vector2(-1, 1)}
## world.png covers longitude -125..145 at 1280 px wide (equirectangular), latitude 74 at the top.
const MAP_LON0 := -125.0
const MAP_PX := 1280.0 / 270.0
const MAP_LAT_TOP := 74.0
const MAP_SRC := Rect2(0, 20, 1280, 535)        # the part of world.png that holds every fighter
const MAP_SELECT := Rect2(224, 93, 832, 348)
const MAP_FULL := Rect2(0, 92, 1280, 535)


func _map_point(id: String, dst: Rect2) -> Vector2:
	var g: Vector2 = GEO.get(id, Vector2.ZERO)
	var px := Vector2((g.x - MAP_LON0) * MAP_PX, (MAP_LAT_TOP - g.y) * MAP_PX)
	return dst.position + (px - MAP_SRC.position) * (dst.size.x / MAP_SRC.size.x)


func _draw_map(dst: Rect2) -> void:
	if _map_tex:
		hud.draw_texture_rect_region(_map_tex, dst, MAP_SRC)
	hud.draw_rect(dst, Color(0.3, 0.9, 1.0, 0.35), false, 2.0)


## Glowing dots with flags. mode "select": every home is lit, the cursors' homes ring.
## mode "arcade": beaten = gold, the next stop pulses red, the player's home is blue, the rest grey.
func _draw_map_dots(dst: Rect2, mode: String) -> void:
	var t := phase_time
	for id in Characters.ROSTER:
		if not GEO.has(id):
			continue
		var c := _map_point(id, dst)
		var col := Color(0.3, 0.95, 1.0)
		var lit := true
		if mode == "arcade":
			if id in _beaten:
				col = Color(1.0, 0.82, 0.25)
			elif id == _map_to:
				col = Color(1.0, 0.3, 0.3)
			elif id == _id(1):
				col = Color(0.35, 0.65, 1.0)
			else:
				col = Color(0.5, 0.5, 0.55)
				lit = false
		if lit:
			for k in 3:
				hud.draw_circle(c, 9.0 + k * 5.0, Color(col.r, col.g, col.b, 0.12))
		hud.draw_circle(c, 5.0, col)
		hud.draw_circle(c, 2.0, Color(1, 1, 1, 0.9 if lit else 0.4))
		var ring := false
		if mode == "select":
			ring = id == _id(1) or (id == _id(2) and not _arcade)
		elif mode == "arcade":
			ring = id == _map_to
		if ring:
			var rr := 10.0 + fmod(t * 22.0, 22.0)
			hud.draw_arc(c, rr, 0, TAU, 32, Color(col.r, col.g, col.b, 1.0 - (rr - 10.0) / 22.0), 2.0)
		if mode == "arcade" and id in _beaten:
			hud.draw_polyline(PackedVector2Array([c + Vector2(-4, 0), c + Vector2(-1, 3), c + Vector2(5, -4)]),
					Color(0.1, 0.05, 0.0), 2.0)
		var side: Vector2 = GEO_LABEL.get(id, Vector2(1, 0))
		var fr := Rect2(c + Vector2(10 if side.x >= 0 else -34, -8 + side.y * 16), Vector2(24, 18))
		if side.x == 0:
			fr.position.x = c.x - 12
		_flag(id, fr, 1.0 if lit else 0.45)


func _start_arcade() -> void:
	var me := _id(1)
	_ladder.clear()
	for id in Characters.ROSTER:
		if id != me:
			_ladder.append(id)
	_ladder.shuffle()
	var st := _story_for(me)
	if not st.is_empty():
		# the story decides who he meets, and in what order
		var order: Array = (st["order"] as Array).filter(func(x): return x in Characters.ROSTER and x != me)
		if order.size() == _ladder.size():
			_ladder.assign(order)
	_ladder_i = 0
	_beaten.clear()
	_continues = CONTINUES
	_story_seen.clear()
	_boss_on = false
	if st.is_empty():
		_enter_map(me)
	else:
		Sound.music_volume(-16.0)
		_enter_story(_story_panels(me, "opening"), func(): _enter_map(me))


## Fly from `from` to the next opponent on the ladder.
func _enter_map(from: String) -> void:
	_clear_match()
	_map_from = from
	_map_to = _ladder[_ladder_i]
	phase = "map"
	phase_time = 0.0
	_cues.clear()
	Sound.music_volume(-14.0)


const MAP_FLIGHT := 2.6


func _process_map() -> void:
	if _cue("takeoff", 0.3):
		Sound.sfx("spin_whoosh", -8.0, 0.0)
	var skip := phase_time > 0.6 and (_pressed("start") or _pressed("p1_punch"))
	if phase_time > MAP_FLIGHT + 1.6 or skip:
		_cursor[2] = Characters.ROSTER.find(_map_to)
		for i in STAGES.size():
			if STAGES[i].get("home", "") == _map_to:
				_set_stage(i)
		_prefetch_fighters([_id(1), _id(2)])
		var why := _story_panels(_id(1), "fight", _map_to)
		if why.is_empty() or _story_seen.has(_map_to):
			_go_versus()
		else:
			# the picture of why these two fight, once per opponent
			_story_seen[_map_to] = true
			_enter_story(why, _go_versus)
	elif _pressed("p1_kick") or _pressed("back"):
		_enter_title()


func _go_versus() -> void:
	phase = "versus"
	phase_time = 0.0
	_cues.clear()
	Sound.music_volume(-18.0)


func _flight_point(a: Vector2, b: Vector2, u: float) -> Vector2:
	var mid := (a + b) * 0.5 - Vector2(0, a.distance_to(b) * 0.28 + 30.0)
	return a.lerp(mid, u).lerp(mid.lerp(b, u), u)


func _draw_plane(at: Vector2, dir: Vector2, col: Color) -> void:
	var f := dir.normalized()
	var s := Vector2(-f.y, f.x)
	var pts := PackedVector2Array([at + f * 16, at + f * 4 + s * 3, at + f * 2 + s * 15, at - f * 3 + s * 15,
			at - f * 4 + s * 3, at - f * 11 + s * 2, at - f * 13 + s * 7, at - f * 16 + s * 7, at - f * 14,
			at - f * 16 - s * 7, at - f * 13 - s * 7, at - f * 11 - s * 2, at - f * 4 - s * 3,
			at - f * 3 - s * 15, at + f * 2 - s * 15, at + f * 4 - s * 3])
	var shadow := PackedVector2Array()
	for q in pts:
		shadow.append(q + Vector2(5, 7))
	hud.draw_colored_polygon(shadow, Color(0, 0, 0, 0.35))
	hud.draw_colored_polygon(pts, col)


func _draw_map_screen(font: Font) -> void:
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.03, 0.08, 1.0))
	_draw_map(MAP_FULL)
	_draw_map_dots(MAP_FULL, "arcade")
	var a := _map_point(_map_from, MAP_FULL)
	var b := _map_point(_map_to, MAP_FULL)
	var u := clampf(phase_time / MAP_FLIGHT, 0.0, 1.0)
	var e := u * u * (3.0 - 2.0 * u)
	# dashed trail behind the plane
	var steps := 40
	for k in steps:
		var u0 := float(k) / steps
		if u0 > e:
			break
		if k % 2 == 0:
			hud.draw_line(_flight_point(a, b, u0), _flight_point(a, b, minf(u0 + 1.0 / steps, e)),
					Color(1, 1, 1, 0.8), 2.0)
	var p := _flight_point(a, b, e)
	var dir := _flight_point(a, b, minf(e + 0.02, 1.0)) - _flight_point(a, b, maxf(e - 0.02, 0.0))
	if dir.length() < 0.01:
		dir = b - a
	_draw_plane(p, dir, Color(0.95, 0.95, 1.0))
	var def := Characters.get_def(_map_to)
	hud.draw_rect(Rect2(0, 0, 1280, 90), Color(0, 0, 0, 0.6))
	_heading(52, "STAGE %d / %d" % [_ladder_i + 1, _ladder.size()], 40, GOLD)
	hud.draw_string(_ui_font, Vector2(0, 78), "%d beaten" % _beaten.size(), HORIZONTAL_ALIGNMENT_CENTER, 1280, 16,
			Color(1, 1, 1, 0.7))
	hud.draw_rect(Rect2(0, 630, 1280, 90), Color(0, 0, 0, 0.6))
	_flag(_map_to, Rect2(420, 652, 48, 36))
	hud.draw_string(_ui_bold, Vector2(484, 676), "NEXT:  %s" % def["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.WHITE)
	hud.draw_string(_ui_font, Vector2(484, 702), "%s, %s" % [def["from"], def.get("country", "")],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(1, 0.85, 0.4))
	_portrait(_map_to, "callout", Rect2(1020, 600, 220, 124), _mirror_for(_map_to, "callout", -1))


func _process_arcade_victory() -> void:
	var won := _champ.player == 1
	if _pressed("p1_kick"):
		_arcade = false
		_enter_title()
	elif _pressed("start") or _pressed("p1_punch"):
		if not won:
			_enter_continue()
			return
		if _boss_on:
			# the demon is down: the story can end
			_boss_on = false
			_clear_match()
			var last := _story_panels(_id(1), "ending")
			if last.is_empty():
				_go_champion()
			else:
				Sound.music_volume(-16.0)
				_enter_story(last, _go_champion)
			return
		_beaten.append(_map_to)
		_ladder_i += 1
		if _ladder_i >= _ladder.size():
			_enter_boss()
		else:
			_enter_map(_map_to)


## All nine are beaten. One fight is left, and it is not against a man.
func _enter_boss() -> void:
	_clear_match()
	_boss_on = true
	for i in STAGES.size():
		if STAGES[i].get("home", "") == Characters.BOSS:
			_set_stage(i)
	_prefetch_fighters([_id(1), Characters.BOSS])
	Sound.music_volume(-16.0)
	var me: String = Characters.get_def(_id(1))["name"]
	_enter_story([
		{"img": "res://assets/story/boss/peak.jpg", "tag": "THE LAST FIGHT",
			"text": "Nine fighters beaten. But the Golden Mace is kept on a mountain, and the mountain has a keeper older than the Dangal itself."},
		{"img": "res://assets/story/boss/demon.jpg", "tag": "THE LAST FIGHT   THE WHITE DEMON, MOUNT DAMAVAND",
			"text": "The White Demon. Twice the size of any man, and no champion has ever carried the Mace past him. %s climbs anyway." % me.capitalize()},
	], _go_versus)


func _go_champion() -> void:
	phase = "champion"
	phase_time = 0.0
	Sound.announce("you_win")


# ---------------------------------------------------------------- story

func _story_for(id: String) -> Dictionary:
	if _story_all.is_empty() and FileAccess.file_exists("res://assets/story/story.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/story/story.json"))
		if parsed is Dictionary:
			_story_all = parsed
	return _story_all.get(id, {})


## The pictures for one part of a fighter's story: "opening", "ending", or "fight" against `other`.
func _story_panels(id: String, part: String, other := "") -> Array:
	var st := _story_for(id)
	var out: Array = []
	if st.is_empty():
		return out
	var me: String = Characters.get_def(id)["name"]
	if part == "fight":
		var line: String = str((st["fights"] as Dictionary).get(other, ""))
		if line != "":
			var d := Characters.get_def(other)
			var n: int = (st["order"] as Array).find(other) + 1
			out.append({"img": "res://assets/story/%s/fight_%s.jpg" % [id, other],
					"tag": "FIGHT %d OF 9   %s, %s" % [n, d["name"], str(d["from"]).to_upper()], "text": line})
	else:
		var lines: Array = st.get(part, [])
		for i in lines.size():
			out.append({"img": "res://assets/story/%s/%s%d.jpg" % [id, "open" if part == "opening" else "end", i + 1],
					"tag": "%s   %s %d OF %d" % [me, "THE BEGINNING" if part == "opening" else "THE ENDING", i + 1, lines.size()],
					"text": str(lines[i])})
	return out


func _enter_story(panels: Array, done: Callable) -> void:
	_panels = panels
	_panel_i = 0
	_panel_at = 0.0
	_story_done = done
	phase = "story"
	phase_time = 0.0
	_cues.clear()
	Sound.sfx("menu_select", -8.0, 0.0)


func _process_story() -> void:
	var t := phase_time - _panel_at
	if t < 0.45:
		return
	var skip_all := _pressed("p1_kick") or _pressed("back")
	if skip_all or _pressed("start") or _pressed("p1_punch") or t > 16.0:
		_panel_i += 1
		_panel_at = phase_time
		if skip_all or _panel_i >= _panels.size():
			_panels = []
			var done := _story_done
			_story_done = Callable()
			if done.is_valid():
				done.call()
		else:
			Sound.sfx("menu_move", -5.0, 0.0)


func _draw_story(_font: Font) -> void:
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.02, 0.04))
	if _panels.is_empty() or _panel_i >= _panels.size():
		return
	var p: Dictionary = _panels[_panel_i]
	var t := phase_time - _panel_at
	var frame := Rect2(136, 14, 1008, 567)
	var tex := _art_tex(str(p["img"]))
	if tex != null:
		# the picture fills its frame and drifts in very slowly
		var ts := tex.get_size()
		var z: float = 1.0 + 0.045 * clampf(t / 12.0, 0.0, 1.0)
		var fit: float = maxf(frame.size.x / ts.x, frame.size.y / ts.y) * z
		var src_size := frame.size / fit
		hud.draw_texture_rect_region(tex, frame, Rect2((ts - src_size) * 0.5, src_size))
	else:
		hud.draw_rect(frame, Color(0.09, 0.08, 0.13))
		hud.draw_string(_disp_font, Vector2(frame.position.x, frame.get_center().y + 30), "DANGAL",
				HORIZONTAL_ALIGNMENT_CENTER, frame.size.x, 120, Color(1, 1, 1, 0.06))
	# Reveal only the artwork. Keep the story captions and skip cues legible.
	if t < 0.24:
		hud.draw_rect(frame, Color(INK, 0.7 * pow(1.0 - clampf(t / 0.24, 0.0, 1.0), 2.0)))
	# a comic panel: black keyline, white border
	hud.draw_rect(frame.grow(7), Color.BLACK, false, 4.0)
	hud.draw_rect(frame.grow(3), Color(0.97, 0.96, 0.93), false, 5.0)
	# the tag in the corner of the panel
	var tag: String = str(p["tag"])
	var tw: float = _caps_font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 26.0
	hud.draw_rect(Rect2(frame.position + Vector2(-3, -3), Vector2(tw, 30)), Color.BLACK)
	hud.draw_string(_caps_font, frame.position + Vector2(10, 18), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD)
	# the caption box under it, written out as it is read
	var box := Rect2(136, 594, 1008, 94)
	hud.draw_rect(box.grow(7), Color.BLACK, false, 4.0)
	hud.draw_rect(box.grow(3), Color(0.97, 0.96, 0.93), false, 5.0)
	hud.draw_rect(box, Color(0.99, 0.94, 0.78))
	var text: String = str(p["text"])
	var shown: String = text.substr(0, int(maxf(t - 0.25, 0.0) * 75.0))
	var th: float = _ui_bold.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 44, 21).y
	var top: float = box.position.y + (box.size.y - th) * 0.5 + _ui_bold.get_ascent(21)
	hud.draw_multiline_string(_ui_bold, Vector2(box.position.x + 22, top), shown, HORIZONTAL_ALIGNMENT_LEFT,
			box.size.x - 44, 21, 3, Color(0.09, 0.07, 0.05))
	# each picture comes up out of black
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 1.0 - clampf(t / 0.35, 0.0, 1.0)))
	if t > 0.8:
		_key_hints(432, 712, [["J"], "or", ["ENTER"], "Next", ["K"], "Skip the story"])
		hud.draw_string(_ui_font, Vector2(1000, 712), "%d / %d" % [_panel_i + 1, _panels.size()],
				HORIZONTAL_ALIGNMENT_RIGHT, 144, 15, Color(1, 1, 1, 0.5))


## Arcade, after a lost match: the beaten fighter, a countdown, and his diamonds.
func _enter_continue() -> void:
	_clear_match()
	phase = "continue"
	phase_time = 0.0
	_cues.clear()
	_continue_shown = -1
	_continue_state = "count" if _continues > 0 else "over"
	Sound.music_volume(-22.0)
	if _continue_state == "count":
		Sound.announce("continue")
	else:
		_continue_over()


func _continue_over() -> void:
	_continue_state = "over"
	phase_time = 0.0
	# his cry, slowed to a long groan, as the colour drains out of the scene
	Sound.voice(str(Characters.get_def(_id(1))["voice"]), 1, "ko_cry", 1.0, 0.68)
	Sound.announce("game_over")


func _process_continue() -> void:
	match _continue_state:
		"count":
			var left := CONTINUE_COUNT - int(phase_time - 1.0)
			if phase_time > 1.0 and left != _continue_shown and left >= 0:
				_continue_shown = left
				Sound.sfx("menu_move", -2.0 if left > 3 else 1.0, 0.0)
				Sound.announce("count_%d" % left)
			if phase_time > 0.4 and (_pressed("start") or _pressed("p1_punch")):
				_continues -= 1
				_continue_state = "yes"
				phase_time = 0.0
				Sound.sfx("menu_select", 0.0, 0.0)
				Sound.sfx("ultra_charge", -6.0, 0.0)
				Sound.voice(str(Characters.get_def(_id(1))["voice"]), 1, "special_shout")
			elif left < 0 or (phase_time > 0.4 and _pressed("p1_kick")):
				_continue_over()
		"yes":
			if phase_time > 2.2:
				hud.material = null
				if _boss_on:
					_prefetch_fighters([_id(1), Characters.BOSS])
					_go_versus()            # straight back up the mountain
				else:
					_enter_map(_map_from)   # back on the plane to the same opponent
		"over":
			if phase_time > 6.0 or (phase_time > 2.5 and (_pressed("start") or _pressed("p1_punch")
					or _pressed("p1_kick"))):
				hud.material = null
				_arcade = false
				_boss_on = false
				_enter_title()


func _draw_diamond(c: Vector2, r: float, filled: bool) -> void:
	var pts := PackedVector2Array([c + Vector2(0, -r * 1.25), c + Vector2(r, 0), c + Vector2(0, r * 1.25), c + Vector2(-r, 0)])
	if filled:
		hud.draw_colored_polygon(pts, Color(0.25, 0.85, 1.0))
		hud.draw_colored_polygon(PackedVector2Array([pts[0], pts[1], c]), Color(0.75, 0.97, 1.0))
		hud.draw_colored_polygon(PackedVector2Array([pts[2], pts[3], c]), Color(0.1, 0.55, 0.85))
	else:
		hud.draw_colored_polygon(pts, Color(0.1, 0.12, 0.18, 0.85))
	pts.append(pts[0])
	hud.draw_polyline(pts, Color(1, 1, 1, 0.9 if filled else 0.35), 2.5, true)


func _draw_continue(font: Font) -> void:
	var me := _id(1)
	# the whole screen loses its colour when he does not go on
	if _continue_state == "over":
		if _grey_mat == null:
			_grey_mat = ShaderMaterial.new()
			var sh := Shader.new()
			sh.code = "shader_type canvas_item;\nuniform float amount = 0.0;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV) * COLOR;\n\tfloat g = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n\tCOLOR = vec4(mix(c.rgb, vec3(g) * 0.8, amount), c.a);\n}\n"
			_grey_mat.shader = sh
		_grey_mat.set_shader_parameter("amount", clampf(phase_time / 1.6, 0.0, 1.0))
		hud.material = _grey_mat
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.02, 0.06))
	if _continue_state == "yes":
		# he is back: his aura picture bursts in over the beaten one
		var tex := _art_tex("res://assets/title/%s.jpg" % me)
		var k: float = clampf(phase_time / 0.25, 0.0, 1.0)
		if tex != null:
			var z: float = 1.12 - 0.08 * clampf(phase_time / 2.2, 0.0, 1.0)
			var sz: Vector2 = Vector2(1280, 720) * z
			hud.draw_texture_rect(tex, Rect2(Vector2(640, 360) - sz * 0.5, sz), false, Color(1, 1, 1, k))
		hud.draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, 0.85 * (1.0 - clampf(phase_time / 0.35, 0.0, 1.0))))
		_neon(_disp_font, Vector2(0, 640), "BACK IN THE DANGAL", 64, Color(1, 0.85, 0.2))
	else:
		_portrait(me, "beaten", Rect2(0, 0, 760, 720), _mirror_for(me, "beaten", 1), Color(0.8, 0.84, 0.95))
		hud.draw_rect(Rect2(700, 0, 580, 720), Color(0.03, 0.02, 0.06, 0.9))
		if _continue_fade == null:
			_continue_fade = _gradient([0.0, 1.0], [Color(0.03, 0.02, 0.06, 0.0), Color(0.03, 0.02, 0.06, 0.9)],
					Vector2(1, 0))
		hud.draw_texture_rect(_continue_fade, Rect2(520, 0, 180, 720), false)
		if _continue_state == "count":
			_neon(_disp_font, Vector2(700, 150), "CONTINUE?", 78, Color(1, 0.85, 0.2), 580.0)
			var left: int = clampi(CONTINUE_COUNT - int(phase_time - 1.0), 0, CONTINUE_COUNT)
			# each digit slams in big and settles
			var beat: float = fposmod(phase_time - 1.0, 1.0) if phase_time > 1.0 else 1.0
			var size: int = int(300.0 * (1.0 + 0.28 * maxf(0.0, 1.0 - beat / 0.22)))
			var col := Color(1, 1, 1) if left > 3 else Color(1.0, 0.3, 0.25)
			hud.draw_string(_disp_font, Vector2(706, 458), str(left), HORIZONTAL_ALIGNMENT_CENTER, 580, size, Color(0, 0, 0, 0.6))
			hud.draw_string(_disp_font, Vector2(700, 452), str(left), HORIZONTAL_ALIGNMENT_CENTER, 580, size, col)
		else:
			_neon(_disp_font, Vector2(700, 330), "GAME OVER", 96, Color(0.85, 0.85, 0.85), 580.0)
			_outlined(font, Vector2(350, 392), "%s leaves the Dangal" % Characters.get_def(me)["name"], 22, Color.WHITE)
	# the diamonds
	if _continue_state != "yes":
		for i in CONTINUES:
			_draw_diamond(Vector2(990 - (CONTINUES - 1) * 37 + i * 74, 560), 22.0, i < _continues)
		hud.draw_string(_caps_font, Vector2(700, 622), "CONTINUES", HORIZONTAL_ALIGNMENT_CENTER, 580, 18, Color(1, 1, 1, 0.7))
	if _continue_state == "count":
		_key_hints(826, 700, [["J"], "or", ["ENTER"], "Continue", ["K"], "Give up"])


func _draw_champion(font: Font) -> void:
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.03, 0.08, 1.0))
	_draw_map(MAP_FULL)
	_draw_map_dots(MAP_FULL, "arcade")
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.35))
	var me := _id(1)
	_portrait(me, "win", Rect2(0, 160, 620, 560), _mirror_for(me, "win", 1))
	_neon(font, Vector2(330, 120), "WORLD CHAMPION", 56, Color(1, 0.85, 0.2))
	_outlined(font, Vector2(330, 170), "%s beat every fighter in the Dangal" % Characters.get_def(me)["name"], 22,
			Color.WHITE)
	if phase_time > 2.0:
		hud.draw_string(font, Vector2(0, 712), "Press any button", HORIZONTAL_ALIGNMENT_CENTER, 1280, 16,
				Color(1, 1, 1, 0.7))


func _draw_stage_select(font: Font) -> void:
	hud.draw_rect(Rect2(0, 0, 1280, 140), Color(0.03, 0.01, 0.08, 0.75))
	hud.draw_rect(Rect2(0, 600, 1280, 120), Color(0.03, 0.01, 0.08, 0.75))
	_heading(88, "CHOOSE STAGE", 56)
	var sname: String = STAGES[stage_idx]["name"]
	_heading(662, sname, 44, GOLD)
	# arrows either side of the name (drawn: the fonts have no arrow glyphs)
	var half := _disp_font.get_string_size(sname, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x * 0.5 + 34.0
	var bob := 4.0 * sin(phase_time * 6.0)
	for side in [-1.0, 1.0]:
		var ax: float = 640.0 + side * (half + bob)
		hud.draw_colored_polygon(PackedVector2Array([Vector2(ax, 636), Vector2(ax, 660),
				Vector2(ax + side * 16.0, 648)]), GOLD)
	hud.draw_string(_ui_font, Vector2(0, 686), "%d / %d" % [stage_idx + 1, STAGES.size() - 1], HORIZONTAL_ALIGNMENT_CENTER,
			1280, 16, Color(1, 1, 1, 0.6))
	_key_hints(424, 710, [["A", "D"], "Change", ["J"], "or", ["ENTER"], "Fight!", ["K"], "Back"])


func _draw_pause(font: Font) -> void:
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.6))
	_heading(250, "PAUSED", 84)
	for i in PAUSE_ITEMS.size():
		var sel := i == _pause_idx
		var label: String = PAUSE_ITEMS[i]
		var y := 340.0 + i * 56.0
		if sel:
			hud.draw_texture_rect(_bar_tex, Rect2(640, y - 36, 260, 48), false)
			hud.draw_set_transform(Vector2(640, 0), 0.0, Vector2(-1, 1))
			hud.draw_texture_rect(_bar_tex, Rect2(0, y - 36, 260, 48), false)
			hud.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			hud.draw_string(_disp_font, Vector2(2, y + 2), label, HORIZONTAL_ALIGNMENT_CENTER, 1280, 40, Color(0, 0, 0, 0.55))
			hud.draw_string(_disp_font, Vector2(0, y), label, HORIZONTAL_ALIGNMENT_CENTER, 1280, 40, Color(1, 0.96, 0.84))
		else:
			hud.draw_string(_disp_font, Vector2(0, y - 1), label, HORIZONTAL_ALIGNMENT_CENTER, 1280, 32,
					Color(0.92, 0.89, 0.84, 0.74))


func _meter_bar(r: Rect2, f: Fighter, right_side: bool) -> void:
	hud.draw_rect(r.grow(2), Color(0, 0, 0, 0.7))
	var frac: float = f.meter / Fighter.METER_MAX
	var fill := Rect2(r.position, Vector2(r.size.x * frac, r.size.y))
	if right_side:
		fill.position.x = r.end.x - fill.size.x
	var full := frac >= 1.0
	var pulse := 0.6 + 0.4 * sin(phase_time * 10.0)
	var col := Color(0.3, 0.9, 1.0, pulse) if full else Color(0.2, 0.55, 1.0)
	hud.draw_rect(fill, col)
	if full:
		var font := ThemeDB.fallback_font
		var label := "ULTRA READY  [ I / Y ]" if f.player == 1 else "ULTRA READY  [ Num4 / Y ]"
		hud.draw_string(font, Vector2(r.position.x, r.end.y + 18), label,
				HORIZONTAL_ALIGNMENT_RIGHT if right_side else HORIZONTAL_ALIGNMENT_LEFT, r.size.x, 14,
				Color(0.4, 0.95, 1.0, pulse))


## Which way each close-up faces as drawn: -1 left, 1 right.
const PORTRAIT_FACING := {"boss_callout": -1, "boss_win": -1, "rustam_callout": -1, "babasher_callout": -1,
		"rustam_win": -1, "babasher_win": 1, "rustam_beaten": 1, "babasher_beaten": -1,
		"tiago_callout": -1, "tiago_win": 1, "tiago_beaten": -1,
		"meilin_callout": 1, "meilin_win": 1, "meilin_beaten": -1,
		"jameel_callout": 1, "jameel_win": 1, "jameel_beaten": -1,
		"samandar_callout": -1, "samandar_win": 1, "samandar_beaten": -1,
		"finn_callout": 1, "finn_win": 1, "finn_beaten": 1}


## True if the close-up must be mirrored so it faces `want` (-1 left, 1 right).
func _mirror_for(id: String, kind: String, want: int) -> bool:
	return int(PORTRAIT_FACING.get("%s_%s" % [id, kind], 1)) != want


## A portrait panel: the close-up image cropped to fill `r`, optionally mirrored and tinted.
func _portrait(id: String, kind: String, r: Rect2, mirror: bool, tint := Color.WHITE) -> void:
	var tex := _portrait_tex(id, kind)
	if tex == null:
		# fall back to the idle sprite if the close-up is missing
		tex = _cards.get(id, {}).get("card")
	if tex == null:
		return
	var ts := tex.get_size()
	var s: float = max(r.size.x / ts.x, r.size.y / ts.y)
	var src_size := r.size / s
	var src := Rect2((ts - src_size) * 0.5, src_size)
	if mirror:
		# flip with a transform: a negative-width rect draws nothing
		hud.draw_set_transform(Vector2(r.position.x + r.size.x, r.position.y), 0.0, Vector2(-1, 1))
		hud.draw_texture_rect_region(tex, Rect2(Vector2.ZERO, r.size), src, tint)
		hud.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		hud.draw_texture_rect_region(tex, r, src, tint)


## Comic-book speech bubble: white rounded balloon, thick black outline, a tail pointing at the speaker.
## `at` is the top-left of the text area; `tail_to` is where the tail points.
func _speech(font: Font, at: Vector2, text: String, width: float, tail_to: Vector2, pop := 1.0) -> void:
	var fs := 24
	var tsz := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, width, fs)
	var pad := Vector2(26, 18)
	var box := Rect2(at - pad, Vector2(width, tsz.y) + pad * 2.0)
	var s: float = 0.6 + 0.4 * pop
	var c := box.get_center()
	box = Rect2(c - box.size * 0.5 * s, box.size * s)
	# tail: a wedge from the balloon's edge toward the speaker
	var base_c := Vector2(clamp(tail_to.x, box.position.x + 40, box.end.x - 40),
			box.end.y - 4 if tail_to.y > box.end.y else box.position.y + 4)
	var tail := PackedVector2Array([base_c + Vector2(-18, 0), base_c + Vector2(18, 0),
			base_c.lerp(tail_to, 0.55)])
	_bubble_box.bg_color = Color.BLACK
	_bubble_box.set_corner_radius_all(int(box.size.y * 0.5))
	_bubble_box.draw(hud.get_canvas_item(), box.grow(5))
	var grown := PackedVector2Array([tail[0] + Vector2(-6, 0), tail[1] + Vector2(6, 0),
			tail[2] + (tail[2] - base_c).normalized() * 7.0])
	hud.draw_colored_polygon(grown, Color.BLACK)
	_bubble_box.bg_color = Color(1, 1, 0.97)
	_bubble_box.draw(hud.get_canvas_item(), box)
	hud.draw_colored_polygon(tail, Color(1, 1, 0.97))
	if pop >= 1.0:
		hud.draw_multiline_string(font, at + Vector2(0, fs), text, HORIZONTAL_ALIGNMENT_CENTER, width, fs,
				-1, Color(0.08, 0.06, 0.1))


func _draw_versus(font: Font) -> void:
	var id1 := _id(1)
	var id2 := _id(2)
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.04, 0.02, 0.08, 1.0))
	var slide: float = clamp(phase_time / 0.35, 0.0, 1.0)
	var eased := 1.0 - pow(1.0 - slide, 3.0)
	# P1 faces right, P2 faces left. The close-ups were drawn Rustam facing right and
	# Baba Sher facing left, so mirror whichever one is on the wrong side.
	var left := Rect2(-640.0 + 640.0 * eased, 0, 640, 720)
	var right := Rect2(1280.0 - 640.0 * eased, 0, 640, 720)
	_portrait(id1, "callout", left, _mirror_for(id1, "callout", 1))
	_portrait(id2, "callout", right, _mirror_for(id2, "callout", -1),
			Color(0.8, 0.9, 1.2) if id1 == id2 else Color.WHITE)
	hud.draw_texture_rect(_shade_down, Rect2(0, 498, 1280, 222), false)
	var split := clampf((phase_time - 0.26) / 0.19, 0.0, 1.0)
	if split > 0.0:
		var top := Vector2(640, 360 - 360 * split)
		var bottom := Vector2(640, 360 + 360 * split)
		hud.draw_line(top, bottom, INK, 12.0)
		hud.draw_line(top, bottom, GOLD, 4.0)
		var flare := clampf(1.0 - absf(phase_time - 0.45) / 0.24, 0.0, 1.0)
		for i in 16:
			var direction := Vector2.from_angle(TAU * i / 16.0 + 0.1)
			var from := Vector2(640, 360) + direction * 46.0
			hud.draw_line(from, from + direction * (85.0 + i % 3 * 23.0), Color(GOLD, flare), 3.0, true)
	if phase_time > 0.45:
		var pop: float = clamp((phase_time - 0.45) / 0.15, 0.0, 1.0)
		_neon(_disp_font, Vector2(0, 400), "VS", int(lerp(260.0, 150.0, pop)), Color(1, 0.85, 0.2))
	_outlined(font, Vector2(-320, 680), Characters.get_def(id1)["name"], 46, Color(0.4, 0.75, 1.0))
	_outlined(font, Vector2(320, 680), Characters.get_def(id2)["name"], 46, Color(1.0, 0.4, 0.4))
	var n1 := font.get_string_size(Characters.get_def(id1)["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	var n2 := font.get_string_size(Characters.get_def(id2)["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	_flag(id1, Rect2(320 - n1 * 0.5 - 84, 638, 68, 51))
	_flag(id2, Rect2(960 + n2 * 0.5 + 16, 638, 68, 51))
	if phase_time > 1.6:
		_speech(font, Vector2(60, 70), Characters.get_def(id1)["callout_text"], 480, Vector2(330, 260),
				clamp((phase_time - 1.6) / 0.12, 0.0, 1.0))
	if phase_time > 4.4:
		_speech(font, Vector2(740, 70), Characters.get_def(id2)["callout_text"], 480, Vector2(950, 260),
				clamp((phase_time - 4.4) / 0.12, 0.0, 1.0))
	hud.draw_string(font, Vector2(0, 712), "Punch / Enter to skip", HORIZONTAL_ALIGNMENT_CENTER,
			1280, 14, Color(1, 1, 1, 0.45))


func _draw_victory(font: Font) -> void:
	if _champ == null:
		return
	var loser := _champ.opponent
	hud.draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.02, 0.06))
	var champ_left := _champ.player == 1
	var big := Rect2(0 if champ_left else 480, 0, 800, 720)
	var small := Rect2(860 if champ_left else 40, 150, 380, 420)
	# the winner faces the loser's panel
	_portrait(_champ.char_id, "win", big, _mirror_for(_champ.char_id, "win", 1 if champ_left else -1))
	var reveal := clampf(phase_time / 0.38, 0.0, 1.0)
	hud.draw_line(Vector2(big.get_center().x + (398 if champ_left else -398), 0),
			Vector2(big.get_center().x + (398 if champ_left else -398), 720 * reveal), GOLD, 4)
	small.position.x += (1 if champ_left else -1) * 32.0 * pow(1.0 - reveal, 3.0)
	hud.draw_rect(small.grow(3), Color("99794a"), false, 3.0)
	_portrait(loser.char_id, "beaten", small,
			_mirror_for(loser.char_id, "beaten", -1 if champ_left else 1), Color(0.75, 0.8, 0.95))
	# the title sits over the loser's side, above the small panel, so the winner's face stays clear
	var name_x: float = small.get_center().x - 640.0
	var title := _result_text(_champ)
	var tsize := 68
	while tsize > 30 and _disp_font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, tsize).x > 430:
		tsize -= 4
	_neon(_disp_font, Vector2(name_x, 82), title, tsize, Color(1, 0.85, 0.2))
	_outlined(font, Vector2(name_x, 128), "%s WINS THE DANGAL" % _champ.display_name, 22, Color.WHITE)
	if phase_time > 1.4:
		var sx := 60.0 if champ_left else 560.0
		_speech(font, Vector2(sx, 600), _champ.def["tease_text"], 640,
				Vector2(big.position.x + big.size.x * 0.5, 470), clamp((phase_time - 1.4) / 0.12, 0.0, 1.0))
	if phase_time > 3.4:
		_speech(font, Vector2(small.position.x + 10, small.end.y + 40), loser.def["groan_text"],
				360, Vector2(small.get_center().x, small.end.y - 20), clamp((phase_time - 3.4) / 0.12, 0.0, 1.0))
	if phase_time > 1.5:
		var hint := "Enter / Start: rematch      Kick: character select"
		if _arcade:
			hint = (("Punch / Enter: the ending      Kick: quit" if _boss_on else "Punch / Enter: next fight      Kick: quit")
					if _champ.player == 1
					else "Punch / Enter: continue      Kick: quit")
		hud.draw_string(font, Vector2(0, 712), hint, HORIZONTAL_ALIGNMENT_CENTER, 1280, 16, Color(1, 1, 1, 0.7))


func _draw_ultra_text() -> void:
	var t := _ultra_text_t
	var a: float = clampf(t / 0.05, 0.0, 1.0) * clampf((ULTRA_TEXT_TIME - t) / 0.3, 0.0, 1.0)
	var col := _ultra_col
	var land: float = clampf(t / 0.2, 0.0, 1.0)             # 0 flying in, 1 landed
	var slam: float = 1.0 + 2.2 * pow(1.0 - land, 3.0) + 0.03 * maxf(t - 0.2, 0.0)
	var flash: float = clampf(1.0 - (t - 0.2) / 0.3, 0.0, 1.0) if t >= 0.2 else 0.0
	var font := _disp_font
	var size := 138
	var w: float = font.get_string_size(_ultra_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if w > 1080.0:
		size = int(size * 1080.0 / w)
		w = font.get_string_size(_ultra_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var base := Vector2(-w * 0.5, (font.get_ascent(size) - font.get_descent(size)) * 0.5)
	var half_h: float = size * 0.5

	# the hit of the name landing lights the whole scene for an instant
	if flash > 0.0:
		hud.draw_rect(Rect2(0, 0, 1280, 720), Color(col.r, col.g, col.b, 0.16 * flash * a))

	hud.draw_set_transform(Vector2(640, 228), deg_to_rad(-3.0), Vector2.ONE)
	# a soft streak behind the name that thins out to nothing at both ends
	var reach: float = lerpf(200.0, 760.0, clampf(t / 0.25, 0.0, 1.0))
	var dark := Color(0, 0, 0, 0.5 * a)
	var none := Color(0, 0, 0, 0)
	for side in [-1.0, 1.0]:
		hud.draw_polygon(PackedVector2Array([Vector2(0, -half_h * 0.78), Vector2(side * reach, -half_h * 0.2),
				Vector2(side * reach, half_h * 0.2), Vector2(0, half_h * 0.78)]),
				PackedColorArray([dark, none, none, dark]))
	var line := Color(col.r, col.g, col.b, 0.9 * a)
	var line0 := Color(col.r, col.g, col.b, 0.0)
	for yy in [-half_h * 0.86, half_h * 0.86]:
		for side in [-1.0, 1.0]:
			hud.draw_polygon(PackedVector2Array([Vector2(0, yy - 2.5), Vector2(side * reach * 0.82, yy - 0.5),
					Vector2(side * reach * 0.82, yy + 0.5), Vector2(0, yy + 2.5)]),
					PackedColorArray([line, line0, line0, line]))

	hud.draw_set_transform(Vector2(640, 228), deg_to_rad(-3.0), Vector2(slam, slam))
	var deep := Color(col.r * 0.32, col.g * 0.2, col.b * 0.22, a)
	var fill: Color = col.lerp(Color.WHITE, 0.5).lerp(Color.WHITE, flash)
	fill.a = a
	hud.draw_string(font, base + Vector2(8, 11), _ultra_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.5 * a))
	hud.draw_string_outline(font, base, _ultra_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 22, Color(0.03, 0.02, 0.04, a))
	hud.draw_string_outline(font, base, _ultra_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 10, deep)
	hud.draw_string(font, base + Vector2(0, 5), _ultra_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(col.r, col.g, col.b, a))
	hud.draw_string(font, base, _ultra_text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, fill)
	hud.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# small spaced caption above the name
	var cap := "ULTRA ATTACK"
	var ca: float = a * clampf((t - 0.15) / 0.15, 0.0, 1.0)
	var cw: float = _caps_font.get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	var cy: float = 228.0 - half_h - 12.0
	hud.draw_string_outline(_caps_font, Vector2(640 - cw * 0.5, cy), cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 6, Color(0, 0, 0, 0.85 * ca))
	hud.draw_string(_caps_font, Vector2(640 - cw * 0.5, cy), cap, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, ca))


func _health_bar(r: Rect2, f: Fighter, right_side: bool) -> void:
	hud.draw_rect(r.grow(3), Color(0, 0, 0, 0.7))
	hud.draw_rect(r, Color("301921"))
	var recent := Rect2(r.position, Vector2(r.size.x * _trail[f.player], r.size.y))
	if right_side:
		recent.position.x = r.end.x - recent.size.x
	hud.draw_rect(recent, Color("ef4142"))
	var frac := float(f.health) / f.max_health
	var fill := Rect2(r.position, Vector2(r.size.x * frac, r.size.y))
	if right_side:
		fill.position.x = r.end.x - fill.size.x
	var col := Color(1, 0.8, 0.15) if frac > 0.3 else Color(1, 0.3, 0.1)
	hud.draw_rect(fill, col)
	if fill.size.x > 0:
		hud.draw_rect(Rect2(fill.position, Vector2(fill.size.x, 5)), Color(1, 1, 0.88, 0.44))
		hud.draw_rect(Rect2(fill.position + Vector2(0, 17), Vector2(fill.size.x, 6)), Color(0.64, 0.16, 0.03, 0.34))
	for tick in range(1, 10):
		var at := r.position + Vector2(r.size.x * tick / 10.0, 0)
		hud.draw_line(at, at + Vector2(0, 7), Color(0, 0, 0, 0.42), 2)


func _win_marks(at: Vector2, n: int) -> void:
	for i in WINS_NEEDED:
		var c := Color(1, 0.8, 0.2) if i < n else Color(0.2, 0.2, 0.2, 0.8)
		var center := at + Vector2(i * 22 + 8, 8)
		hud.draw_circle(center, 10, Color("171320"))
		hud.draw_circle(center, 8, c)
		hud.draw_arc(center, 8, 0, TAU, 20, GOLD, 1.2, true)


## A fighter's country flag with a thin dark border.
func _flag(id: String, r: Rect2, alpha := 1.0) -> void:
	var tex: Texture2D = _flags.get(id)
	if tex == null:
		return
	hud.draw_rect(r.grow(3), Color(0, 0, 0, 0.8 * alpha))
	hud.draw_texture_rect(tex, r, false, Color(1, 1, 1, alpha))


## A screen heading in the display face: centred, with a soft drop shadow.
func _heading(y: float, text: String, size: int, col := Color(1, 0.96, 0.84)) -> void:
	hud.draw_string(_disp_font, Vector2(3, y + 3), text, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, Color(0, 0, 0, 0.6 * col.a))
	hud.draw_string(_disp_font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, col)


func _outlined(font: Font, at: Vector2, text: String, size: int, col: Color) -> void:
	for o in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)]:
		hud.draw_string(font, at + o, text, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, Color.BLACK)
	hud.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_CENTER, 1280, size, col)


## Neon-sign text: soft coloured glow layers under a bright core.
func _neon(font: Font, at: Vector2, text: String, size: int, col: Color,
		width := 1280.0, align := HORIZONTAL_ALIGNMENT_CENTER) -> void:
	var glow := Color(col.r, col.g, col.b, col.a * 0.18)
	for r in [6.0, 4.0, 2.0]:
		for o in [Vector2(-r, 0), Vector2(r, 0), Vector2(0, -r), Vector2(0, r)]:
			hud.draw_string(font, at + o, text, align, width, size, glow)
	hud.draw_string(font, at, text, align, width, size, col)
	hud.draw_string(font, at, text, align, width, size, Color(1, 1, 1, col.a * 0.35))
