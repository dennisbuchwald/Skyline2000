extends SceneTree
## Plays a small town with a finished package: Godot --main-pack "Skyline 2000.pck" --script werkzeuge/probe_paket.gd -- x|PICTURE.png
func _init() -> void: go.call_deferred()
func go() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn")
	for i in 10: await process_frame
	var m = current_scene; var ui = m.ui; m.autosave = false; ui.open_menu("start"); await process_frame
	m.new_city("easy", load("res://karten.gd").make("river", 11, .4, .5, .5, 128), {"title": "Probe", "disasters": false, "all_unlocked": true, "rich": true}); ui.leave_menu(); var s = m.sim
	var at := func(x, y): return s.get_script().at(x, y)
	for k in 5: s.apply(s.plan("road", at.call(50, 50 + k * 6), at.call(74, 50 + k * 6), {})); s.apply(s.plan("road", at.call(50 + k * 6, 50), at.call(50 + k * 6, 74), {}))
	for a in 4: for b in 4: s.apply(s.plan("zone", at.call(51 + a * 6, 51 + b * 6), at.call(55 + a * 6, 55 + b * 6), {"zone": [1, 1, 2, 3][(a + b) % 4]}))
	s.apply(s.plan("gas", at.call(77, 57), at.call(77, 57), {})); m.redraw_all(); ui.set_speed(3)
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 40000 and s.residents() < 300: await process_frame
	ui.refresh(); var people: int = s.residents()
	if out.ends_with(".png"): await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out)
	print("PROBE ", "ok" if people > 50 and not ResourceLoader.exists("res://tests/test_sim.gd") else "bad", " version ", ui.VERSION, " people ", people); quit()
