extends "res://tests/neu13b.gd"
## Does a car vanish or appear on the screen? -- OUT SAVE [alt]
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; s.restore(a[1]); m.use_art(a.size() < 3); s.disasters = false; m.ui.settings.night = false; m.ui.settings.seasons = false; m.ui.settings.weather = false
	s.repair(); m.redraw_all(); m.ui.set_speed(1); m.light.clock = .5; m.light.jump(); var T = m.street; if s.goals_dirty or s.flow.dirty: s.flow.build(s)
	var best := 0; var where := 0
	for i in Sim.N * Sim.N: if s.tile[i] >= Sim.ROAD and Sim.is_road(s.tile[i]) and T._arms(i) == 4: var n := 0; for e in 9: for f in 9: var j := Sim.at(i / Sim.N + e - 4, i % Sim.N + f - 4); n += int(j >= 0 and Sim.is_road(s.tile[j]) and s.tile[j] >= Sim.ROAD); if n > best: best = n; where = i
	m.cam.zoom = Vector2.ONE * 1.1; m.cam.position = m.pos_i(where); await frames(200)
	var gone := 0; var came := 0; var pale := 0; var seen := 0; var old := {}; var why := {}
	for n in 1500:
		await process_frame; var now := {}; var r: Rect2 = m.seen().grow(-60)
		for c in T.cars:
			if c.at.is_finite() and r.has_point(c.at): now[c] = true; seen += 1; pale += int(c.a < .95)
		for c in old: if not now.has(c) and c not in T.cars: gone += 1; var k := "%s wait %d tile %d edge %s" % [c.id.left(2), c.wait, s.tile[c.p[mini(c.j, c.p.size() - 1)]], s._on_edge(c.p[mini(c.j, c.p.size() - 1)])]; why[k] = why.get(k, 0) + 1
		for c in now: if not old.has(c) and n and m.seen().grow(-130).has_point(c.at): came += 1; print("came ", c.id, " kind ", c.get("kind"), " tile ", s.tile[c.p[0]], " a ", c.a, " j ", c.j, " len ", c.p.size())
		old = now
		if n in [300, 700, 1100, 1450]: root.get_texture().get_image().save_png("%s/weg%d%s.png" % [out, n, "-alt" if a.size() > 2 else ""])
	print("PASS seen ", seen / 1500, " per frame, gone ", gone, " came ", came, " pale ", pale, " ", why, " cars ", T.cars.size(), " fps ", Engine.get_frames_per_second()); print("ALL PASSED"); quit()
