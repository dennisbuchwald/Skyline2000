extends SceneTree
## Pictures of a saved city without buttons: -- SAVE OUT_PREFIX [x y zoom clock] ...
func _init() -> void: play.call_deferred()
func play() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; m.ui.set_speed(0); m.load_city({"path": a[0]}); m.ui.guide_off = true; m.sim.day = 25 * 54; m.ui.settings.night = true; m.light.weather = "klar"; m.light._weather_left = 9999; m.ui.root.hide(); m.ui.set_process(false)
	for n in (a.size() - 2) / 4:
		var x := float(a[2 + n * 4]); var y := float(a[3 + n * 4]); m.cam.zoom = Vector2.ONE * float(a[4 + n * 4]); m.cam.position = m.pos(x, y); m.light.clock = float(a[5 + n * 4]); m.light.jump(); m.redraw_all()
		for i in 40: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s%d.jpg" % [a[1], n], .9)
	quit()
