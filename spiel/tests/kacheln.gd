extends SceneTree
## Pictures of every tool panel. -- OUT SAVE
func _init() -> void: play.call_deferred()
func play() -> void:
	var A := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	root.add_child(preload("res://tests/nur_test.gd").new()); var m = current_scene; m.sim.restore(A[1]); m.redraw_all(); m.cam.position = m.pos_i(m.sim.start); m.ui.set_speed(0)
	for t in ["homes", "shops", "work", "roads", "transit", "energy", "waters", "care", "green", "gifts", "terrain", "tree"]:
		m.ui.choose(t); for i in 5: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/k-%s.png" % [A[0], t])
	quit()
