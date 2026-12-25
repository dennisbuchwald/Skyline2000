extends SceneTree
## Both sets of pictures: same names, the switch, and that the choice is remembered. -- OUT
var m; var bad := 0
func _init() -> void: run.call_deferred()
func check(n: String, ok: bool, x = "") -> void:
	print("PASS " if ok else "FAIL ", n, " ", x); if not ok: bad += 1
func frames(n: int) -> void: for i in n: await process_frame
func run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; var cfg := "user://einstellungen.cfg"
	var old := FileAccess.get_file_as_bytes(cfg) if FileAccess.file_exists(cfg) else PackedByteArray()
	check("new set at the start", m.fine and m.den == 2); var fresh: Dictionary = m.art; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.toggle("options", true); m.ui.wait = 0; await frames(6); root.get_texture().get_image().save_png(out + "/x-optionen.png")
	m.autosave = true; m.ui.set_art(false); await frames(3); check("classic", not m.fine and m.den == 1 and m.atlas.resource_path.ends_with("atlas.png"))
	check("nothing missing", m.art.keys().all(func(n): return fresh.has(n)), m.art.keys().filter(func(n): return not fresh.has(n)))
	var far: Array = m.art.keys().filter(func(n): return m.art[n].s != fresh[n].s); check("same size on the ground", far.is_empty(), far)
	m.ui.settings.fine = true; m.ui._load_settings(); check("remembered", m.ui.settings.fine == false and not m.fine)
	m.ui.set_art(true); m.ui.settings.fine = false; m.ui._load_settings(); check("and back", m.fine and m.ui.settings.fine)
	m.autosave = false
	if old.is_empty(): DirAccess.remove_absolute(cfg)
	else: FileAccess.open(cfg, FileAccess.WRITE).store_buffer(old)
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit(bad)
