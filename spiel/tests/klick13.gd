extends SceneTree
## Real mouse on the new tools: lines, tunnel, coverage, upgrade, tasks. -- OUT SAVE
var m; var bad := 0
func check(n: String, ok: bool, info = "") -> void:
	print("PASS " if ok else "FAIL ", n, " ", info); if not ok: bad += 1
func frames(n: int) -> void: for i in n: await process_frame
func ev(p: Vector2, down) -> void:
	var f: float = root.content_scale_factor; var e
	if down == null: e = InputEventMouseMotion.new()
	else: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down
	e.position = p * f; e.global_position = p * f; Input.parse_input_event(e)
func spot(i: int) -> Vector2: return (m.pos_i(i) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2
func click(i: int) -> void: ev(spot(i), null); await frames(2); ev(spot(i), true); await frames(2); ev(spot(i), false); await frames(2)
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; var s: Sim = m.sim; s.restore(OS.get_cmdline_user_args()[1]); s.disasters = false; s.all_unlocked = true; s.money = 500000; m.redraw_all(); m.ui.set_speed(0); for i in 30: s.tick()
	s.flow.build(s); await frames(5)
	var f := s.flow; var a := -1; var b := -1 # two streets some cells apart on the free side of the screen
	for i in f.homes:
		var j := Flow.front(s, i); if a < 0: a = j
		elif b < 0 and absf(j / Sim.N - a / Sim.N) + absf(j % Sim.N - a % Sim.N) in [12.0, 13.0, 14.0, 15.0]: b = j
	m.cam.position = (m.pos_i(a) + m.pos_i(b)) / 2 + Vector2(-500, 100); m.cam.zoom = Vector2.ONE * .6; m.ui.choose("transit"); m.set_tool("lines", {"kind": "bus"}); await frames(4); check("lines are shown", m.view == "lines")
	await click(a); check("first stop", m.more.stops.size() == 1, m.more.stops); await click(b); check("second stop", m.more.stops.size() == 2, m.more.stops); await click(b); check("third click finishes", s.lines.size() == 1 and m.more.stops.is_empty(), s.lines.size()); await frames(5); m.ui.wait = 0
	for i in 60: s.tick()
	check("line has a way there and back", s.lines[0].way.size() > 8 and s.lines[0].back.size() > 8); m.ui.choose("look"); await frames(3); check("view goes away", m.view == "", m.view)
	m.ui.choose("care"); await frames(3); check("school shows who has one", m.view == "cover" and m.more.cover.count(4) + m.more.cover.count(5) + m.more.cover.count(6) + m.more.cover.count(7) > 0 and m.ui.cover_label.visible, m.ui.cover_label.text)
	m.set_tool("hospital"); await frames(2); check("text follows the tool", "Krankenhaus" in m.ui.cover_label.text or "versorgt" in m.ui.cover_label.text, m.ui.cover_label.text); var before: int = m.more.share; var red := -1
	m.set_tool("school"); await frames(2); before = m.more.share
	for i in Sim.N * Sim.N: if red < 0 and m.more.cover[i] == 5: red = i
	if red >= 0:
		var spot_ := -1
		for i in Sim.N * Sim.N: if spot_ < 0 and absf(i / Sim.N - red / Sim.N) < 9 and absf(i % Sim.N - red % Sim.N) < 9 and not s.plan("school", i, i).msg: spot_ = i
		m.cam.position = m.pos_i(spot_) + Vector2(-300, 0); await frames(3); await click(spot_); await frames(4); check("a new school turns red into green", m.more.share > before, [before, m.more.share])
	m.ui.choose("look"); await frames(2)
	for k in 5: m.ui.toggle(["voices", "paper", "city", "budget", "voices"][k], true); await frames(6)
	m.ui.toggle("voices"); m.cam.position = m.pos_i(f.homes[0]); m.cam.zoom = Vector2.ONE * .5; m._spawn(); m.ui.set_speed(3); await frames(60); var t := Time.get_ticks_usec(); var worst := 0
	for i in 420: var u := Time.get_ticks_usec(); await process_frame; worst = maxi(worst, Time.get_ticks_usec() - u)
	print("fps ", 420e6 / (Time.get_ticks_usec() - t), " worst ms ", worst / 1000.0, " cars ", s.flow.routes.size()); print("ALL PASSED" if not bad else "%d FAILED" % bad); quit()
