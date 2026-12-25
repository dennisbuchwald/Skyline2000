extends SceneTree
## Opens the player's autosave read only, regrades nothing, and takes pictures.
func _init() -> void: play.call_deferred()
func play() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.ui.guide_off = true; print(m.sim.restore(m.AUTO)); m.redraw_all(); m.ui.set_speed(2); m.cam.zoom = Vector2.ONE * .5
	var x := Vector2.ZERO; var n := 0
	for i in Sim.N * Sim.N: if m.sim.stage[i]: x += m.pos_i(i); n += 1
	if n: m.cam.position = x / n
	await create_timer(6).timeout; m.ui.set_speed(0); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/r-alt.png"); print(m.sim.residents(), " ", m.sim.city_needs()); quit()
