extends SceneTree
## Checks for block fill, level streets, neighbours, needs and opinions.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info]); if not ok: bad += 1
func flat(size := 128) -> Sim:
	seed(5); var s := Sim.new(MapMaker.make("plain", 5, 0, 0, 0, size), 5); s.money = 900000; s.all_unlocked = true; s.disasters = false; return s
func put(s: Sim, t: String, a: int, b: int, c := -1, d := -1, o := {}) -> Dictionary:
	var p := s.plan(t, Sim.at(a, b), Sim.at(a if c < 0 else c, b if c < 0 else d), o); p.done = s.apply(p); return p
func months(s: Sim, n: int) -> void: for i in n * 25: s.tick()
func steep(s: Sim) -> int: # biggest step between neighbouring corners
	var w := Sim.N + 1; var most := 0
	for c in w * w:
		if c % w < w - 1: most = maxi(most, absi(s.corner[c] - s.corner[c + 1]))
		if c / w < w - 1: most = maxi(most, absi(s.corner[c] - s.corner[c + w]))
	return most
func tilted(s: Sim, cells: Array) -> int: # street cells that lean sideways
	var n := 0
	for i in cells:
		if not s.slope[i] or s.wet[i]: continue
		var c := s.corners_of(i); var along := s.linked(i, 0) or s.linked(i, 1); var across := s.linked(i, 2) or s.linked(i, 3)
		if along and across or along and (c[0] != c[3] or c[1] != c[2]) or across and (c[0] != c[1] or c[3] != c[2]): n += 1
	return n
