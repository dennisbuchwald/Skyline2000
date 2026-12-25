extends "res://tests/neu13b.gd"
## Weather, emergencies, going along, scenes and switches: -- OUT SAVE [alt]
var bad := 0
func ok(t: String, good: bool, v = "") -> void: print("PASS " if good else "FAIL ", t, " ", v); bad += int(not good)
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; s.restore(a[1]); m.use_art(a.size() < 3); var v := "-alt" if a.size() > 2 else ""
	s.disasters = false; m.redraw_all(); m.ui.set_speed(1); var L = m.light; var T = m.street; L.clock = .5; L.weather = "klar"; L._weather_left = 999
	if s.goals_dirty or s.flow.dirty: s.flow.build(s)
	var mid: Vector2 = m.pos_i(s.flow.shops[s.flow.shops.size() / 2]); await shot("s0" + v, mid, .9); await frames(160)
	# going along
	ok("there are cars and people", T.cars.size() > 20 and T.folk.size() > 20, [T.cars.size(), T.folk.size()])
	var q = null
	for c in T.cars: if c.at.is_finite() and c.blue == 0 and m.seen().grow(-100).has_point(c.at) and T.hit(c.at): q = T.hit(c.at); break
	ok("a car can be hit", q != null)
	if q:
		T.take(q); m.ui.go_along(q); await frames(90); ok("the camera follows", T.follow == q and m.cam.position.distance_to(q.at) < 200, m.cam.position.distance_to(q.at)); print(T.words(q)); m.cam.zoom = Vector2.ONE * 1.5; await frames(20); root.get_texture().get_image().save_png(out + "/s1" + v + ".png"); m.ui.let_go(); ok("let go", T.follow == null)
	var w = null
	for c in T.folk: if c.at.is_finite() and m.seen().has_point(c.at): w = c; break
	if w: T.take(w); m.ui.go_along(w); await frames(60); print(T.words(w)); m.cam.zoom = Vector2.ONE * 1.6; await frames(20); root.get_texture().get_image().save_png(out + "/s2" + v + ".png"); m.ui.go_along(null)
	ok("a person to follow", w != null)
	# fire
	var home := -1; var st := s.sites("fire")
	if st:
		var near := 1e9
		for o in s.flow.homes: var x := s._middle(o).distance_to(s._middle(st[0])); if x > 9 and x < near: near = x; home = o
		s.ignite(home); m.redraw_all(); await frames(5); var engine: Array = T.cars.filter(func(c): return c.id == "feu"); ok("a fire engine sets off", engine.size() > 0, engine.size())
		if engine: m.ui.go_along(engine[0]); m.cam.zoom = Vector2.ONE * 1.1; await frames(100); root.get_texture().get_image().save_png(out + "/s3" + v + ".png"); m.ui.go_along(null)
	T.moving_van(home if home >= 0 else s.flow.homes[0]); ok("a removal van", T.cars.any(func(c): return c.id == "umz"))
	# milestone, balloons, birds
	s.reached -= 1; await frames(3); m.more._rank = s.reached; s.reached += 1; s.day = 25 * 6; L.jump(); m.cam.position = mid; m.cam.zoom = Vector2.ONE * .6; m.air._ball = -1; m.air._bird = -1; await frames(3); ok("birds", m.air.birds.size() > 0); ok("balloons", m.air.balloons.size() > 0)
	for b in m.air.balloons: b.p += Vector2(m.seen().size.x * .5, 0)
	for b in m.air.birds: b.p += b.v * 5
	L.clock = .80; await frames(110); ok("fireworks", m.more._salute > 0 and m.more.bits.size() > 0, m.more.bits.size()); await shot("s4" + v, mid, .6)
	# weather
	for e in [["regen", 6, 1], ["schnee", 0, 1], ["nebel", 10, 0]]: s.day = 25 * e[1]; L.jump(); L.weather = e[0]; L.clock = .5; L.rain = e[2]; L.fog = 1 - e[2]; await shot("s-" + e[0] + v, mid, .9)
	# switches
	for k in ["night", "seasons", "weather"]: m.ui.settings[k] = false
	L.jump(); L.rain = 0; L.fog = 0; s.day = 0; L.clock = 0.0; await frames(5); ok("switches keep an eternal summer day", L.night == 0 and L.season == Vector3.ZERO and L.rain == 0, [L.night, L.season, L.rain])
	await shot("s5" + v, mid, .5)
	print("FAILED" if bad else "ALL PASSED"); quit()
