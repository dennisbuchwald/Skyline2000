extends "res://tests/neu13b.gd"
func play() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; s.restore(a[1]); s.disasters = false; m.redraw_all(); m.ui.set_speed(1); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); if s.flow.dirty or s.goals_dirty: s.flow.build(s)
	for q in [0, 1]:
		m.ui.set_speed(q); m._spawn(); m.cam.position = m.pos_i(s.start)
		for z in [.12, .25, .4, .7, 1.2]: m.cam.zoom = Vector2.ONE * z; await frames(30); var t := Time.get_ticks_usec(); await frames(80); print("speed ", q, " zoom ", z, " fps ", int(80e6 / (Time.get_ticks_usec() - t)))
	print("ALL PASSED"); quit()
