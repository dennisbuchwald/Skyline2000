extends SceneTree
## Plays the real scene and saves screenshots: Godot --path spiel --script res://tests/shots.gd -- OUTDIR
var m; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(n: String) -> void: await frames(3); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func put(tool: String, a: int, b: int, c: int, d: int, opt := {}) -> bool:
	var p: Dictionary = m.sim.plan(tool, Sim.at(a, b), Sim.at(c, d), opt); var ok: bool = m.sim.apply(p)
	if not ok: print("not built: ", tool, " ", [a, b, c, d], " ", p.msg)
	return ok
func look(a: float, b: float, z: float) -> void: m.cam.position = m.pos(a, b); m.cam.zoom = Vector2.ONE * z; m._spawn(); m.redraw_all(); await frames(12)
func play() -> void:
	out = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.sim.rng.seed = 4; m.ui.set_speed(0); var s: Sim = m.sim
	await shot("1-start"); m.ui.choose("transit"); await shot("2-bahn"); m.ui.choose("look"); m.ui.guide_off = true
	s.money = 300000; s.all_unlocked = true; s.disasters = false; var A := 66; var B := 80
	for r in 5: put("road", A, B + r * 6, A + 36, B + r * 6)
	for c in 4: put("road" if c != 1 else "avenue", A + c * 12, B, A + c * 12, B + 24)
	put("coal", A + 3, B + 3, A + 3, B + 3); put("bigpark", A + 14, B + 8, A + 14, B + 8); put("police", A + 26, B + 8, A + 26, B + 8); put("stadium", A + 27, B + 15, A + 27, B + 15)
	put("school", A + 14, B + 14, A + 14, B + 14); put("fire", A + 26, B + 2, A + 26, B + 2); put("hospital", A + 34, B + 14, A + 34, B + 14); put("tower", A + 34, B + 2, A + 34, B + 2); put("airport", A + 20, B - 9, A + 20, B - 9); put("tower", A + 20, B + 2, A + 20, B + 2); put("bus", A + 14, B + 20, A + 14, B + 20)
	put("coal", A - 4, B + 14, A - 4, B + 14); put("road", A - 2, B + 12, A, B + 12)
	put("rail", A - 2, B + 27, A + 34, B + 27); put("station", A + 3, B + 26, A + 3, B + 26); put("road", A + 16, B + 24, A + 16, B + 30); put("station", A + 30, B + 26, A + 30, B + 26)
	var g := 0
	for h in range(30, 60): # a street straight up the hill, with homes on the slope
		if s.slope[Sim.at(h, 100)]: g += 1
	print("slope cells on the hill street ", g)
	put("road", 30, 100, A, 100); put("zone", 40, 97, A - 1, 99, {"zone": 1}); put("zone", 40, 101, A - 1, 103, {"zone": 2})
	for r in 4:
		for c in 3: put("zone", A + 1 + c * 12, B + 1 + r * 6, A + 11 + c * 12, B + 5 + r * 6, {"zone": (5 if c == 0 else 2 if r != 1 else 3) if c < 2 else (3 if r < 2 else 2)})
	var done := false
	for a in range(4, 124):
		for b in range(4, 124):
			if not done and s.wet[Sim.at(a + 3, b)] and not s.plan("harbor", Sim.at(a, b), Sim.at(a, b)).msg: done = put("harbor", a, b, a, b); await look(a, b, .9); await shot("3-hafen")
	var t := Time.get_ticks_msec(); var worst := 0
	for i in 25 * 60:
		var q := Time.get_ticks_usec(); s.tick(); worst = maxi(worst, Time.get_ticks_usec() - q)
		if i % 300 == 0: await frames(1)
	print("5 years in ms ", Time.get_ticks_msec() - t, " worst day us ", worst, " residents ", s.residents(), " water ", s.water_use, "/", s.water_max, " eq ", s.eq, " health ", s.health, " riders ", s.riders, " approval ", s.approval, s.complaints, s.forecast())
	for k in 8: m._spawn_trains()
	m.ui.set_speed(1); await look(A + 18, B + 12, .5); await shot("4-stadt"); await look(50, 100, 1.1); await shot("5-hang"); await look(A + 8, B + 22, .7); await frames(90); await shot("6-bahn")
	s.ignite(s._random_building()); var f: int = s.fires.keys()[0]; for k in 6: s.ignite(s._random_building(), false)
	await look(f / 128, f % 128, .9); await shot("7-feuer"); s.strike("tornado"); s.storm.x = 80; s.storm.y = 90; m.ui.set_speed(0); m.time = 3; await look(80, 88, .6); await shot("8-tornado"); s.storm.kind = "ufo"; m.top.queue_redraw(); await shot("9-ufo"); s.storm = {}
	m.ui.set_speed(1); await look(A + 18, B + 12, .45); var n := 0; t = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 3000: await process_frame; n += 1
	print("fps ", n / 3, " empty by kind ", [0, 1, 2].map(func(k): return range(16384).filter(func(i): return s.anchor[i] == i and s.stage[i] and s.kind(i) == k and s.state[i] == Sim.ABANDONED).size()), " all ", [0, 1, 2].map(func(k): return range(16384).filter(func(i): return s.anchor[i] == i and s.stage[i] and s.kind(i) == k).size())); m.ui.set_speed(0)
	for v in ["water", "fire_cover"]: m.ui.show_view(v); await shot("view-" + v)
	m.ui.show_view("")
	for v in ["city", "laws", "budget", "options", "stars"]: m.ui.open = ""; m.ui.toggle(v); await shot("panel-" + v)
	quit()
