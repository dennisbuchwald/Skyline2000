extends SceneTree
## Pictures of a motorway: Godot --path spiel --script res://tests/autobahn.gd -- OUTDIR
var m; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(n: String) -> void: await frames(3); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func put(tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> void:
	var p: Dictionary = m.sim.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt)
	if not m.sim.apply(p): print("FAIL not built: ", tool, " ", [a, b, c, d], " ", p.msg)
func look(a: float, b: float, z: float) -> void: m.cam.position = m.pos(a, b); m.cam.zoom = Vector2.ONE * z; m._spawn(); m.redraw_all(); await frames(40)
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.ui.set_speed(0); m.ui.guide_off = true; seed(3)
	m.new_city("easy", MapMaker.make("plain", 5, .6, .5, .5)); var s: Sim = m.sim; s.money = 900000; s.all_unlocked = true; s.disasters = false; var a := 50; var b := 50
	put("level", a - 6, b - 6, a + 30, b + 30)
	for k in 5: put("road", a, b + k * 6, a + 24, b + k * 6)
	for k in 4: put("road", a + k * 8, b, a + k * 8, b + 24)
	put("rail", a + 20, b - 4, a + 20, b + 28); put("gas", a + 3, b + 3); put("gas", a + 3, b + 9)
	put("highway", a - 6, b + 14, a + 28, b + 14); put("highway", a + 12, b - 6, a + 12, b + 28); put("highway", a + 28, b + 14, a + 28, 127)
	put("ramp", a + 7, b + 13); put("ramp", a + 9, b + 16); put("ramp", a + 11, b + 7); put("ramp", a + 14, b + 5); put("ramp", a + 17, b + 13); put("ramp", a + 15, b + 16)
	for r in 4:
		for c in 3: put("zone", a + 1 + c * 8, b + 1 + r * 6, a + 7 + c * 8, b + 5 + r * 6, {"zone": [2, 6, 4][c] if r % 2 else [2, 2, 6][c]})
	for i in 25 * 48:
		s.tick()
		if i % 300 == 0: await frames(1)
	print("residents ", s.residents(), " links ", s.way_links, " most traffic ", Array(s.way_traffic).max(), " / ", Array(s.traffic).max())
	m.ui.set_speed(1); await look(a + 12, b + 14, .62); await shot("a-stadt"); await look(a + 11, b + 14, 1.3); await shot("a-nah"); print("racers ", m.racers.size())
	await look(a + 28, b + 24, .8); await shot("a-kurve"); m.ui.show_view("traffic"); await shot("a-verkehr"); m.ui.show_view("")
	await look(a + 12, b + 14, .45); var n := 0; var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 2000: await process_frame; n += 1
	print("fps ", n / 2)
	m.new_city("easy", MapMaker.make("mountains", 11, .8, .5, .3)); s = m.sim; s.money = 900000; s.all_unlocked = true
	put("highway", 30, 60, 100, 60); put("highway", 64, 30, 64, 100); await look(64, 60, .5); await shot("a-berge")
	m.ui.choose("roads"); await shot("a-menue"); m.tool = "highway"; m.plan = s.plan("highway", Sim.at(70, 70), Sim.at(80, 80)); m.top.queue_redraw(); await look(72, 74, .9); await shot("a-vorschau")
	quit()
