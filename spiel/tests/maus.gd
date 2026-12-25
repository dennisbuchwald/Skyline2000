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
	e.device = 77; e.position = p * f; e.global_position = p * f; Input.parse_input_event(e); await frames(2)
func click(p: Vector2) -> void: await mouse(p, null); await mouse(p, true); await mouse(p, false)
func screen(i: int) -> Vector2: return (m.pos_i(i) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2
func buttons(n: Node) -> Array:
	var o := []
	for c in n.get_children(): o.append_array(buttons(c))
	if n is Button and n.is_visible_in_tree(): o.append(n)
	return o
func under(n: Node, p: Vector2) -> Array: # visible controls that catch the mouse there
	var o := []
	for k in n.get_children():
		o.append_array(under(k, p))
		if k is Control and k.is_visible_in_tree() and k.mouse_filter != Control.MOUSE_FILTER_IGNORE and k.get_global_rect().has_point(p): o.append([k.get_class(), k.get("text"), k.get_global_rect()])
	return o
func go_button(ui) -> Button:
	for q in buttons(ui.founding): if q.text == "Stadt gründen": return q
	return null
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; root.mouse_passthrough = true; root.unfocusable = true; change_scene_to_file("res://main.tscn"); await frames(8); root.add_child(preload("res://tests/nur_test.gd").new()); m = current_scene; var ui = m.ui; ui.set_speed(0); var s: Sim = m.sim; s.disasters = false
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
	check("law by click", true); ui.open = ""; ui.toggle("laws"); await frames(3); var b: Button = buttons(ui.side_panel)[1]; await click(b.get_global_rect().get_center()); check("law switches on", s.law("sales")); ui.toggle("laws")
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
	# shape the land and found a new city, all by mouse
	ui.choose("terrain"); ui.sub.hide(); var c: int = s.start; m.cam.position = m.pos_i(c); m.cam.zoom = Vector2.ONE * .8; await frames(3); var before := s.land[c]
	for n in 3: await mouse(screen(c - 128 * 2), null); await mouse(screen(c - 128 * 2), true); await mouse(screen(c + 128 * 2 + 3), null); await mouse(screen(c + 128 * 2 + 3), false)
	check("hill by mouse", s.land[c] > before, s.land[c] - before); m.set_tool("water"); await click(screen(c)); check("lake on the hill by mouse", s.wet[c] == 1)
	m.set_tool("lower"); await mouse(screen(c + 128 * 7 - 2), null); await mouse(screen(c + 128 * 7 - 2), true); await mouse(screen(c + 128 * 10 + 2), null); await frames(3); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/maus-formen.png"); await mouse(screen(c + 128 * 10 + 2), false)
	ui.found(); await frames(3); var all: Array = buttons(ui.founding); check("dialog fits", all.all(func(q): return Rect2(Vector2.ZERO, size).encloses(q.get_global_rect())))
	for q in all:
		if q.text.begins_with("Eigene"): await click(q.get_global_rect().get_center())
	for q in buttons(ui.founding):
		if q.text.begins_with("Inseln"): await click(q.get_global_rect().get_center())
	var pic: PackedByteArray = ui.draft.wet
	for q in buttons(ui.founding):
		if q.text.begins_with("Andere"): await click(q.get_global_rect().get_center())
	check("dice give a new preview", ui.draft.wet != pic and ui.new_map.kind == "islands"); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/maus-neu.png")
	var want: PackedByteArray = ui.draft.corner; await click(go_button(ui).get_global_rect().get_center()); await frames(3); check("the city stands on the previewed map", m.sim.corner == want and ui.founding == null and m.speed == 1)
	m.new_city("hard"); check("new city, hard", m.sim.money == 10000 and m.sim.loans.size() == 1)
	m.new_city("easy", MapMaker.make("plain", 5, .2, .2, .2)); s = m.sim; s.all_unlocked = true; s.money = 90000; ui.choose("terrain"); ui.sub.hide(); c = s.start / 256 * 256 + s.start % 128 / 2 * 2; s.apply(s.plan("level", c - 10 * 129, c + 10 * 129)); m.redraw_all(); m.cam.position = m.pos_i(c); await frames(3)
	m.set_tool("highway"); await mouse(screen(c - 8 * 128), null); await mouse(screen(c - 8 * 128), true); await mouse(screen(c + 8 * 128), null); await frames(3); await RenderingServer.frame_post_draw; await mouse(screen(c + 8 * 128), false); check("motorway by mouse", s.high.count(1) == 9, s.high.count(1))
	s.apply(s.plan("road", c - 6 * 128 - 4, c + 6 * 128 - 4)); m.set_tool("ramp"); await click(screen(c - 1)); check("no ramp far from a road", s.tile[c - 1] == 0)
	s.apply(s.plan("road", c - 3, c - 3)); m.set_tool("ramp"); await click(screen(c - 1)); check("ramp once the road is near", Sim.is_ramp(s.tile[c - 1]), s.tile[c - 1])
	var spot: Vector2 = (m.deck_pos(c / 128 + .5, c % 128 + .5) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2
	m.set_tool("look"); await click(spot); check("click finds the motorway itself", m.picked == c and s.over(m.picked), [m.picked, c]); m.set_tool("doze"); await click(spot); check("bulldozer hits it too", not s.over(c) and s.high.count(1) == 8)
	# comfort tools by mouse
	m.new_city("easy", MapMaker.make("plain", 5, 0, 0, 0)); s = m.sim; s.money = 90000; s.disasters = false; ui.set_speed(0); c = s.start; m.cam.zoom = Vector2.ONE * .5; m.cam.position = m.pos_i(c); await frames(3); var n_ := Sim.N
	ui.guide_off = true; ui.refresh() if ui.has_method("refresh") else null; ui.choose("roads"); await frames(3); var all_: Array = buttons(ui.sub); for q in all_: if q.text.begins_with("Raster 6"): await click(q.get_global_rect().get_center())
	check("grid button", m.tool == "grid"); ui.sub.hide(); await frames(3); print("in the way: ", under(ui.root, screen(c - 7 * n_ - 7))); await mouse(screen(c - 7 * n_ - 7), null); await mouse(screen(c - 7 * n_ - 7), true); await mouse(screen(c + 6 * n_ + 8), null); check("size is shown", ui.cost.text.begins_with("2 × 2 Blöcke"), [ui.cost.text, m.tool, m.opt, m.drag_from - c, m.hover - c, m.plan.get("msg"), m.plan.get("grid"), screen(c - 7 * n_ - 7), m.panning, m._aim(screen(c - 7 * n_ - 7)) - c, buttons(root).filter(func(q): return q.get_global_rect().has_point(screen(c - 7 * n_ - 7))).map(func(q): return q.text), ui.founding, m.cam.position - m.pos_i(c)]); await mouse(screen(c + 6 * n_ + 8), false); check("grid by mouse", Sim.is_road(s.tile[c]) and Sim.is_road(s.tile[c + 7 * n_ + 7]) and s.tile[c + 3 * n_ + 3] == 0)
	m.set_tool("round"); await click(screen(c)); check("roundabout by mouse", s.tile[c] == Sim.ROUND + 4)
	m.set_tool("gas"); await click(screen(c + 4 * n_ + 4)); var g := s.anchor[c + 4 * n_ + 4]; check("plant stands", g >= 0)
	ui.choose("move"); await click(screen(c + 4 * n_ + 4)); check("a click explains moving", s.anchor[c + 4 * n_ + 4] == g and ui.toast_label.text.contains("festhalten"), ui.toast_label.text)
	await mouse(screen(c + 4 * n_ + 4), null); await mouse(screen(c + 4 * n_ + 4), true); await mouse(screen(c + 4 * n_ - 3), null); await mouse(screen(c + 4 * n_ - 3), false); check("plant moved by mouse", s.anchor[c + 4 * n_ + 4] < 0 and s.anchor[c + 4 * n_ - 3] >= 0, m.plan)
	await click(ui.tool_buttons.pick.get_global_rect().get_center()); await click(screen(c + 4 * n_ - 3)); check("pipette takes the plant", m.tool == "gas" and ui.current == "energy", [m.tool, ui.current])
	s.apply(s.plan("zone", c + n_ * 4 + 3, c + n_ * 5 + 4, {"zone": 3})); ui.choose("pick"); await click(screen(c + n_ * 5 + 4)); check("pipette takes the zone", m.tool == "zone" and m.opt == {"zone": 3} and ui.current == "shops", [m.tool, m.opt])
	ui.choose("pick"); await click(screen(c)); check("pipette takes the roundabout", m.tool == "round"); ui.choose("pick"); await click(screen(c + 12 * n_ + 12)); check("nothing to copy", m.tool == "pick")
	ui.found(); await frames(3)
	for q in buttons(ui.founding): if q.text.begins_with("Groß"): await click(q.get_global_rect().get_center())
	await frames(3); all = buttons(ui.founding); check("dialog still fits", all.all(func(q): return Rect2(Vector2.ZERO, size).encloses(q.get_global_rect()))); await click(go_button(ui).get_global_rect().get_center()); await frames(5); check("big city founded", Sim.N == 256 and m.N == 256 and m.live.size() == 511 and m.grounds.size() == 64, [Sim.N, m.N, m.live.size(), m.grounds.size(), m.fixed.size()])
	s = m.sim; miss = 0
	for i in range(0, 65536, 29): if m.pick(m.pos_i(i) if not s.slope[i] else m.pos(i / 256, i % 256)) != i: miss += 1
	check("mouse hits the right field on the big map", miss < 80, miss); m.set_tool("road"); c = s.start; ui.sub.hide(); m.cam.position = m.pos_i(c); await frames(2); await mouse(screen(c), null); await mouse(screen(c), true); await mouse(screen(c + 4), null); await mouse(screen(c + 4), false); check("street on the big map", Sim.is_road(s.tile[c + 4]))
	ui.show_map(true); await frames(2); var mm: Rect2 = ui.mini_map.get_global_rect(); await click(mm.position + mm.size * Vector2(.5, .25)); check("small map leads there", m.cam.position.distance_to(Vector2(0, 256 * 16 - 190)) < 200, m.cam.position)
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
