extends "res://tests/neu13b.gd"
## Nothing may be missing after a new window size, a jump of the camera or another art set: -- OUT SAVE
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.hide(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; s.restore(a[1]); s.disasters = false; m.redraw_all(); m.ui.set_speed(0); m.light.clock = .5
	m.cam.zoom = Vector2.ONE; m.cam.position = m.pos_i(s.start); await frames(4); var bad := 0
	for n in 4:
		if n == 1: root.size = Vector2i(2400, 1500)
		if n == 2: root.size = Vector2i(2880, 1720)
		if n == 3: m.use_art(false); m.redraw_all()
		await frames(14); m.cam.position = m.pos_i(s.start + 12 * Sim.N - 15 + n * 5); m.move(Vector2.ZERO); await frames(3)
		var quick := root.get_texture().get_image(); print("holes left ", m._holes.size()); while m._holes: await frames(1)
		m.stale.clear(); await frames(6); m._mass = 0; for l in m.fixed + m.laid_all: l.queue_redraw()
		await frames(3); var full := root.get_texture().get_image(); var diff := 0
		for x in range(0, full.get_width(), 7): for y in range(0, full.get_height(), 7): var c := full.get_pixel(x, y); var d := quick.get_pixel(x, y); if absf(c.r - d.r) + absf(c.g - d.g) + absf(c.b - d.b) > .35: diff += 1
		print("PASS" if diff < 400 else "FAIL", " step ", n, " other pixels ", diff, " of ", full.get_width() * full.get_height() / 49); bad += 1 if diff >= 400 else 0; quick.save_png("%s/loch%d.png" % [out, n]); full.save_png("%s/voll%d.png" % [out, n])
	print("ALL PASSED" if not bad else "FAILED"); quit()
