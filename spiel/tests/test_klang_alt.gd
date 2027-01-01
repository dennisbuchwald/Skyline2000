extends SceneTree
## Reading the old sounds. Without the original only the made up archive runs: Godot --path spiel --script res://tests/test_klang_alt.gd -- OUTDIR [FOLDER_OR_ZIP_OF_THE_ORIGINAL]
var bad := 0
func _init() -> void: go.call_deferred()
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func made_up() -> PackedByteArray: # an archive in the old format with sounds of our own
	var names := []; for i in 12: names.append(str(500 + i) + ".VOC")
	var head := PackedByteArray(); head.resize(names.size() * 16); var body := PackedByteArray()
	for k in names.size():
		for i in 7: head[k * 16 + i] = names[k].unicode_at(i)
		head.encode_u32(k * 16 + 12, head.size() + body.size()); var v := PackedByteArray(); v.resize(26); v.encode_u16(20, 26); var n := 2002; v.append_array([1, n & 255, n >> 8, 0, 165, 0])
		for i in 2000: v.append(128 + int(90 * sin(i * .2)))
		v.append(0); body.append_array(v)
	return head + body
func wait(a: AlteToene) -> void:
	var t := Time.get_ticks_msec()
	while a.busy() and Time.get_ticks_msec() - t < 90000: await process_frame
func go() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty(): print("FAILED: needs an output folder"); quit(1); return
	var dir: String = args[0].path_join("alt_probe"); var deep := dir.path_join("Spiele/Maxis/Klassiker"); var out := dir.path_join("ziel"); DirAccess.make_dir_recursive_absolute(deep); var a := AlteToene.new()
	for f in DirAccess.get_files_at(out): DirAccess.remove_absolute(out.path_join(f))
	DirAccess.make_dir_recursive_absolute(dir.path_join("leer")); a.begin([dir.path_join("leer")], out, []); await wait(a); check("nothing found", a.state == "nothing", a.state)
	FileAccess.open(deep.path_join("sc2000.dat"), FileAccess.WRITE).store_buffer(made_up()); a.begin([dir.path_join("Spiele")], out, ["10001"]); await wait(a); check("found deep down, small letters", a.state == "done", a.state)
	var s := AudioStreamWAV.load_from_file(out.path_join("505.wav")); check("sound is right", s and absf(s.get_length() - 2000 / 10989.0) < .01, s.get_length() if s else 0)
	var broken := made_up(); broken.resize(900); check("cut off file is refused", not AlteToene.archive(broken).has("505.VOC")); check("nonsense is refused", AlteToene.archive("SimCity".repeat(99).to_ascii_buffer()).is_empty())
	var waves := dir.path_join("Win/SOUNDS"); DirAccess.make_dir_recursive_absolute(waves)
	for i in 12: s.save_to_wav(waves.path_join("%d.WAV" % (500 + i)))
	for f in DirAccess.get_files_at(out): DirAccess.remove_absolute(out.path_join(f))
	a.begin([dir.path_join("Win")], out, ["10001"]); await wait(a); check("Windows edition", a.state == "done" and FileAccess.file_exists(out.path_join("505.wav")), a.state)
	change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; var so: Sound = m.sound; var ui = m.ui; so.folder = out; so.cache.clear(); so.set_classic(true); so.pause = 0
	check("sounds without music are enough", so._load("klick") is AudioStreamWAV and so._load("musik_stadt") is AudioStreamOggVorbis); for i in 20: await process_frame
	check("own music steps in", so.last_song in Sound.MODERN_SONGS, so.last_song); so.set_classic(false)
	ui.open_menu("options"); for i in 4: await process_frame
	ui.old_sounds(false); for i in 20: await process_frame
	var p: Control = root.get_node("old_sounds") if root.has_node("old_sounds") else ui.root.get_node("old_sounds"); var card: Control = p.get_child(0).get_child(0); check("help fits", root.get_visible_rect().encloses(card.get_global_rect()), card.get_global_rect())
	if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(args[0].path_join("alt_hilfe.png"))
	for b in p.find_children("*", "Button", true, false): if b.text == "Schließen": b.pressed.emit()
	for i in 4: await process_frame
	check("help closes", not is_instance_valid(p) and ui.menu.visible)
	if args.size() > 1:
		for f in DirAccess.get_files_at(out): DirAccess.remove_absolute(out.path_join(f))
		var t := Time.get_ticks_msec(); a.begin([args[1]], out, Sound.CLASSIC_SONGS); await wait(a); so.folder = out; check("the original", a.state == "done" and Sound.CLASSIC_SONGS.all(so.has_song), "%s, %d files, %d s" % [a.state, DirAccess.get_files_at(out).size(), (Time.get_ticks_msec() - t) / 1000]); so.cache.clear(); so.classic = true
		check("all sounds load", Sound.CLASSIC.keys().all(func(k): return so._load(k) != null)); check("a song loads", so._load("10001") and absf(so._load("10001").get_length() - 58.6) < .5)
	print("bad ", bad); quit(1 if bad else 0)
