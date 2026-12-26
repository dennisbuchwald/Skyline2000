extends SceneTree
## Where light homes stand in a saved city, close and from afar. -- OUT SAVE
var m
func _init() -> void: run.call_deferred()
func run() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false; var s: Sim = m.sim; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.hide(); m.ui.guide_off = true; s.restore(a[1]); m.redraw_all(); m.ui.set_speed(0)
	var N := Sim.N; var best := -1; var top := -1
	for x in range(8, N - 8, 3): for y in range(8, N - 8, 3):
		var n := 0; for u in range(-6, 7): for v in range(-6, 7): var j := Sim.at(x + u, y + v); if s.zone[j] == 1 and s.anchor[j] >= 0: n += 1
		if n > top: top = n; best = Sim.at(x, y)
	print("light homes near ", best / N, ",", best % N, " ", top)
	for z in [1.0, .5, .25]:
		m.cam.zoom = Vector2(z, z); m.cam.position = m.pos_i(best); for i in 20: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/l-%d.png" % [a[0], int(z * 100)])
	quit()
