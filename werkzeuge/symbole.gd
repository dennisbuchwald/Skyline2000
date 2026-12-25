extends SceneTree
## Turns the SVG icons into PNG: Godot --headless --script symbole.gd -- FROM TO
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for f in DirAccess.get_files_at(a[0]):
		if f.get_extension() != "svg": continue
		var i := Image.new(); var e := i.load_svg_from_string(FileAccess.get_file_as_string(a[0] + "/" + f), 4.0); i.resize(200, 200, Image.INTERPOLATE_LANCZOS)
		if e: print(f, " ", e)
		i.fix_alpha_edges(); i.save_png(a[1] + "/" + f.get_basename() + ".png")
	quit()
