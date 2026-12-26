extends SceneTree
## Newspapers of several years on screen. -- OUT SAVE
var m
func _init() -> void: run.call_deferred()
func run() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false; var s: Sim = m.sim; if m.ui.menu: m.ui.menu.hide(); m.ui.menu = null
	m.ui.guide_off = true; s.restore(a[1]); s.disasters = false; m.redraw_all(); m.ui.set_speed(0); m.jump(s.start); m.select(-1); for i in 20: await process_frame
	var n := 0
	for q in [[2003, 8], [2006, 6], [2012, 5], [2020, 3], [2026, 6], [2047, 9]]:
		s.day = ((q[0] - 2000) * 12 + q[1] - 1) * 25; s.papers = []; s.said = {}; s.feed = []; s.party = {}; s.deeds = [{"round": 1, "tree": 40}, {"tunnel": 1, "hotel": 1}, {"oneway": 1, "dump": 1}, {"line": 1, "raze": 1}, {"highway": 1, "bigpark": 1}, {"extend": 1, "burn": 1}][n]; n += 1; Life.print_paper(s); m.ui.fresh(); m.ui.toggle("paper", true)
		for i in 40: await process_frame
		await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/z%d.png" % [a[0], q[0]])
	m.ui.toggle("paper"); m.ui._answer({"key": "paper", "cell": -1}); print("opens the paper ", m.ui.open == "paper"); quit()