func _init() -> void:
	# shift fills a block
	var s := flat(); var a := s.start / Sim.N; var b := s.start % Sim.N; put(s, "grid", a - 7, b - 7, a + 7, b + 7, {"gap": 6})
	var p := put(s, "zone", a + 3, b + 3, -1, -1, {"zone": 1, "fill": true}); check("fills the block", p.done and p.cells.size() == 36 and p.cost == 180, [p.cells.size(), p.msg]); check("nothing outside", s.zone.count(1) == 36)
	p = put(s, "zone", a + 3, b + 3, -1, -1, {"zone": 2, "fill": true}); check("and rezones it", p.done and s.zone.count(2) == 36, p.msg); check("open land is no block", not put(s, "zone", a + 14, b + 14, -1, -1, {"zone": 1, "fill": true}).done)
	check("not on a street", not put(s, "zone", a, b, -1, -1, {"zone": 1, "fill": true}).done); check("parks too", put(s, "park", a - 3, b - 3, -1, -1, {"fill": true}).cells.size() == 36); check("undo", s.undo() and s.tile.count(13) == 0)
	# streets on hills lie level
	var kinds := ["river", "islands", "mountain", "plain", "valley", "coast", "lake"].filter(func(k): return k in MapMaker.KINDS); var before := 0; var after := 0; var built := 0; var t0 := Time.get_ticks_usec(); var worst := 0
	for k in MapMaker.KINDS:
		for n in 3:
			s = Sim.new(MapMaker.make(k, n + 3, .9, .3, .3), 3); s.money = 9000000; s.all_unlocked = true; var was := steep(s); var r := RandomNumberGenerator.new(); r.seed = n
			for q in 40:
				var x := r.randi_range(5, 122); var y := r.randi_range(5, 122); var z := s.plan(["road", "avenue", "rail", "grid"][q % 4], Sim.at(x, y), Sim.at(clampi(x + r.randi_range(-18, 18), 0, 127), clampi(y + r.randi_range(-18, 18), 0, 127)), {"gap": 6}); var t1 := Time.get_ticks_usec(); s.plan(z.tool, Sim.at(x, y), Sim.at(clampi(x + 12, 0, 127), y), {"gap": 6}); worst = maxi(worst, Time.get_ticks_usec() - t1)
				var old := s.corner.duplicate(); var tiles := s.tile.duplicate(); var m := s.money
				if z.has("touched"): built += 1
				if not s.apply(z): continue
				if q % 5 == 0:
					s.undo()
					if s.corner != old or s.tile != tiles or s.money != m: check("undo brings the hill back " + k, false)
					s.redo()
			if steep(s) > maxi(was, 1): check("no cliffs " + k, false, [steep(s), was])
			var ways := range(Sim.N * Sim.N).filter(func(i): return Sim.is_road(s.tile[i]) and s.slope[i]); after += tilted(s, ways); before += ways.size()
			for i in Sim.N * Sim.N: if s.wet[i] and s.slope[i]: check("shores stay flat " + k, false); break
	check("level streets", built > 60 and after < before / 4, "%d graded, %d of %d sloped cells still lean, slowest plan %.1f ms" % [built, after, before, worst / 1000.0])
	# neighbours
	s = flat(); a = s.start / Sim.N; b = s.start % Sim.N; p = put(s, "road", a, b, 127, b); var gate := s.new_exit(p); check("street to the edge is noticed", gate == Sim.at(127, b) and Sim.border(gate) == 0); check("not inside", s.new_exit(put(s, "road", a, b, a, b + 5)) < 0)
	s.units = [500, 100, 300, 0]; var m0 := s.money; check("treaty", s.sign_treaty(0, "goods") and s.money == m0 - 1000 and s.goods_money() == 220, s.goods_money()); check("budget shows it", s.forecast().goods == 220); check("not asked twice", s.new_exit(p) < 0)
	check("change it for free", s.sign_treaty(0, "people") and s.money == m0 - 1000 and s.goods_money() == 0 and s.deals("people") == 1); s.save("user://test_r.sav"); var l := Sim.new(); check("saved", l.restore("user://test_r.sav") and l.treaties == s.treaties and l.towns == s.towns and l.joined[0]); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_r.sav"))
	put(s, "doze", 127, b); s.find_exits(); check("no road, no trade", s.deals("") == 0)
	# needs and opinions
	s = flat(); a = s.start / Sim.N; b = s.start % Sim.N; put(s, "road", a - 14, b, a + 14, b); put(s, "gas", a + 12, b + 3); put(s, "zone", a - 14, b + 1, a, b + 3, {"zone": 1}); put(s, "zone", a - 14, b - 3, a, b - 1, {"zone": 5}); months(s, 14)
	var home := -1; var work := -1
	for i in Sim.N * Sim.N:
		if s.anchor[i] != i or not s.stage[i] or s.state[i] != Sim.OK: continue
		if s.kind(i) == 0: home = i
		else: work = i
	check("city lives", home >= 0 and work >= 0); check("water is missing most", s.needs(home)[0][0] == "Wasser", s.needs(home)); check("city says so too", s.city_needs()[1][1] < 10, s.city_needs()); check("industry has other needs", s.needs(work).any(func(q): return q[0] == "Aufträge")); check("empty land has none", s.needs(Sim.at(2, 2)).is_empty())
	var o := s.opinions("school", Sim.at(a - 8, b + 5)); check("people like a school", o.size() > 10 and o.all(func(q): return q[1] == 1 and s.kind(q[0]) == 0), o.size()); o = s.opinions("coal", Sim.at(a - 8, b + 5)); check("and hate coal", o.size() > 10 and o.all(func(q): return q[1] == -1)); put(s, "school", a - 8, b + 5); check("one school is enough", s.opinions("school", Sim.at(a - 6, b + 8)).any(func(q): return q[1] == 0)); check("school serves them", s.served(home, ["school"]))
	var v0 := s.coarse(s.value, home); s._environment(); var good := s.coarse(s.value, home); put(s, "coal", a - 8, b + 11); s._environment(); check("land value follows", good >= v0 and s.coarse(s.value, home) < good, [v0, good, s.coarse(s.value, home)])
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit(bad)
