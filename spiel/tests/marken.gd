extends SceneTree
## Landmarks on screen: card, album, tool, and all of them in a city. -- OUT SAVE [NIGHT]
var m
func _init() -> void: run.call_deferred()
func shot(out: String, n: String) -> void:
	for q in 25: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, n])
func run() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false; var s: Sim = m.sim; if m.ui.menu: m.ui.menu.hide(); m.ui.menu = null
	m.ui.guide_off = true; s.restore(a[1]); s.disasters = false; m.redraw_all(); m.ui.set_speed(0); var N := Sim.N; m.jump(s.start); m.select(-1); m.cam.zoom = Vector2(.5, .5); for i in 20: await process_frame
	for i in 26: s.tick()
	await create_timer(1.0).timeout; await shot(a[0], "karte"); m.ui.praise([]); m.ui.toggle("marks", true); await shot(a[0], "album"); m.ui.toggle("marks"); m.ui.choose("marks"); await shot(a[0], "werkzeug"); m.ui.choose("look")
	s.money = 9999999; s.all_unlocked = true; var mid := Vector2.ZERO; var c := 0.0
	for i in N * N: if s.stage[i] > 1: mid += Vector2(i / N, i % N); c += 1
	mid /= maxf(c, 1); var at := {}
	for k in ["eiffel", "dom", "arena", "kolosseum", "neuschwanstein", "elphi", "sagrada", "eye", "brandenburg", "atomium", "bigben", "torso", "fernsehturm", "pisa", "windmuehle"]:
		var w: int = Sim.THINGS[k].size; var best := -1; var low := 1e9
		for x in range(4, N - 8): for y in range(4, N - 8):
			var i := Sim.at(x, y); var cost := Vector2(x, y).distance_to(mid); var ok := cost < 40; var road := false
			if not ok: continue
			for q in at.values(): if Vector2(x - q / N, y - q % N).length() < 6: ok = false
			for u in range(-1, w + 1): for v in range(-1, w + 1):
				var j := Sim.at(x + u, y + v)
				if u >= 0 and v >= 0 and u < w and v < w: ok = ok and not s.wet[j] and not s.slope[j] and s.land[j] == s.land[i] and not Sim.is_road(s.tile[j]) and (s.anchor[j] < 0 or s.stage[j] > 0); cost += s.stage[j] * 1.2
				elif Sim.is_road(s.tile[j]) and (u == w or v == -1): road = true
			if ok and road and cost < low: low = cost; best = i
		if best < 0: print("no place ", k); continue
		s.apply(s.plan("doze", best, Sim.at(best / N + w - 1, best % N + w - 1))); var mm := Sim.at(best / N + w / 2, best % N + w / 2); var p := s.plan(k, mm, mm); if s.apply(p): at[k] = best
		else: print(k, " ", p.msg)
	print("stand: ", s.marks.size()); m.ui.praise([]); m.ui.hud.hide(); m.top.hide(); if a.size() > 2: m.ui.settings.night = true; m.light.clock = 0.0; m.light.jump()
	m.redraw_all(); m.cam.zoom = Vector2(.42, .42); m.cam.position = m.pos_i(Sim.at(int(mid.x), int(mid.y))); m.move(Vector2.ZERO); m.ui.set_speed(1); await create_timer(4).timeout; m.ui.set_speed(0); await shot(a[0], "stadt")
	if a.size() > 2: quit(); return
	for k in at: m.cam.zoom = Vector2(.9, .9); m.cam.position = m.pos_i(at[k]) + Vector2(0, -90); m.move(Vector2.ZERO); await shot(a[0], k)
	m.ui.hud.show(); m.jump(at.eiffel); await shot(a[0], "info"); quit()
