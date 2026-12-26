extends SceneTree
## Pictures for the README: a running model city with the interface. -- OUT
var m; var s: Sim; var bad := {}
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func put(t: String, a: int, b: int, c: int, d: int, o := {}) -> bool:
	var p := s.plan(t, Sim.at(a, b), Sim.at(c, d), o); var ok := s.apply(p)
	if not ok: bad[t + ": " + str(p.get("msg", ""))] = bad.get(t + ": " + str(p.get("msg", "")), 0) + 1
	return ok
func dry(a: int, b: int, w: int) -> int:
	var n := 0
	for x in w: for y in w: var i := Sim.at(a + x, b + y); n += int(i >= 0 and not s.wet[i])
	return n
func fill(a: int, b: int, k: int, g: int, r: RandomNumberGenerator) -> void:
	put("doze", a, b, a + 5, b + 5); put("zone", a, b, a + 5, b + 5, {"zone": Sim.zone_for(k, g)})
	var free := {}
	for x in 6: for y in 6: free[Vector2i(x, y)] = true
	var top: int = [1, 3, 4][g] if k == 0 else 3 if k == 1 else 4
	for size in range(3, 0, -1):
		if size == 3 and (top < 4 or g < 2) or size == 2 and top < 2: continue
		for x in range(0, 7 - size): for y in range(0, 7 - size):
			var ok := true
			for u in size: for v in size: ok = ok and free.has(Vector2i(x + u, y + v))
			if not ok or size == 3 and (x % 3 or y % 3 or r.randf() < .3) or size == 2 and r.randf() < .12 or size == 1 and r.randf() < (.2 if g == 0 else .4): continue
			s._put(Sim.at(a + x, b + y), 4 if size == 3 else size if size == 1 else 3 if g == 2 or r.randf() < .3 else 2, Sim.OK)
			for u in size: for v in size: free.erase(Vector2i(x + u, y + v))
	for c in free:
		s.zone[Sim.at(a + c.x, b + c.y)] = 0
		put("tree" if g == 0 or r.randf() < .5 else "park", a + c.x, b + c.y, a + c.x, b + c.y)
func neat() -> void: ## a model city has no ruins and no rubbish
	for i in Sim.N * Sim.N: if s.anchor[i] == i and s.stage[i] and s.state[i] != Sim.OK: s._put(i, s.stage[i], Sim.OK)
	s.trash.fill(0); s.litter = 0; s.bare.clear()
func some(t: String, q: Array) -> bool: ## first place in the block where it fits
	for x in 6: for y in 6:
		var i := Sim.at(q[0] + x, q[1] + y)
		if not s.plan(t, i, i).get("msg", ""): return s.apply(s.plan(t, i, i))
	return false
