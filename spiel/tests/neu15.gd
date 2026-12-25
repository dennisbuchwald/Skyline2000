extends "res://tests/neu13b.gd"
## Light, seasons and streets in a grown city: -- OUT SAVE WHAT [ALT]
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; print("load ", s.restore(a[1])); var v := "-neu" if m.fine else "-alt"
	m.use_art(a.size() < 4); v = "-neu" if m.fine else "-alt"
	s.disasters = false; m.redraw_all(); m.ui.set_speed(1); m.light.weather = "klar"; m.light._weather_left = 999; m.light.clock = .5; var L = m.light
	if s.goals_dirty or s.flow.dirty: s.flow.build(s)
	var best := -1; var most := -1
	for i in Sim.N * Sim.N:
		if s.anchor[i] != i or not s.stage[i]: continue
		var c := 0
		for x in range(-6, 7): for y in range(-6, 7): var j := Sim.at(i / Sim.N + x, i % Sim.N + y); if j >= 0 and s.anchor[j] >= 0: c += s.stage[s.anchor[j]]
		if c > most: most = c; best = i
	var mid: Vector2 = m.pos_i(best); s.day = 25 * 6; L.jump(); m.cam.position = mid; await frames(40)
	match a[2]:
		"tag": await shot("t1" + v, mid, .55); await shot("t2" + v, mid, 1.1); await shot("t3" + v, mid + Vector2(500, 200), 1.6)
		"nacht":
			L.clock = .89; await shot("n1" + v, mid, .55); L.clock = .90; await shot("n2" + v, mid, 1.2); L.clock = .80; await shot("n3" + v, mid, .8)
		"jahr":
			for q in [[.5, "winter"], [3.8, "fruehling"], [9.9, "herbst"]]: s.day = int(q[0] * 25); L.jump(); await shot("j-" + q[1] + v, mid, .8)
		"tempo":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			for z in [.12, .25, .4, .7, 1.2]:
				m.cam.position = mid; m.cam.zoom = Vector2.ONE * z; await frames(90); var t := Time.get_ticks_usec(); await frames(120); print("zoom ", z, " fps ", 120e6 / (Time.get_ticks_usec() - t), " cars ", m.street.cars.size(), " folk ", m.street.folk.size(), " process ms ", Performance.get_monitor(Performance.TIME_PROCESS) * 1000)
	var T = m.street; print("cars ", T.cars.size(), " want ", T._want, " cells ", T._cells.size(), " folk ", T.folk.size(), " / ", T._want_folk, " live ", m.live_used.size(), " routes ", s.flow.routes.size(), " roads ", Array(s.links).count(0), " lens ", m.lens())
	print("ALL PASSED"); quit()
