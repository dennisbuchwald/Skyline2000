extends SceneTree
## Pictures of the three densities, the zone pattern and the drag frame. -- OUT
var m; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(n: String) -> void: m.top.queue_redraw(); await frames(4); root.get_texture().get_image().save_png(out + "/" + n + ".png")
func put(s: Sim, t: String, a: int, b: int, c: int, d: int, o := {}) -> void:
	var p := s.plan(t, Sim.at(a, b), Sim.at(c, d), o); if not s.apply(p): print("not placed ", t, " ", p.msg)
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; m.ui.set_speed(0)
	m.new_city("easy", MapMaker.make("plain", 5, .0, .0, .1, 128)); var s: Sim = m.sim; s.money = 9999999; s.disasters = false; s.all_unlocked = true; m.ui.guide_off = true
	put(s, "grid", 40, 40, 82, 61, {"gap": 6})
	for x in 6: for y in 3:
		var k: int = [0, 1, 0, 1, 2, 0][x]; put(s, "zone", 41 + x * 7, 41 + y * 7, 46 + x * 7, 46 + y * 7, {"zone": Sim.zone_for(k, y)})
	m.ui.choose("homes"); m.redraw_all(); m.cam.position = m.pos(61, 51); m.cam.zoom = Vector2.ONE * .5; await shot("d-zonen")
	for g in 3: s.apply(s.plan("zone", Sim.at(41, 41 + g * 7), Sim.at(41, 41 + g * 7), {"zone": 1}))
	# fill the blocks by hand with what may stand there
	for x in 6: for y in 3:
		var a := 41 + x * 7; var b := 41 + y * 7; var k: int = [0, 1, 0, 1, 2, 0][x]
		var plan_: Array = [[[1, 6]], [[1, 2], [2, 2], [3, 2]], [[1, 1], [2, 1], [3, 1], [4, 1]]][y]
		if y == 0:
			for u in 6: for v in 6: if (u + v * 3) % 7: s._put(Sim.at(a + u, b + v), 1, Sim.OK)
		elif y == 1:
			for u in 3: for v in 3: s._put(Sim.at(a + u * 2, b + v * 2), 2 + (u + v) % 2, Sim.OK) if u + v > 1 else [0, 1, 2, 3].map(func(q): s._put(Sim.at(a + u * 2 + q / 2, b + v * 2 + q % 2), 1, Sim.OK))
		else:
			for u in 2: for v in 2: if u + v != 1: s._put(Sim.at(a + u * 3, b + v * 3), 4, Sim.OK)
			for q in [[0, 3], [3, 0]]:
				s._put(Sim.at(a + q[0], b + q[1]), 3, Sim.OK)
				for e in [[2, 0], [2, 1], [2, 2], [0, 2], [1, 2]]: s._put(Sim.at(a + q[0] + e[0], b + q[1] + e[1]), 1, Sim.OK)
	for i in s.powered.size(): s.powered[i] = 1; s.watered[i] = 1
	m.ui.choose("look"); m.redraw_all(); await shot("d-stadt"); m.cam.zoom = Vector2.ONE * .9; m.cam.position = m.pos(50, 58); await shot("d-skyline"); m.cam.position = m.pos(50, 50); await shot("d-altstadt"); m.cam.position = m.pos(55, 44); await shot("d-dorf")
	m.ui.choose("homes"); m.cam.position = m.pos(90, 50); await frames(3); var w: Vector2 = m.get_viewport_rect().size / 2; m.drag_from = m._aim(w); m._replan(w + Vector2(170, 40)); await shot("d-ziehen")
	m.ui.choose("roads"); m.drag_from = m._aim(w); m._replan(w + Vector2(170, 60)); await shot("d-strasse"); quit()
