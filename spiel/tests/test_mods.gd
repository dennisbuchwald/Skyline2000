extends SceneTree
## Checks for grid, roundabout, moving, rows, tidy up, life and the big map.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info]); if not ok: bad += 1
func flat(size := 128) -> Sim:
	var s := Sim.new(MapMaker.make("plain", 5, 0, 0, 0, size), 5); s.money = 900000; s.all_unlocked = true; s.disasters = false; return s
func put(s: Sim, t: String, a: int, b: int, c := -1, d := -1, o := {}) -> Dictionary:
	var p := s.plan(t, Sim.at(a, b), Sim.at(a if c < 0 else c, b if c < 0 else d), o); p.done = s.apply(p); return p
func roads(s: Sim) -> int:
	var n := 0
	for t in s.tile: n += 1 if Sim.is_road(t) else 0
	return n
func months(s: Sim, n: int) -> void: for i in n * 25: s.tick()
func _init() -> void:
	var s := flat(); var a := s.start / Sim.N; var b := s.start % Sim.N; var clean := s.tile.duplicate()
	# grid
	var p := put(s, "grid", a - 14, b - 14, a + 1, b + 8, {"gap": 6}); check("grid snaps to whole blocks", p.done and p.grid == Vector2i(2, 3), [p.get("grid"), p.msg]); check("street count", roads(s) == 3 * 22 + 4 * 15 - 12, roads(s))
	var near := true
	for x in range(a - 14, a + 1):
		for y in range(b - 14, b + 8): var i := Sim.at(x, y); near = near and (Sim.is_road(s.tile[i]) or s.road_near(i) >= 0)
	check("every cell inside reaches a street", near); check("one undo takes it all back", s.undo() and s.tile == clean); s.redo()
	p = put(s, "grid", a - 14, b - 14, a - 28, b - 28, {"gap": 4}); check("grid drags backwards too", p.done and p.grid == Vector2i(3, 3), p.get("grid"))
	# roundabout
	var c := Vector2i(a - 7, b - 7); p = put(s, "round", c.x, c.y); check("roundabout on a crossing", p.done, p.msg); var o := Sim.at(c.x, c.y)
	check("island is no road", not Sim.is_road(s.tile[o]) and Sim.is_round(s.tile[o])); check("opens at the sides only", s.linked(o + 1, 3) and not s.linked(o + 1, 2) and s.linked(o + 1, 0) and not s.linked(o + Sim.N + 1, 0) and s.linked(o + Sim.N + 1, 2))
	check("not twice", not put(s, "round", c.x, c.y).done); check("not on open land", not put(s, "round", a + 8, b - 5).done); check("a street across keeps it", not put(s, "road", c.x, c.y).done)
	var before := s.tile.duplicate(); s.ruin(o + 1); check("a storm takes all of it", s.tile.slice(0).count(55) == 0 and s.wrecks.size() == 9); s.repair(); check("repair brings it back", s.tile == before)
	p = put(s, "doze", c.x + 1, c.y); check("bulldozer takes all of it", p.done and s.tile[o] == 0 and p.cost == 9, p.cost); s.undo(); check("undo roundabout", s.tile == before)
	# houses in the way of a roundabout
	put(s, "gas", a + 5, b - 11); put(s, "road", a + 1, b - 14, a + 6, b - 14); put(s, "zone", a - 13, b - 13, a - 1, b - 1, {"zone": 1}); put(s, "zone", a - 13, b + 1, a - 1, b + 6, {"zone": 5}); months(s, 14)
	check("city grows on the grid", s.residents() > 200, s.residents()); var full := 0
	for i in Sim.N * Sim.N:
		if s.traffic[i] and Sim.is_round(s.tile[i]): full += 1
	check("cars use the roundabout", full > 3, full); p = put(s, "round", c.x + 7, c.y); check("houses make room", p.done, p.msg); check("their zone stays outside", s.zone[Sim.at(c.x + 5, c.y - 2)] == 1 and s.zone[Sim.at(c.x + 7, c.y)] == 0)
	# moving
	s = flat(); a = s.start / Sim.N; b = s.start % Sim.N; put(s, "coal", a, b); s.extend(Sim.at(a - 2, b - 2)); s.money = 50000; var pw := s.supply(Sim.at(a - 2, b - 2)); p = put(s, "move", a, b, a + 1, b + 7)
	check("plant moves and keeps its upgrade", p.done and s.supply(Sim.at(a - 1, b + 5)) == pw and s.tile[Sim.at(a - 2, b - 2)] == 0 and s.money == 49600, [p.msg, s.money]); check("one cell on, over itself", put(s, "move", a + 1, b + 7, a + 2, b + 7).done)
	check("undo moving", s.undo() and s.undo() and s.anchor[Sim.at(a, b)] == Sim.at(a - 2, b - 2) and s.level[Sim.at(a - 2, b - 2)] == 1 and s.money == 50000, s.money); put(s, "road", a + 10, b, a + 10, b + 5)
	check("not onto a street", not put(s, "move", a, b, a + 9, b).done); check("empty land cannot move", not put(s, "move", a - 9, b, a - 9, b + 4).done); check("a click alone does nothing", not put(s, "move", a, b).done and s.money > 49900)
	put(s, "park", a - 8, b); check("park moves", put(s, "move", a - 8, b, a - 8, b + 3).done and s.tile[Sim.at(a - 8, b + 3)] == Sim.PARK and s.anchor[Sim.at(a - 8, b + 3)] == -1 and s.tile[Sim.at(a - 8, b)] == 0)
	put(s, "villa", a - 8, b - 8); put(s, "move", a - 8, b - 8, a - 8, b - 12); check("a gift stays unique", s.built.has("villa") and s.tile.count(243) == 4)
	# rows
	p = put(s, "tree", a - 12, b + 8, a - 4, b + 8, {"row": 2}); check("row of trees with gaps", p.done and p.cells.size() == 5 and p.cost == 0 or p.cost == 15, [p.cells.size(), p.cost]); p = put(s, "park", a - 12, b + 10, a - 6, b + 16, {"row": 1}); check("diagonal row of parks", p.cells.size() == 7, p.cells.size())
	p = put(s, "wind", a - 14, b + 18, a - 5, b + 18); check("row of windmills", p.done and p.cells.size() == 10 and s.anchor[Sim.at(a - 9, b + 18)] == Sim.at(a - 9, b + 18) and p.cost == 1000, [p.cells.size(), p.cost]); check("undo row", s.undo() and s.tile.count(200) == 0); check("a single windmill still works", put(s, "wind", a - 14, b + 18).done)
	# tidy
	s = flat(); a = s.start / Sim.N; b = s.start % Sim.N; put(s, "road", a - 9, b, a + 9, b); put(s, "zone", a - 9, b + 1, a + 9, b + 2, {"zone": 1})
	for sw in [false, true]:
		s.tidy = sw; var e := Sim.at(a, b + 1); s._put(e, 1, Sim.ABANDONED); s.tile[Sim.at(a, b + 5)] = 2; s.vacant = {}
		for m in 8: s.day += 25; s._tidy()
		check("ruins %s" % ("are cleared, zone stays" if sw else "stay when switched off"), (s.anchor[e] < 0 and s.zone[e] == 1 and s.tile[Sim.at(a, b + 5)] == 0) == sw)
	# a cleared lot gets its old building back
	put(s, "gas", a + 12, b + 1); put(s, "zone", a - 9, b + 1, a + 9, b + 4, {"zone": 2}); s.tidy = true; s.vacant = {}; s.lots = {}; var big := Sim.at(a - 6, b + 1)
	for x in 2:
		for y in 2: s._clear(big + x * Sim.N + y, true)
	s._put(big, 3, Sim.ABANDONED)
	for m in 8: s.day += 25; s._tidy()
	check("lot is kept free", s.anchor[big] < 0 and s.lots.size() >= 4, s.lots.size())
	s.save("user://test_mods.sav"); var k2 := Sim.new(); k2.restore("user://test_mods.sav"); check("lots are saved", k2.lots == s.lots)
	s.powered.fill(1); s.demand = [2000, 2000, 2000, 0]
	for m in 200: if s.anchor[big] < 0: s._settle(big)
	check("the old size comes back", s.stage[big] == 3 and not s.lots.has(big), s.stage[big])
	# life
	s = flat(); s.units[0] = 1000
	for m in 24: s.counts = {}; s._life()
	var plain := s.eq; var sum := 0.0
	for v in s.ages: sum += v
	check("as many people as homes", absf(sum - s.residents()) < 1, sum); check("without schools it stays low", plain < 65, plain)
	s.counts = {"school": 2, "college": 1}
	for m in 24: s._life()
	var soon := s.eq
	for m in 12 * 18: s._life()
	check("schools need years", soon < 85 and s.eq > 95, [soon, s.eq]); check("all ages live here", s.share(0, 3) > .15 and s.share(13, 17) > .05 and s.share(13, 17) < .35, [s.share(0, 3), s.share(4, 12), s.share(13, 17), s.workers]); check("people grow old", s.lifespan > 70 and s.lifespan < 92, s.lifespan)
	var f := s.eq; s.save("user://test_mods.sav"); var l := Sim.new(); check("save and load", l.restore("user://test_mods.sav") and l.ages == s.ages and is_equal_approx(l.eq, f) and l.tidy)
	# big map
	for k in MapMaker.KINDS:
		var t0 := Time.get_ticks_msec(); var map := MapMaker.make(k, 7, .5, .5, .5, 256); var g := Sim.new(map, 7); var dry := 0
		for w in g.wet: dry += 1 - w
		check("big " + k, Sim.N == 256 and g.tile.size() == 65536 and dry > (18000 if k == "islands" else 33000), "%d dry, %d ms, start %d %d" % [dry, Time.get_ticks_msec() - t0, g.start / 256, g.start % 256])
	s = flat(256); check("build in the far corner", put(s, "road", 240, 250, 255, 250).done); s.save("user://test_mods.sav"); flat(); l = Sim.new(); check("big city loads", l.restore("user://test_mods.sav") and Sim.N == 256 and Sim.is_road(l.tile[Sim.at(250, 250)]) and l.dirt.size() == 16384); months(l, 2)
	s = flat(); s.save("user://test_mods.sav"); flat(256); l = Sim.new(); check("small city after a big one", l.restore("user://test_mods.sav") and Sim.N == 128 and l.high.size() == 4096); months(l, 2); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_mods.sav"))
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit(bad)
