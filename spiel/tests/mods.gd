extends SceneTree
## Pictures and frame rate of the comfort tools and the big map: ... --script res://tests/mods.gd -- OUTDIR
var m; var out: String; var s: Sim; var a: int; var b: int
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(n: String) -> void: await create_timer(.5).timeout; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func put(t: String, x: int, y: int, u: int, v: int, o := {}) -> void:
	var p := s.plan(t, Sim.at(a + x, b + y), Sim.at(a + u, b + v), o)
	if not s.apply(p): print("not built ", t, " ", p.msg)
func town() -> void:
	s = m.sim; s.money = 500000; s.disasters = false; s.all_unlocked = true; a = s.start / Sim.N; b = s.start % Sim.N
	put("grid", -14, -14, 14, 14, {"gap": 6}); put("coal", -18, -10, -18, -10); put("road", -16, -14, -14, -14); put("line", -16, -10, -15, -10)
	for x in 4:
		for y in 4: put("zone", -13 + x * 7, -13 + y * 7, -8 + x * 7, -8 + y * 7, {"zone": [2, 3, 2, 5][(x + y) % 4]})
	put("round", 0, 0, 0, 0); put("round", -7, 7, -7, 7)
	for i in 25 * 60: s.tick()
func fps(n: String) -> void:
	await frames(20); var t := Time.get_ticks_usec(); var worst := 0
	for i in 120: var u := Time.get_ticks_usec(); m.move(Vector2(6, 3)); await process_frame; worst = maxi(worst, Time.get_ticks_usec() - u)
	print("%s: %d fps, worst frame %.1f ms" % [n, 120e6 / (Time.get_ticks_usec() - t), worst / 1000.0])
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.ui.guide_off = true; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	m.new_city("easy", MapMaker.make("plain", 5, .2, .2, .4)); town(); m.redraw_all(); m.cam.position = m.pos_i(Sim.at(a, b)); m.cam.zoom = Vector2.ONE * 1.5; m._spawn(); m.ui.set_speed(1); await create_timer(3).timeout; await shot("m-kreisel")
	m.ui.set_speed(0); m.cam.zoom = Vector2.ONE * .7; m.ui.choose("roads"); m.set_tool("grid", {"gap": 6}); m.plan = s.plan("grid", Sim.at(a - 14, b + 14), Sim.at(a + 8, b + 28), {"gap": 6}); m.top.queue_redraw(); m.ui.sub.hide(); m.cam.position = m.pos_i(Sim.at(a - 3, b + 21)); m.ui.show_cost(Vector2(700, 600), m.plan); await shot("m-raster"); m.ui.cost.hide()
	m.set_tool("move"); m.plan = s.plan("move", Sim.at(a - 18, b - 10), Sim.at(a - 22, b - 5)); m.cam.position = m.pos_i(Sim.at(a - 19, b - 7)); m.top.queue_redraw(); await shot("m-verschieben"); m.set_tool("look"); m.ui.choose("tree"); m.set_tool("tree", {"row": 2}); m.plan = s.plan("tree", Sim.at(a - 14, b + 16), Sim.at(a + 14, b + 16), {"row": 2}); m.cam.position = m.pos_i(Sim.at(a, b + 16)); m.top.queue_redraw(); await shot("m-reihe"); m.cam.position = m.pos_i(Sim.at(a, b))
	m.plan = {}; m.ui.choose("roads"); m.ui.pipette(Sim.at(a + 7, b)); await shot("m-pipette"); m.ui.choose("look"); m.ui.toggle("city"); await shot("m-leben"); m.ui.toggle("city"); m.ui.set_speed(2); await fps("small city")
	m.ui.new_map.size = 256; m.ui.found(); await shot("m-neu"); m.ui.close_founding()
	m.new_city("easy", MapMaker.make("plain", 11, .3, .3, .5, 256)); town(); m.redraw_all(); m.cam.position = Vector2(0, 256 * 32); m.cam.zoom = Vector2.ONE * .05; m.ui.set_speed(0); await shot("m-gross"); m.cam.position = m.pos_i(Sim.at(a, b)); m.cam.zoom = Vector2.ONE * .55; m.ui.set_speed(2); await fps("big city"); m.cam.zoom = Vector2.ONE * .1; await fps("big city, far out"); await shot("m-weit"); quit()
