extends SceneTree
## Makes the Microsoft Store tile pictures (packaging/msix/Assets) from the game icon.
##
## Run it from a folder that is NOT a Godot project, so the game project itself is not opened:
##   cd /tmp && godot --headless --script <repo>/packaging/msix/make_tiles.gd -- <repo>/icon.png <repo>/packaging/msix/Assets
## The pictures are kept in the repository; run this again only when the icon changes.

## Square pictures: file name -> side in pixels. The plain names are what AppxManifest.xml points
## at; the ".scale-200" and ".targetsize-N" files are sharper versions Windows picks by itself
## (taskbar, Start menu, high-density screens) through resources.pri, which build-msix.ps1 makes.
const SQUARES := {
	"StoreLogo.png": 50,
	"StoreLogo.scale-200.png": 100,
	"Square44x44Logo.png": 44,
	"Square44x44Logo.scale-200.png": 88,
	"Square150x150Logo.png": 150,
	"Square150x150Logo.scale-200.png": 300,
}
const TARGET_SIZES := [16, 24, 32, 48, 256]
## Wide tiles: the square icon centred on a clear background.
const WIDES := {
	"Wide310x150Logo.png": Vector2i(310, 150),
	"Wide310x150Logo.scale-200.png": Vector2i(620, 300),
}


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		printerr("usage: godot --headless --script make_tiles.gd -- <icon.png> <output folder>")
		quit(2)
		return
	var icon := Image.load_from_file(args[0])
	if icon == null or icon.is_empty():
		printerr("cannot read ", args[0])
		quit(1)
		return
	icon.convert(Image.FORMAT_RGBA8)
	icon.fix_alpha_edges()   # no dark fringe round the rounded corners when shrunk
	var out: String = args[1]
	DirAccess.make_dir_recursive_absolute(out)

	var made := 0
	for file: String in SQUARES:
		made += _save(_square(icon, SQUARES[file]), out.path_join(file))
	for side: int in TARGET_SIZES:
		var small := _square(icon, side)
		made += _save(small, out.path_join("Square44x44Logo.targetsize-%d.png" % side))
		made += _save(small, out.path_join("Square44x44Logo.targetsize-%d_altform-unplated.png" % side))
	for file: String in WIDES:
		var size: Vector2i = WIDES[file]
		var wide := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		var art := _square(icon, size.y)
		wide.blit_rect(art, Rect2i(0, 0, size.y, size.y), Vector2i((size.x - size.y) / 2, 0))
		made += _save(wide, out.path_join(file))
	print("made %d tile pictures in %s" % [made, out])
	quit(0)


func _square(icon: Image, side: int) -> Image:
	var img := icon.duplicate() as Image
	img.resize(side, side, Image.INTERPOLATE_LANCZOS)
	return img


func _save(img: Image, path: String) -> int:
	var err := img.save_png(path)
	if err != OK:
		printerr("cannot write ", path, " (error ", err, ")")
		return 0
	return 1