func play() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); root.add_child(preload("res://tests/nur_test.gd").new()); m = current_scene; m.autosave = false; m.ui.set_speed(0)
	m.new_city("easy", MapMaker.make("river", 11, .0, .45, .55, 128)); s = m.sim; s.money = 9999999; s.disasters = false; s.all_unlocked = true; m.ui.guide_off = true
	var r := RandomNumberGenerator.new(); r.seed = 4; var c := Vector2(9, 8); var special := {Vector2i(8, 9): "stadium", Vector2i(10, 7): "bigpark", Vector2i(7, 6): "bigpark", Vector2i(9, 10): "museum", Vector2i(6, 8): "museum", Vector2i(11, 9): "hospital", Vector2i(10, 10): "zoo", Vector2i(8, 5): "college"}
	var blocks := []
	for x in range(3, 16): for y in range(2, 16):
		var a := x * 7 + 1; var b := y * 7 + 1; var d := Vector2(x, y).distance_to(c)
		if a > 118 or b > 118 or d > 5.6: continue
		if dry(a - 1, b - 1, 8) == 64: blocks.append([a, b, d, Vector2i(x, y)])
	for q in blocks:
		var t := "avenue" if q[2] < 2.6 else "road"
		put(t, q[0] - 1, q[1] - 1, q[0] + 6, q[1] - 1); put(t, q[0] - 1, q[1] + 6, q[0] + 6, q[1] + 6); put(t, q[0] - 1, q[1] - 1, q[0] - 1, q[1] + 6); put(t, q[0] + 6, q[1] - 1, q[0] + 6, q[1] + 6)
	for y in [6, 8, 10, 12]: put("road", 28, y * 7, 98, y * 7)
	var marks := {Vector2i(10, 8): "eiffel", Vector2i(8, 7): "kolosseum", Vector2i(9, 9): "sagrada", Vector2i(10, 9): "brandenburg", Vector2i(11, 8): "arena", Vector2i(8, 8): "eye", Vector2i(9, 6): "elphi", Vector2i(10, 6): "fernsehturm", Vector2i(7, 8): "neuschwanstein", Vector2i(9, 7): "bigben", Vector2i(11, 10): "atomium"}
	for q in blocks:
		if marks.has(q[3]):
			fill(q[0], q[1], 0, 1 if q[2] < 3.7 else 0, r); var w: int = Sim.THINGS[marks[q[3]]].size; put("doze", q[0] + 6 - w, q[1], q[0] + 5, q[1] + w - 1)
			for x in w: for y in w: s.zone[Sim.at(q[0] + 6 - w + x, q[1] + y)] = 0
			put(marks[q[3]], q[0] + 6 - w + w / 2, q[1] + w / 2, q[0] + 6 - w + w / 2, q[1] + w / 2); continue
		if special.has(q[3]):
			put("doze", q[0], q[1], q[0] + 5, q[1] + 5); var ok := put(special[q[3]], q[0] + 1, q[1] + 1, q[0] + 1, q[1] + 1); if ok: put("tree", q[0], q[1], q[0] + 5, q[1] + 5); continue
		var g := 2 if q[2] < 2.1 else 1 if q[2] < 3.7 else 0; fill(q[0], q[1], (1 if g and r.randf() < .3 else 0) if g < 2 else 3 if r.randf() < .7 else 0, g, r)
	var rim: Array = blocks.filter(func(q): return q[2] > 4.6 and not marks.has(q[3]) and not special.has(q[3])); print("rim ", rim.size())
	rim.sort_custom(func(p, q): return p[0] - p[1] > q[0] - q[1])
	for n in 14:
		var q: Array = rim[n]; put("doze", q[0], q[1], q[0] + 5, q[1] + 5)
		if n < 2: print(some("fusion", q))
		elif n < 5:
			for x in 3: for y in 3: put("tower", q[0] + x * 2, q[1] + y * 2, q[0] + x * 2, q[1] + y * 2)
		else: print(some(["dump", "dump", "police", "fire", "hospital", "school", "school", "police", "fire"][n - 5], q))
	s.money = 84000; s.title = "Neu-Heilbronn"; m.playing = true
	for i in 24 * 6: s.tick()
	print(blocks.size(), " ", bad, " ", s.residents(), " ", s.date() if s.has_method("date") else ""); m.ui.set_speed(1); m.ui.refresh(); m.redraw_all(); m.ui.heard = s.feed[0]; m.ui.bubbles.clear(); m.ui._bubbles()
	m.ui.praise([]); neat(); m.use_art(true); var L = m.light; L.weather = "klar"; L._weather_left = 9999; L.clock = .5; L.jump(); m.redraw_all(); await frames(240) # noon, clear, streets filled
	m.ui.root.hide(); m.top.hide(); L.clock = .5; m.cam.zoom = Vector2.ONE * .5; m.cam.position = m.pos(63, 57) + Vector2(-230, 100); await frames(60); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/d-menue.png"); print("menu ", Time.get_ticks_msec()); m.ui.root.show(); m.top.show()
	m.ui.choose("look"); m.cam.zoom = Vector2.ONE * .5; m.cam.position = m.pos(63, 57) + Vector2(330, 60); await frames(80); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/d-stadt.png")
	m.ui.toggle("marks", true); await frames(30); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/d-wahrzeichen.png"); m.ui.toggle("marks")
	# faces before building: a free block in the middle
	var home: Array = blocks.filter(func(q): return q[2] > 1.0 and q[2] < 3.0 and not marks.has(q[3]) and not special.has(q[3]))[1]
	put("doze", home[0], home[1], home[0] + 5, home[1] + 5); put("park", home[0], home[1], home[0] + 5, home[1] + 5); m.redraw_all(); neat(); m.ui.choose("care"); m.set_tool("school"); m.cam.zoom = Vector2.ONE * .72; m.cam.position = m.pos(home[0] + 2, home[1] + 2); await frames(30)
	var at := Sim.at(home[0] + 2, home[1] + 2); var e := InputEventMouseMotion.new(); e.device = 77; e.position = ((m.pos_i(at) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2) * root.content_scale_factor; e.global_position = e.position; Input.parse_input_event(e); await frames(12)
	print(m.plan.get("msg", ""), " ", m.plan.mood.size() if m.plan.has("mood") else -1); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/d-smileys.png")
	print("faces ", Time.get_ticks_msec()); m.shelf = "user://readme"; m.ui.let_go(); m.ui.save_city(); await create_timer(1.0).timeout; m.ui.open_menu(); await create_timer(6.0).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/d-start.png"); quit()
