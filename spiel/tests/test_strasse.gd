extends SceneTree
## Cars and people keep to their streets, their distance and their pavements: [-- SAVE]
var bad := 0
func check(n: String, ok: bool, more = "") -> void:
	print("PASS " if ok else "FAIL ", n, " ", more); if not ok: bad += 1
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 6: await process_frame
	var m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.founding = null; m.playing = true; var s: Sim; var a := OS.get_cmdline_user_args()
	if a and FileAccess.file_exists(a[0]): s = m.sim; s.restore(a[0])
	else:
		m.new_city("easy", MapMaker.make("plain", 5, .2, .2, .4)); s = m.sim; s.money = 9000000; s.disasters = false; s.all_unlocked = true; var x := s.start / Sim.N; var y := s.start % Sim.N
		var put := func(k: String, u: int, v: int, w: int, z: int, o := {}) -> void: s.apply(s.plan(k, Sim.at(x + u, y + v), Sim.at(x + w, y + z), o))
		put.call("grid", -14, -14, 14, 14, {"gap": 6}); put.call("coal", -18, -10, -18, -10); put.call("road", -16, -14, -14, -14); put.call("line", -16, -10, -15, -10)
		for u in 4: for v in 4: put.call("zone", -13 + u * 7, -13 + v * 7, -8 + u * 7, -8 + v * 7, {"zone": [2, 3, 2, 5][(u + v) % 4]})
		put.call("round", 0, 0, 0, 0); put.call("round", -7, 7, -7, 7); put.call("main", -14, 7, -9, 7); put.call("avenue", 7, -14, 7, 0)
		for i in 25 * 50: s.tick()
	s.disasters = false; m.redraw_all(); s.flow.build(s); m.ui.set_speed(0); m.cam.zoom = Vector2.ONE * .55; var best: int = s.start; var most := -1
	for i in range(0, Sim.N * Sim.N, 7):
		var c := 0; for u in range(-9, 10, 2): for v in range(-9, 10, 2): var j := Sim.at(i / Sim.N + u, i % Sim.N + v); if j >= 0 and Sim.is_road(s.tile[j]): c += 1 + s.traffic[j]
		if c > most: most = c; best = i
	m.cam.position = m.pos_i(best); var T: Traffic = m.street; var r: Rect2 = m.seen().grow(60); m.light.night = 0.0
	var hits := 0; var pairs := 0; var off := 0; var walks := 0; var moved := 0.0; var stuck := 0; var jumps := 0; var ms := 0; var last := {}; var gone := 0; var turn := 0
	for f in 1500:
		m.live_used = {}; var t := Time.get_ticks_usec(); T.step(.033, r, false); ms += Time.get_ticks_usec() - t
		if f < 120: continue
		var by := {}
		for q in T.cars:
			moved += q.v
			if q.wait > 12: stuck += 1
			if last.has(q) and last[q][0].distance_to(q.at) > 14: jumps += 1
			if last.has(q) and absi(posmod(q.head - last[q][1] + 8, 16) - 8) > 3:
				turn += 1
				if turn < 9: print("turn ", q.id, " ", last[q][1], " -> ", q.head, " d ", q.d, " e ", q.e, " f ", q.f, " tile ", s.tile[q.p[q.j]], " p ", q.p.slice(maxi(0, q.j - 2), q.j + 3))
			last[q] = [q.at, q.head]; by.get_or_add(q.p[q.j], []).append(q)
		if f % 5 == 0:
			for i in by:
				for x in by[i].size(): for y in x: var p = by[i][x]; var q = by[i][y]; pairs += 1; if p.at.distance_to(q.at) < 9 and p.a > .9 and q.a > .9 and p.id[0] != "b" and q.id[0] != "b": hits += 1
			for q in T.folk:
				if q.k < 2 or q.k >= q.way.size() - 1: continue
				walks += 1; var i := Sim.at(int(q.p.x), int(q.p.y)); if not T._is_walk(i): off += 1; continue
				var u := absf(q.p.x - int(q.p.x) - .5); var v := absf(q.p.y - int(q.p.y) - .5); if maxf(u, v) < .36: off += 1
	check("streets are busy", T.cars.size() > 25, T.cars.size()); check("people walk", T.folk.size() > 10, [T.folk.size(), T._want_folk])
	check("cars keep their distance", hits < maxi(6, pairs / 60), "%d of %d" % [hits, pairs]); check("nobody jumps", jumps == 0, jumps); check("no sudden turns", turn < 10, turn)
	check("traffic flows", moved / 1380 / maxi(T.cars.size(), 1) > .3, moved / 1380 / maxi(T.cars.size(), 1)); check("few are stuck", stuck < 1380 * T.cars.size() / 50, stuck)
	check("people stay on the pavement", off < maxi(3, walks / 50), "%d of %d" % [off, walks]); print("ms per frame ", ms / 1500000.0 , " cars ", T.cars.size(), " folk ", T.folk.size())
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit(bad)
