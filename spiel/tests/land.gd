extends SceneTree
## Pictures of the terrain and of every kind of new map: Godot --path spiel --script res://tests/land.gd -- OUTDIR
var m; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(n: String) -> void: await frames(4); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(6); m = current_scene; m.ui.guide_off = true; m.ui.set_speed(0)
	m.ui.root.hide(); await shot("l-alt"); m.cam.position = Vector2(0, 3700); m.cam.zoom = Vector2.ONE * .1; await shot("l-alt-weit"); m.ui.root.show()
	for k in MapMaker.KINDS:
		var t := Time.get_ticks_msec(); var map := MapMaker.make(k, 77); var t2 := Time.get_ticks_msec(); m.new_city("easy", map); print(k, " make ", t2 - t, " ms, load ", Time.get_ticks_msec() - t2, " ms, wet ", map.wet.count(1) / 164, " %, slope ", m.sim.slope.count(1) / 164, " %, top ", m.earth.high)
		m.ui.root.hide(); await shot("l-" + k + "-nah"); m.cam.position = Vector2(0, 3700); m.cam.zoom = Vector2.ONE * .1; await shot("l-" + k); m.ui.root.show()
	m.ui.found(); await shot("l-neu"); quit()
