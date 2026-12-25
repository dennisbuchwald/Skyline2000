extends SceneTree
## After months of growing the pieces on screen must look like a freshly drawn city. -- SAVE
func _init() -> void: play.call_deferred()
func frames(n: int) -> void: for i in n: await process_frame
func shot() -> Image: await frames(3); await RenderingServer.frame_post_draw; return root.get_texture().get_image()
func play() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); await frames(8)
	var m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.hide(); m.ui.founding = null; m.playing = true; m.sim.restore(a[0]); m.redraw_all(); m.set_process_unhandled_input(false); var bad := 0; m.puff = GradientTexture2D.new(); m.puff.gradient = Gradient.new(); m.puff.gradient.colors = PackedColorArray([Color.TRANSPARENT, Color.TRANSPARENT])
	m.cam.zoom = Vector2.ONE * .3; m.cam.position = m.pos_i(m.sim.start); m.move(Vector2.ZERO)
	for round_ in 6:
		var road := -1
		for i in Sim.N * Sim.N: if m.sim.stage[i] and randf() < .02: road = i; break
		m.sim.money = 500000
		for k in ["doze", "zone", "road"]:
			var c := road + randi() % 9; m.sim.apply(m.sim.plan(k, c, mini(c + 4 * Sim.N + 4, Sim.N * Sim.N - 1) if k != "road" else c + 5, {"zone": 1 + randi() % 3}))
		m.speed = 3; await frames(150); m.speed = 0; m.street.forget(); m.racers.clear(); m.trains.clear()
		for i in 300:
			await process_frame
			if m.stale.is_empty() and m.stale_ground.is_empty() and m.more.growing.is_empty() and m.more._late.is_empty() and not m.dark_old and not m._dark_part: break
		m.time = 0; var one: Image = await shot(); m.redraw_all(); await frames(60); m.time = 0; var two: Image = await shot(); var off := 0; var where := Vector2i.ZERO
		for x in range(0, one.get_width(), 3): for y in range(0, one.get_height(), 3):
			var p := one.get_pixel(x, y); var q := two.get_pixel(x, y)
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > .12: off += 1; where = Vector2i(x, y)
		print("round ", round_, " day ", m.sim.day, " left ", m.stale.size(), " different points ", off, " ", where)
		if off > 40: bad += 1; one.save_png("res://../gleich_a%d.png" % round_); two.save_png("res://../gleich_b%d.png" % round_)
	print("ALL PASSED" if not bad else "FAILED"); quit()
