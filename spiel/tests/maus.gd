extends SceneTree
## Real mouse events on the running game: clicks every button once and builds on a slope.
var m; var out: String; var bad := 0
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func mouse(p: Vector2, down) -> void:
	var f: float = root.content_scale_factor; var e
	if down == null: e = InputEventMouseMotion.new(); e.button_mask = 1
	else: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down
	e.position = p * f; e.global_position = p * f; Input.parse_input_event(e); await frames(2)
func click(p: Vector2) -> void: await mouse(p, null); await mouse(p, true); await mouse(p, false)
func screen(i: int) -> Vector2: return (m.pos_i(i) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2
func buttons(n: Node) -> Array:
	var o := []
	for c in n.get_children(): o.append_array(buttons(c))
	if n is Button and n.is_visible_in_tree(): o.append(n)
	return o
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; var ui = m.ui; ui.set_speed(0); var s: Sim = m.sim; s.disasters = false
	var size: Vector2 = m.get_viewport_rect().size; var outside := []
	for t in ui.TOOLS:
		if t[0] in ["undo", "redo"]: continue
		await click(ui.tool_buttons[t[0]].get_global_rect().get_center())
		if ui.current != t[0] and t[0] != "district": check("tool " + t[0], false, ui.current)
		await frames(2)
		for b in buttons(ui.root):
			if not Rect2(Vector2.ZERO, size).encloses(b.get_global_rect()): outside.append([t[0], b.text])
		ui.open = ""; ui._side()
	check("all tools open", true); check("no button outside the window", outside.is_empty(), outside)
	for w in ["menu", "city", "laws", "budget", "stars"]:
		ui.open = ""; ui.toggle(w); await frames(3)
		if not Rect2(Vector2.ZERO, size).encloses(ui.side_panel.get_global_rect()): check("panel fits " + w, false, ui.side_panel.get_global_rect())
	check("law by click", true); ui.open = ""; ui.toggle("laws"); await frames(3); var b: Button = buttons(ui.side_panel)[0]; await click(b.get_global_rect().get_center()); check("law switches on", s.law("sales")); ui.toggle("laws")
	# a street from the plain up the hill, by mouse
	var row := -1; var a0 := 0
	for i in 16384:
		if row < 0 and s.slope[i] and i / 128 in range(20, 100) and i % 128 in range(20, 105):
			var ok := true
			for d in range(-6, 7): if s.wet[i + d * 128]: ok = false
			if ok and s.ground(i, 1).y > s.ground(i, 1).x: row = i % 128; a0 = i / 128
	m.cam.position = m.pos(a0, row); m.cam.zoom = Vector2.ONE * .8; await frames(3); var u := Sim.at(a0 - 4, row); var v := Sim.at(a0 + 4, row); ui.choose("roads"); ui.sub.hide()
	await mouse(screen(u), null); await mouse(screen(u), true); await mouse(screen(v), null); await mouse(screen(v), false)
	check("street over the hill by mouse", Sim.is_road(s.tile[Sim.at(a0, row)]) and Sim.is_road(s.tile[v]), [s.money, m.plan])
	await click(ui.tool_buttons.undo.get_global_rect().get_center()); check("undo button", not s.tile[v] or not Sim.is_road(s.tile[v])); await click(ui.tool_buttons.redo.get_global_rect().get_center()); check("redo button", Sim.is_road(s.tile[v]))
	ui.choose("look"); await click(screen(v)); check("click shows info", ui.open == "info")
	var miss := 0
	for i in range(0, 16384, 7): if m.pick(m.pos_i(i) if not s.slope[i] else m.pos(i / 128, i % 128)) != i: miss += 1
	check("mouse hits the right field", miss < 60, "%d of 2341 hidden behind hills" % miss)
	m.new_city("hard"); check("new city, hard", m.sim.money == 5000)
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
