extends SceneTree
## Start menu, new city, saving, loading and the panels, with pictures. -- OUT
var m; var out: String; var bad := 0
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func shot(n: String) -> void: await frames(4); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func buttons(n: Node) -> Array:
	var o := []
	for c in n.get_children(): o.append_array(buttons(c))
	if n is Button and n.is_visible_in_tree(): o.append(n)
	return o
func mouse(p: Vector2, down) -> void:
	var f: float = root.content_scale_factor; var e
	if down == null: e = InputEventMouseMotion.new()
	else: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down
	e.device = 77; e.position = p * f; e.global_position = p * f; Input.parse_input_event(e); await frames(2)
func hit(b: Control) -> void: var p := b.get_global_rect().get_center(); await mouse(p, null); await mouse(p, true); await mouse(p, false)
func by(t: String) -> Button:
	for b in buttons(m.ui.root): if b.text.begins_with(t): return b
	print("no button ", t); return null
func outside() -> Array: # controls that stick out of the window
	var r := Rect2(Vector2.ZERO, m.get_viewport_rect().size).grow(1); var o := []
	for b in buttons(m.ui.root): if not r.encloses(b.get_global_rect()): o.append([b.text, b.tooltip_text, b.get_global_rect()])
	return o
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; root.mouse_passthrough = true; root.unfocusable = true; change_scene_to_file("res://main.tscn"); await frames(8); root.add_child(preload("res://tests/nur_test.gd").new()); m = current_scene; var ui = m.ui; m.playing = false; m.shelf = "user://probe"
	DirAccess.make_dir_recursive_absolute(m.shelf)
	for f in DirAccess.get_files_at(m.shelf): DirAccess.remove_absolute(m.shelf + "/" + f)
	ui.open_menu(); await shot("m-start"); check("menu fits", outside().is_empty(), outside()); check("no city yet", m.cities().is_empty() == (by("Weiterspielen") == null))
	await hit(by("Neue Stadt")); check("new city page", ui.menu.page == "new"); await shot("m-neu"); check("page fits", outside().is_empty(), outside())
	await hit(by("Waldschlucht")); await shot("m-neu2"); check("map chosen", ui.new_map.seed == 48)
	await hit(by("Groß,")); check("big map", ui.draft.size == 256); await hit(by("Klassisch")); await hit(by("Eigene")); await shot("m-eigen"); await hit(by("Inseln")); var before: PackedByteArray = ui.draft.wet; await hit(by("Andere")); check("dice", ui.draft.wet != before and ui.new_map.kind == "islands"); check("own map fits", outside().is_empty(), outside())
	await hit(by("Silberfluss")); await hit(by("Unbegrenztes")); await hit(by("Alles")); check("switches", ui.menu.wish.rich and ui.menu.wish.all_unlocked); ui.menu.wish.title = "Teststadt"
	var want: PackedByteArray = ui.draft.corner; await hit(by("Stadt gründen")); await frames(4); var s: Sim = m.sim
	check("city founded", ui.founding == null and s.title == "Teststadt" and s.rich and s.money == Sim.RICH and s.all_unlocked and s.corner == want and m.speed == 1, [s.title, s.money, m.speed]); check("city visible", m.visible and ui.hud.visible)
	ui.set_speed(0); await shot("h-leer")
	if OS.get_cmdline_user_args().size() > 1: s.restore(OS.get_cmdline_user_args()[1]); m.redraw_all(); ui.fresh(); s.title = "Teststadt"; m.cam.position = m.pos_i(s.start); await frames(40)
	s.disasters = false; ui.set_speed(3); await frames(60); ui.set_speed(0); ui.choose("homes"); await shot("h-haus"); check("hud fits", outside().is_empty(), outside())
	for n in 6:
		await hit(ui.pull_buttons[n]); check("menu %d opens" % n, ui.pull.visible and ui.pulled == n); check("menu %d fits" % n, outside().is_empty(), outside())
		if n == 3: await shot("h-menue")
		await hit(ui.pull_buttons[n]); check("menu %d shuts" % n, not ui.pull.visible)
	for t in ui.TOOLS:
		if t[0] in ["undo", "redo"]: continue
		await hit(ui.tool_buttons[t[0]]); check("tool " + t[0], (ui.current == t[0] or not s.has(t[0])) and outside().is_empty(), [ui.current, outside()])
		if t[0] in ["energy", "roads", "district", "doze"]: await shot("h-" + t[0])
	ui.let_go()
	for k in ["voices", "paper", "city", "budget", "laws", "stars", "towns", "options", "keys"]:
		ui.open = ""; ui.toggle(k); await frames(3); check("panel " + k, outside().is_empty(), outside()); var p: Rect2 = ui.side_panel.get_global_rect(); check("panel %s height" % k, p.position.y >= 44 and p.end.y < m.get_viewport_rect().size.y - 100, p)
		if k in ["voices", "city", "budget", "stars", "options"]: await shot("p-" + k)
	ui.show_map(true); await shot("p-karte"); ui.let_go(); await frames(3); await shot("h-karte"); ui.show_map(false)
	for v in ui.view_buttons: await hit(ui.view_buttons[v]); check("view " + v, m.view == v); await hit(ui.view_buttons[v]); check("view off " + v, m.view == "")
	await hit(ui.play_button); check("play", m.speed > 0); await hit(ui.tempo_button); await hit(ui.play_button); check("pause", m.speed == 0)
	ui.show_all(false); await frames(3); check("photo", not ui.hud.visible); var mid: Vector2 = m.get_viewport_rect().size / 2; await mouse(mid, null); await mouse(mid, true); await mouse(mid, false); check("photo ends", ui.hud.visible and not ui.photo)
	m.move(Vector2(500, 200)); var eye: Vector2 = m.cam.position; var zoom: float = m.lens(); var people: int = s.residents(); s.history.append({}); ui.save_city(); s.history.clear(); await frames(6); var list: Array = m.cities(); check("saved", list.size() == 1 and list[0].title == "Teststadt" and int(list[0].people) == people and not list[0].auto, list); check("picture", FileAccess.file_exists(list[0].path.get_basename() + ".jpg"))
	ui.open_menu(); await frames(8); check("city hidden below the menu", not m.visible); check("autosave beside it", m.cities().size() == 2 or people == 0, m.cities().size()); await shot("m-start2")
	await hit(by("Neue Stadt")); ui.menu.wish.rich = false; ui.menu.wish.title = "Zweite"; await hit(by("Stadt gründen")); await frames(4); check("second city", m.sim.title == "Zweite" and m.sim.slot == "" and m.sim.money == Sim.LEVELS.easy[1]); m.sim.history.append({}); m.store(); m.sim.history.clear(); await frames(5)
	ui.open_menu("load"); await shot("m-laden"); check("load fits", outside().is_empty(), outside())
	var old: Button = null
	for b in buttons(ui.menu): if b.has_meta("city") and b.get_meta("city").title == "Teststadt" and not b.get_meta("city").auto: old = b
	await hit(old); await frames(5); check("loaded", m.sim.title == "Teststadt" and m.sim.residents() == people and ui.founding == null and m.visible, [m.sim.title, m.sim.residents()]); check("same place", m.cam.position.distance_to(eye) < 2 and absf(m.lens() - zoom) < .01, [m.cam.position, eye, m.lens(), zoom])
	ui.open_menu("options"); await shot("m-optionen"); ui.menu.go("credits"); await shot("m-mit"); m._unhandled_input(key(KEY_ESCAPE)); check("esc goes back", ui.menu.page == "start"); m._unhandled_input(key(KEY_SPACE)); check("keys rest in the menu", m.speed == 0); m._unhandled_input(key(KEY_ESCAPE)); await frames(2); check("esc returns to the city", ui.founding == null)
	for f in [Vector2i(1180, 700), Vector2i(1440, 860), Vector2i(1700, 1000), Vector2i(3360, 1769)]:
		root.size = Vector2(f) * DisplayServer.screen_get_scale(); await frames(30); var v: Vector2 = m.get_viewport_rect().size; ui.choose("energy"); ui.toggle("budget", true); await frames(4); check("window %s" % f, outside().is_empty() and v.x >= 1430 and v.y >= 850, [v, outside(), m.ui_scale]); await shot("w-%d" % f.x); ui.let_go()
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
func key(k: Key) -> InputEventKey: var e := InputEventKey.new(); e.keycode = k; e.pressed = true; return e
