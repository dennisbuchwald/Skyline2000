extends SceneTree
## A model city for the start menu. -- OUT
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
	var want: Array = [[1], [2, 2, 2, 3, 2], [4, 3, 3, 4, 2]][g]
	for size in range(4, 0, -1):
		if not want.has(size): continue
		for x in range(0, 7 - size): for y in range(0, 7 - size):
			var ok := true
			for u in size: for v in size: ok = ok and free.has(Vector2i(x + u, y + v))
			if not ok or size == 4 and r.randf() < .08 or size == 3 and r.randf() < (.1 if g == 2 else .75): continue
			if g == 0 and r.randf() < .22: continue
			s._put(Sim.at(a + x, b + y), size, Sim.OK)
			for u in size: for v in size: free.erase(Vector2i(x + u, y + v))
	for c in free:
		s.zone[Sim.at(a + c.x, b + c.y)] = 0
		if g == 0 or r.randf() < .5: put("tree", a + c.x, b + c.y, a + c.x, b + c.y)
		else: put("park", a + c.x, b + c.y, a + c.x, b + c.y)
func play() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; m.ui.set_speed(0)
	m.new_city("easy", MapMaker.make("river", 11, .0, .45, .55, 128)); s = m.sim; s.money = 9999999; s.disasters = false; s.all_unlocked = true; m.ui.guide_off = true
	var r := RandomNumberGenerator.new(); r.seed = 4; var c := Vector2(9, 8); var special := {Vector2i(8, 9): "stadium", Vector2i(10, 7): "bigpark", Vector2i(7, 6): "bigpark", Vector2i(9, 10): "museum", Vector2i(6, 8): "school", Vector2i(11, 9): "hospital", Vector2i(10, 10): "zoo", Vector2i(8, 5): "college"}
	var blocks := []
	for x in range(3, 16): for y in range(2, 16):
		var a := x * 7 + 1; var b := y * 7 + 1; var d := Vector2(x, y).distance_to(c)
		if a > 118 or b > 118 or d > 5.6: continue
		if dry(a - 1, b - 1, 8) == 64: blocks.append([a, b, d, Vector2i(x, y)])
	for q in blocks:
		var t := "avenue" if q[2] < 2.6 else "road"
		put(t, q[0] - 1, q[1] - 1, q[0] + 6, q[1] - 1); put(t, q[0] - 1, q[1] + 6, q[0] + 6, q[1] + 6); put(t, q[0] - 1, q[1] - 1, q[0] - 1, q[1] + 6); put(t, q[0] + 6, q[1] - 1, q[0] + 6, q[1] + 6)
	for y in [6, 8, 10, 12]: put("road", 28, y * 7, 98, y * 7)
	for q in blocks:
		if special.has(q[3]):
			put("doze", q[0], q[1], q[0] + 5, q[1] + 5); var ok := put(special[q[3]], q[0] + 1, q[1] + 1, q[0] + 1, q[1] + 1); if ok: put("tree", q[0], q[1], q[0] + 5, q[1] + 5); continue
		var g := 2 if q[2] < 2.1 else 1 if q[2] < 3.7 else 0; fill(q[0], q[1], [0, 1, 0, 1, 0][r.randi() % 5] if g < 2 else int(r.randf() < .75), g, r)
	for i in s.powered.size(): s.powered[i] = 1; s.watered[i] = 1; if Sim.is_road(s.tile[i]): s.traffic[i] = r.randi_range(0, 90)
	print(blocks.size(), " ", bad); m.ui.choose("look"); m.ui.root.hide(); m.ui.set_process(false); m.top.hide()
	for q in [["muster", .42, 63, 56], ["muster2", .55, 66, 57]]:
		m.cam.zoom = Vector2.ONE * q[1]; m.cam.position = m.pos(q[2], q[3]); m.redraw_all(); await frames(70); root.get_texture().get_image().save_png("%s/%s.png" % [out, q[0]])
	quit()
