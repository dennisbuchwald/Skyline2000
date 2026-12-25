extends SceneTree
## Pictures of the second round of wishes: ... --script res://tests/runde.gd -- OUTDIR
var m; var out: String; var s: Sim; var a: int; var b: int; var bad := 0
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func shot(n: String) -> void: await frames(4); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func put(t: String, x: int, y: int, u: int, v: int, o := {}) -> void:
	var p := s.plan(t, Sim.at(a + x, b + y), Sim.at(a + u, b + v), o)
	if not s.apply(p): print("not built ", t, " ", p.msg)
func key(k: Key, down := true, sh := false) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = down; e.shift_pressed = sh; Input.parse_input_event(e); await frames(2)
func tap(k: Key, sh := false) -> void: await key(k, true, sh); await key(k, false, sh)
func mouse(i: int, down = null, button := 1, sh := false) -> void:
	var p: Vector2 = ((m.pos_i(i) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2) * root.content_scale_factor; var e
	if down == null: e = InputEventMouseMotion.new()
	else: e = InputEventMouseButton.new(); e.button_index = button; e.pressed = down
	e.shift_pressed = sh; e.device = 77; e.position = p; e.global_position = p; Input.parse_input_event(e); await frames(2)
func click(i: int, button := 1, sh := false) -> void: await mouse(i, null, button, sh); await mouse(i, true, button, sh); await mouse(i, false, button, sh)
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; root.mouse_passthrough = true; root.unfocusable = true; change_scene_to_file("res://main.tscn"); await frames(8); root.add_child(preload("res://tests/nur_test.gd").new()); m = current_scene; var ui = m.ui; ui.guide_off = true
	m.new_city("easy", MapMaker.make("plain", 5, .2, .2, .4)); s = m.sim; s.money = 500000; s.disasters = false; s.all_unlocked = true; a = s.start / Sim.N; b = s.start % Sim.N; ui.set_speed(0)
	put("grid", -14, -14, 14, 14, {"gap": 6}); put("gas", -18, -10, -18, -10); put("road", -16, -14, -14, -14); put("line", -16, -10, -15, -10); m.redraw_all(); m.cam.zoom = Vector2.ONE * .7; m.cam.position = m.pos_i(Sim.at(a, b)); await frames(3)
	# keyboard
	var p0: Vector2 = m.cam.position; await key(KEY_D); await frames(20); await key(KEY_D, false); check("D moves right", m.cam.position.x > p0.x + 20, m.cam.position - p0); p0 = m.cam.position; await key(KEY_W); await frames(20); await key(KEY_W, false); check("W moves up", m.cam.position.y < p0.y - 20)
	var z0: float = m.cam.zoom.x; await key(KEY_E); await frames(20); await key(KEY_E, false); check("E zooms in", m.cam.zoom.x > z0, m.cam.zoom.x); await key(KEY_Q); await frames(20); await key(KEY_Q, false); m.cam.zoom = Vector2.ONE * .7; m.cam.position = m.pos_i(Sim.at(a, b))
	await tap(KEY_H); check("H opens homes", ui.current == "homes" and m.opt.zone == 1, [ui.current, m.opt]); await shot("r-menue"); check("menu has a background", ui.sub.size.x > 150 and ui.sub.size.y > 80, ui.sub.size); await tap(KEY_TAB); check("Tab takes the next one", m.opt.zone == 7, m.opt); await tap(KEY_G); check("shops start light", m.opt.zone == 3, m.opt); await tap(KEY_H); check("the last choice is kept", m.opt.zone == 7, m.opt); ui.next_choice(-1)
	await tap(KEY_1, true); await tap(KEY_2, true); check("shift 2 shows power", m.view == "power", m.view); await tap(KEY_1, true); await tap(KEY_2); check("2 is speed", m.speed == 2); ui.set_speed(0)
	# shift
	var c := Sim.at(a + 3, b + 3); await mouse(c, null, 1, true); await shot("r-block"); check("block preview", m.plan.cells.size() > 30 and m.plan.has("block"), m.plan.cells.size()); await click(c, 1, true); check("shift fills", s.zone[Sim.at(a + 1, b + 6)] == 1); m.set_tool("road"); await click(Sim.at(a + 14, b + 14)); await click(Sim.at(a + 20, b + 14), 1, true); await click(Sim.at(a + 20, b + 9), 1, true); check("shift goes on", Sim.is_road(s.tile[Sim.at(a + 18, b + 14)]) and Sim.is_road(s.tile[Sim.at(a + 20, b + 11)]))
	# letting go
	await click(Sim.at(a, b), 2); check("right click drops the tool", m.tool == "look"); await click(c); check("selected", m.picked == c and ui.open == "info"); await click(c); check("second click lets go", m.picked < 0 and ui.open == ""); await click(c); await tap(KEY_ESCAPE); check("Esc lets go", m.picked < 0 and ui.open == ""); await click(c); await tap(KEY_R); check("a tool lets go", m.picked < 0 and ui.open == ""); await tap(KEY_ESCAPE)
	for x in 4:
		for y in 4: if [x, y] != [2, 2]: put("zone", -13 + x * 7, -13 + y * 7, -8 + x * 7, -8 + y * 7, {"zone": [2, 4, 2, 6][(x + y) % 4]})
	for i in 25 * 24: s.tick()
	m.redraw_all(); ui.refresh(); await shot("r-stadt"); check("drops show", m.dry.size() > 3, m.dry.size()); var home := -1
	for i in Sim.N * Sim.N: if s.anchor[i] == i and s.stage[i] and s.kind(i) == 0 and s.state[i] == Sim.OK: home = i
	m.select(home); await shot("r-haus"); ui.toggle("city"); await shot("r-stadtpanel"); ui.toggle("keys"); await shot("r-tasten"); ui.toggle("keys")
	# opinions
	var spot := Sim.at(a + 3, b - 4); s.apply(s.plan("doze", spot - Sim.N - 1, spot + Sim.N + 1)); m._redraw_changed(); m.cam.position = m.pos_i(spot); m.cam.zoom = Vector2.ONE * .62; await create_timer(2.6).timeout
	ui.choose("care"); m.set_tool("hospital"); ui.sub.hide(); await mouse(spot); check("faces before building", m.plan.has("mood") and m.plan.mood.size() > 10, m.plan.mood.size() if m.plan.has("mood") else [m.plan.get("msg"), spot]); await shot("r-radius"); await click(spot); check("wave starts", m.waves.size() == 1); await mouse(Sim.at(a + 24, b)); m.plan = {}; m.top.queue_redraw(); await create_timer(.4).timeout; await shot("r-welle"); await create_timer(.4).timeout; await shot("r-smileys"); await create_timer(3.0).timeout; check("wave ends", m.waves.is_empty())
	s.apply(s.plan("doze", spot, spot)); m.set_tool("gas"); ui.sub.hide(); s.apply(s.plan("doze", spot - 2 * Sim.N - 2, spot + 2 * Sim.N + 2)); m._redraw_changed(); await mouse(spot); print(m.plan.msg); await shot("r-boese"); ui.let_go()
	# neighbour
	put("road", 14, 0, 100, 0) if a + 100 < 128 else put("road", 14, 0, 127 - a, 0); m.redraw_all(); m.cam.position = m.pos_i(Sim.at(124, b)); await frames(3); m.set_tool("road"); await mouse(Sim.at(124, b + 3), null); await mouse(Sim.at(124, b + 3), true); await mouse(Sim.at(127, b + 3), null); await mouse(Sim.at(127, b + 3), false); check("offer opens", ui.founding != null); await shot("r-angebot")
	var bs: Array = ui.founding.find_children("*", "Button", true, false) if ui.founding else []
	if bs: bs[0].pressed.emit(); await frames(3)
	check("treaty signed", s.treaties.size() == 1 and ui.founding == null); ui.let_go(); await shot("r-schild"); ui.toggle("towns"); await shot("r-nachbarn"); ui.toggle("budget"); await shot("r-haushalt"); ui.let_go()
	# hill
	m.new_city("easy", MapMaker.make("mountain" if "mountain" in MapMaker.KINDS else MapMaker.KINDS.keys()[0], 4, .8, .2, .2)); s = m.sim; s.money = 90000; var best := -1; var most := 0
	for q in range(20, 100):
		for w in range(20, 100):
			var p := s.plan("road", Sim.at(q, w), Sim.at(q + 8, w + 5)); if not p.msg and p.has("corners") and p.corners.size() > most and p.corners.size() < 60: most = p.corners.size(); best = Sim.at(q, w)
	if best >= 0: m.cam.position = m.pos_i(best + 5 * Sim.N + 2); m.cam.zoom = Vector2.ONE * 1.1; m.set_tool("road"); m.plan = s.plan("road", best, best + 8 * Sim.N + 5); m.top.queue_redraw(); await shot("r-hang1"); s.apply(m.plan); m.plan = {}; m._redraw_changed(); ui.let_go(); await shot("r-hang2")
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
