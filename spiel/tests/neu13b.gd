extends SceneTree
## The new things in a grown city: -- OUT SAVE [ALT]
var m; var s: Sim; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void: for i in n: await process_frame
func shot(n: String, at_: Vector2, z := .9) -> void:
	m.cam.position = at_; m.cam.zoom = Vector2.ONE * z; m.ui.wait = 0; m.top.queue_redraw(); await frames(20); root.get_texture().get_image().save_png(out + "/" + n + ".png")
func run(months: int) -> void: for i in months * 25: s.tick()
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; s = m.sim; print("load ", s.restore(a[1]))
	if a.size() > 2: m.ui.set_art(false)
	s.disasters = false; s.all_unlocked = true; s.money = 500000; m.redraw_all(); m.ui.set_speed(0); var t0 := Time.get_ticks_msec(); run(14); print("14 months ", Time.get_ticks_msec() - t0, " ms, people ", s.residents(), " routes ", s.flow.routes.size(), " bare ", s.bare.size(), " guests ", s.guests, " quests ", s.quests.size(), " papers ", s.papers.size())
	var f := s.flow; var home := f.homes[f.homes.size() / 2]; var mid: Vector2 = m.pos_i(home); m._spawn(); m.ui.set_speed(1); await frames(30)
	await shot("s-stadt", mid, .8)
	m.ui.choose("care"); await shot("s-bildung", mid, .4); m.ui.choose("safety"); await shot("s-polizei", mid, .4)
	# lines: between far apart homes and works
	m.ui.choose("transit"); var ends_ := [Flow.front(s, f.homes[0]), Flow.front(s, f.homes[f.homes.size() / 3]), Flow.front(s, f.works[f.works.size() / 2]), Flow.front(s, f.homes[-1])]
	for k in ["bus", "tram", "metro"]:
		m.set_tool("lines", {"kind": k}); print("line ", k, " ", s.add_line(k, ends_.slice({"bus": 0, "tram": 1, "metro": 0}[k])), " ", f.line_cost(s, k, ends_))
	run(3); m.ui.choose("transit"); m.set_tool("lines", {"kind": "bus"}); m.more.stops = [ends_[0], ends_[2]]; m.more.ends = ends_[3]; await shot("s-linien", mid, .4); m.more.stops = []; m.ui.choose("look")
	print("riders ", s.riders, " ", s.lines.map(func(l): return l.get("month"))); await shot("s-tram", m.pos_i(ends_[1]), 1.3)
	m.ui.show_view("noise"); await shot("s-laerm", mid, .4); m.ui.show_view("soil"); await shot("s-boden", mid, .4); m.ui.show_view("")
	for k in ["hotel"]:
		var ok := false
		for i in Sim.N * Sim.N: if not ok and i % 3 == 0: var p := s.plan(k, i, i); if not p.msg and s.road_near(i, 5) >= 0: ok = s.apply(p)
		print("build ", k, " ", ok)
	for k in ["markt", "fest", "schiff", "schule"]: s.party = {}; print("party ", k, " ", Life.throw_party(s, k)); if s.party: await frames(60); await shot("s-" + k, m.pos_i(s.party.cell), 1.0)
	s.party = {}; for i in f.shops.slice(0, 3): s.bare[i] = s.month()
	await shot("s-waren", m.pos_i(f.shops[0]), .8)
	for n in 40: if s.quests.size() < 3: Life._quests(s)
	if s.quests: Life.accept(s, s.quests[0])
	m.ui.toggle("voices", true); await shot("s-aufgaben", mid, .8); m.ui.toggle("paper", true); await shot("s-zeitung", mid, .8); m.ui.toggle("city", true); await shot("s-stadtinfo", mid, .8); m.ui.toggle("city")
	for k in f.homes.slice(0, 6): s.fresh[k] = true
	m.cam.position = m.pos_i(f.homes[3]); m.cam.zoom = Vector2.ONE * 1.2; for i in 22: await process_frame
	root.get_texture().get_image().save_png(out + "/s-wachsen.png"); for i in 4: await m.more.shoot(); s.day += 600
	print("album ", s.album.map(func(q): return q.jpg.size())); m.ui.film(); await shot("s-film", mid, .8); m.ui.close_founding(); await frames(3)
	var looks := ["alt", "oeko", "tech", "rad"] # four quarters around the middle
	for i in Sim.N * Sim.N: if s.zone[i]: s.district[i] = 1 + (1 if i / Sim.N > home / Sim.N else 0) + (2 if i % Sim.N > home % Sim.N else 0)
	for k in 4: s.districts[k].look = looks[k]
	run(30); await shot("s-viertel", mid, .55); m.ui.choose("district"); await shot("s-viertel2", mid, 1.0); quit()
