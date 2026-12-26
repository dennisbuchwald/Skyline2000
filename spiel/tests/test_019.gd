extends SceneTree
## The pictures of light homes: they follow the street, stay while the city changes and touch no rule. Then pictures by night, in snow and on slopes. -- OUT
var bad := 0; var m
func ok(t: String, good: bool, v = "") -> void: print("PASS " if good else "FAIL ", t, " ", v); bad += int(not good)
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func shot(out: String, n: String) -> void: await frames(40); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/" + n + ".png")
func put(s: Sim, t: String, a: int, b: int, c: int, d: int, o := {}) -> bool: return s.apply(s.plan(t, Sim.at(a, b), Sim.at(c, d), o))
func town(kind: String, seed_: int, hills: float) -> Sim:
	m.new_city("easy", MapMaker.make(kind, seed_, .0, .0, hills, 128)); var s: Sim = m.sim; s.money = 9999999; s.disasters = false; s.all_unlocked = true
	for k in 6: put(s, "road", 44, 44 + k * 7, 79, 44 + k * 7); put(s, "road", 44 + k * 7, 44, 44 + k * 7, 79)
	for x in range(44, 80): for y in range(44, 80):
		var i := Sim.at(x, y)
		if s.tile[i] == 0 and not s.wet[i]: s.zone[i] = 1; s._put(i, 1, Sim.OK); s.powered[i] = 1; s.watered[i] = 1
	return s
func play() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; m.ui.set_speed(0); m.ui.guide_off = true; if m.ui.menu: m.ui.menu.hide()
	m.use_art(true); var s := town("plain", 5, .0); m.redraw_all(); await frames(5)
	var seen := {}; var same := 0; var all := 0; var missing := []
	for i in Sim.N * Sim.N:
		if s.zone[i] != 1 or s.anchor[i] != i: continue
		var n: String = m.home(i); seen[n] = seen.get(n, 0) + 1; all += 1
		if not m.art.has(n) or not m.art[n].has("h"): missing.append(n)
		if n.trim_prefix("lh").trim_prefix("lg") not in ["4", "12"] and s.anchor[i + 1] == i + 1 and m.home(i + 1).substr(2) == n.substr(2): same += 1
	ok("every home has a picture and a shadow", missing.is_empty() and all > 600, [all, missing]); ok("many kinds, both ways", seen.size() >= 24, seen.size()); ok("neighbours differ", same < all * .04, same)
	var i0 := -1
	for i in Sim.N * Sim.N: if s.anchor[i] == i and s.zone[i] == 1 and Sim.is_road(s.tile[i + 1]) and not Sim.is_road(s.tile[i + Sim.N]): i0 = i; break
	ok("it looks at its street", not m.home(i0).begins_with("lg"), m.home(i0))
	var was: String = m.home(i0); s.changed[i0 + 2] = true; m._process(.01); ok("it stays when something changes beside it", m.home(i0) == was)
	m.use_art(false); ok("the classic set keeps its homes", m.home(i0).begins_with("b1")); m.use_art(true); m.redraw_all()
	for k in ["night", "seasons", "weather"]: m.ui.settings[k] = true
	var L = m.light; m.ui.hud.hide(); m.top.hide(); L.weather = "klar"; L._weather_left = 9999; m.cam.position = m.pos(62, 62); m.cam.zoom = Vector2.ONE * .8
	for q in [["tag", .5, 25 * 6, "klar"], ["nacht", .0, 25 * 6, "klar"], ["schnee", .5, 25 * 0 + 10, "schnee"]]: L.clock = q[1]; s.day = q[2]; L.weather = q[3]; L.jump(); await shot(out, "h-" + q[0])
	s = town("mountains", 31, .6); L.weather = "klar"; L.clock = .5; s.day = 25 * 6; L.jump(); m.redraw_all(); var best := 0; var at_ := 0
	for x in range(48, 78, 2): for y in range(48, 78, 2):
		var n := 0; for u in range(-5, 6): for v in range(-5, 6): var j := Sim.at(x + u, y + v); n += int(s.zone[j] == 1 and s.slope[j] > 0)
		if n > best: best = n; at_ = Sim.at(x, y)
	ok("there are homes on slopes", best > 8, best); m.cam.position = m.pos_i(at_); await shot(out, "h-hang")
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit()
