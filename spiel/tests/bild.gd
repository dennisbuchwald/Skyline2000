extends SceneTree
## Same views in both sets of pictures, with frame time and memory: -- OUT SAVE
var m
func _init() -> void: run.call_deferred()
func snap(out: String) -> void:
	for i in 14: await process_frame
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var t := Time.get_ticks_usec(); for i in 60: await process_frame
	var cpu := RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()); var gpu := RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
	print(out.get_file(), "  frame %.1f ms, cpu %.1f, gpu %.1f, video memory %d MB" % [(Time.get_ticks_usec() - t) / 60000.0, cpu, gpu, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) >> 20])
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out)
func run() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false; var s: Sim = m.sim; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.guide_off = true; s.restore(a[1]); m.redraw_all(); m.ui.set_speed(1); var at_: Vector2 = m.pos_i(s.start if s.zone.count(1) == 0 else s.zone.find(1))
	for set_ in [true, false]:
		var t := Time.get_ticks_msec(); m.ui.set_art(set_); await process_frame; print("switch ", set_, " ", Time.get_ticks_msec() - t, " ms")
		for z in [1.0, .5, .2]:
			m.cam.zoom = Vector2(z, z); m.cam.position = at_
			await snap("%s/%s-%d.png" % [a[0], "neu" if set_ else "alt", int(z * 10)])
	quit()
