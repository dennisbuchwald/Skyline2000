extends SceneTree
## Longest frames in the running game, by what happens. -- SAVE SPEED
func _init() -> void: play.call_deferred()
func play() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.playing = true; m.sim.restore(a[0]); m.redraw_all(); m.ui.fresh(); m.cam.position = m.pos_i(m.sim.start); m.ui.set_speed(int(a[1])); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if a.size() < 3 else DisplayServer.VSYNC_DISABLED); print("cells ", Sim.N, " people ", m.sim.residents())
	for i in 60: await process_frame
	for z in [.15, .4, 1.0]:
		m.cam.zoom = Vector2.ONE * z / m.ui_scale; m.move(Vector2.ZERO); for i in 40: await process_frame
		var all := []; var cpu := []; var by := {}; var began := Time.get_ticks_msec(); var last := Time.get_ticks_usec(); var d: int = m.sim.day
		while Time.get_ticks_msec() - began < 7000:
			await process_frame; var t := Time.get_ticks_usec(); var e := (t - last) / 1000.0; last = t; all.append(e); cpu.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000)
			if m.sim.day != d: d = m.sim.day; var k: int = (d - 1) % 25; by[k] = maxf(by.get(k, 0), e)
		all.sort(); cpu.sort(); print("cpu median ", snappedf(cpu[cpu.size() / 2], .1), " p99 ", snappedf(cpu[int(cpu.size() * .99)], .1), " worst ", snappedf(cpu[-1], .1), " | ")
		print("zoom ", z, " fps ", int(all.size() / 7.0), " median ", snappedf(all[all.size() / 2], .1), " p99 ", snappedf(all[int(all.size() * .99)], .1), " worst ", snappedf(all[-1], .1), " by day ", by.keys().map(func(k): return [k, int(by[k])]).filter(func(q): return q[1] > 20))
	quit()
