extends "res://tests/neu13b.gd"
## Streets and rubbish in a grown city: -- OUT SAVE [ALT]
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; var v := "-alt" if a.size() > 2 else ""; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; print("load ", s.restore(a[1])); m.ui.set_art(not v)
	s.disasters = false; s.all_unlocked = true; s.money = 500000; m.redraw_all(); m.ui.set_speed(0); var N := Sim.N
	# turn some long streets of the town into the new kinds
	var rows := []
	for x in N:
		var y := 0
		while y < N:
			var e := y
			while e < N and s.tile[Sim.at(x, e)] == Sim.ROAD: e += 1
			if e - y > 9: rows.append([Sim.at(x, y), Sim.at(x, e - 1), e - y])
			y = e + 1
	rows.sort_custom(func(p, q): return p[2] > q[2]); print("rows ", rows.size())
	for n in rows.size(): if n < 12: s.apply(s.plan(["main", "quiet"][n % 2], rows[n][0], rows[n][1]))
	var had := s.sites("dump").size(); print("dumps ", had); run(15); print("litter ", s.litter, " ", s.litter_note(), " ", s.approval)
	var at_: Vector2 = m.pos_i((rows[0][0] + rows[0][1]) / 2); await shot("m1-strassen" + v, at_, 1.4); await shot("m2-weit" + v, at_, .7)
	m.ui.choose("roads"); await shot("m3-wahl" + v, at_, 1.0); m.ui.choose("look")
	if s.litter_at >= 0: await shot("m4-saecke" + v, m.pos_i(s.litter_at), 1.6)
	m.ui.choose("waste"); await shot("m5-rot" + v, at_, .4); m.ui.choose("look")
	for k in ["dump", "burn"]:
		var best := -1; var far := INF
		for i in N * N:
			var p := s.plan(k, i, i)
			if not p.msg and not p.has("raze") and s.road_near(i, 3) >= 0 and Vector2(i / N - s.start / N, i % N - s.start % N).length() < far and s.flow.way(s, s.road_near(i, 3), Flow.front(s, s.flow.homes[5])): best = i; far = Vector2(i / N - s.start / N, i % N - s.start % N).length()
		print(k, " ", best >= 0 and s.apply(s.plan(k, best, best)))
	run(9); print("after ", s.litter, " ", s.approval, " room ", s.waste_room(), " burn ", s.sites("burn").map(func(o): return s.supply(o)), " waste routes ", s.flow.routes.filter(func(q): return q.k == "waste").size())
	m.redraw_all(); m._spawn(); m.ui.set_speed(1); await frames(30); if s.sites("burn"): var o: int = s.sites("burn")[0]; m.picked = o; m.ui.toggle("info", true); await shot("m6-ofen" + v, m.pos_i(o, 3), 1.4); m.ui.let_go()
	m.ui.choose("waste"); await shot("m7-gruen" + v, at_, .4); m.ui.choose("look"); await frames(20)
	for t in m.more.trips: if t.k == "waste": t.f = .5
	var q: Array = m.more.trips.filter(func(t): return t.k == "waste" and t.p[t.j] < N * N); print("trucks ", q.size()); if q: await shot("m8-auto" + v, m.pos_i(q[0].p[q[0].j]), 2.0)
	m.ui.toggle("budget", true); await shot("m9-geld" + v, at_, .8); print("done"); quit()
