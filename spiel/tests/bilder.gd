extends SceneTree
## Frame time of a running city. -- SAVE
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; print(m.sim.restore(OS.get_cmdline_user_args()[0])); m.redraw_all(); m.cam.position = m.pos_i(m.sim.start); m.ui.set_speed(2); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for i in 60: await process_frame
	var t := Time.get_ticks_usec(); var worst := 0; var last := t
	while Time.get_ticks_usec() - t < 8000000: await process_frame; var n := Time.get_ticks_usec(); worst = maxi(worst, n - last); last = n; set_meta("n", get_meta("n", 0) + 1)
	print("%d frames per second, worst %d ms" % [get_meta("n") / 8, worst / 1000]); quit()
