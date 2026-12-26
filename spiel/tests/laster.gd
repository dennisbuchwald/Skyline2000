extends "res://tests/neu13b.gd"
## Long cars at a crossing, birds, a balloon and all new towers: -- OUT SAVE [alt]
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.hide(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; s.restore(a[1]); m.use_art(a.size() < 3); s.disasters = false; m.ui.settings.night = false; m.ui.settings.seasons = false; m.ui.settings.weather = false; var v := "-alt" if a.size() > 2 else ""
	s.repair(); var towers := [357, 155, 340, 342, 157, 361, 339, 363, 343, 353, 360, 335, 341, 355, 183, 332, 362, 187, 364, 356]; var spots := []
	# towers take the places of houses with the same size
	var o3 := Vector2(-99, 0); for i in Sim.N * Sim.N: if s.anchor[i] == i and s.stage[i] and s.zone[i] and s.side(i) == 3: o3 = Vector2(i / Sim.N, i % Sim.N); break
	for i in Sim.N * Sim.N:
		if s.anchor[i] == i and s.stage[i] and s.zone[i]:
			for t in towers.duplicate():
				if m.art["b%d" % t].s == s.side(i) and (o3.x < 0 or Vector2(i / Sim.N, i % Sim.N).distance_to(o3) < 22): s.tile[i] = t; towers.erase(t); spots.append(i); break
	print("PASS not placed ", towers)
	m.redraw_all(); m.ui.set_speed(1); m.light.clock = .5; m.light.jump(); var T = m.street; if s.goals_dirty or s.flow.dirty: s.flow.build(s)
	await shot("l-tuerme" + v, m.pos_i(spots[spots.size() / 2]) + Vector2(0, -120), .75)
	var c0 := -1; for i in Sim.N * Sim.N: if s.tile[i] == Sim.ROAD and T._arms(i) == 4 and s.traffic[i] > 40 and s.links[Sim.step(i, 0)] == 3 and s.links[Sim.step(i, 2)] == 12: c0 = i; break
	m.cam.position = m.pos_i(c0); m.cam.zoom = Vector2.ONE * 1.8; await frames(60); T.cars.clear(); T._on.clear()
	for d in 4:
		for x in 2:
			var i := c0; for e in 2: i = Sim.step(i, d ^ 1)
			var q = T.Car.new(); q.p = PackedInt32Array([i, Sim.step(i, d), c0, Sim.step(c0, d), Sim.step(Sim.step(c0, d), d)]); T.dress(q, "van" if x else "car"); q.id = ["lk%d" % (d % 3), "c5"][x]; q.len = .6 if not x else .35; q.top = 1.0; q.f = .7 - x * .7 + .05; q.a = 1.0; T._aim(q); q.o = .15; T.cars.append(q); T._on.get_or_add(q.p[0] * 4 + q.d, []).append(q)
	print("t ", Time.get_ticks_msec()); for n in 4: await frames(30); root.get_texture().get_image().save_png("%s/l-kreuz%d%s.png" % [out, n, v])
	var r: Rect2 = m.seen(); m.air.balloons = []; for k in 3: m.air.balloons.append({"p": m.cam.position + Vector2(-200 + 190 * k, -30 + 90 * (k % 2)), "v": Vector2(26, 0), "t": k * 2.0, "n": k})
	m.air.birds = [{"p": m.cam.position + Vector2(-60, 60), "v": Vector2(100, 5), "n": 7, "t": 0.0}, {"p": m.cam.position + Vector2(260, -120), "v": Vector2(-100, 5), "n": 5, "t": 3.0}]
	await frames(12); root.get_texture().get_image().save_png("%s/l-luft%s.png" % [out, v]); print("ALL PASSED"); quit()
