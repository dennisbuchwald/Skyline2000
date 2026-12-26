extends SceneTree
## New maps and terrain tools: rules that must hold after every step.
static var N := Sim.N
static var W := N + 1
var bad := 0
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func wrong(s: Sim) -> String: # first broken rule
	for c in W * W:
		if c % W < N and absi(s.corner[c] - s.corner[c + 1]) > 1 or c / W < N and absi(s.corner[c] - s.corner[c + W]) > 1: return "step at corner %d" % c
		if c % W < N and c / W < N and (absi(s.corner[c] - s.corner[c + W + 1]) > 1 or absi(s.corner[c + 1] - s.corner[c + W]) > 1): return "diagonal step %d" % c
	for i in N * N:
		var q := s._corner_ids(i).map(func(c): return s.corner[c])
		if s.slope[i] != (1 if q.min() != q.max() else 0) or s.land[i] != q.min(): return "cell %d does not match its corners" % i
		if s.wet[i] and s.slope[i]: return "water on a slope %d" % i
	return ""
func state(s: Sim) -> Array: return [s.corner.duplicate(), s.wet.duplicate(), s.slope.duplicate(), s.land.duplicate(), s.tile.duplicate(), s.zone.duplicate(), s.money]
func do(s: Sim, tool: String, a: int, b: int, c: int, d: int, opt := {}) -> Dictionary: var p := s.plan(tool, Sim.at(a, b), Sim.at(c, d), opt); p.done = s.apply(p); return p
func _init() -> void:
	var worst := 1.0; var broken := []; var starts := 0
	for k in MapMaker.KINDS:
		for sd in 5:
			var s := Sim.new(MapMaker.make(k, sd * 991 + 5, [.5, 0, 1, 1, .2][sd], [.5, 1, 0, 1, .7][sd], [.5, 0, 1, 1, .3][sd]), 1); var e := wrong(s)
			if e: broken.append([k, sd, e])
			var flat := 0; var near := 0
			for i in N * N:
				if not s.wet[i] and not s.slope[i]:
					flat += 1; if maxi(absi(i / N - s.start / N), absi(i % N - s.start % N)) <= 6: near += 1
			worst = minf(worst, flat / 16384.0); if near > 100: starts += 1
			if flat < 2000: broken.append([k, sd, "only %d flat" % flat])
	check("25 maps follow the rules", broken.is_empty(), broken); check("always room to build", worst > .12, "worst %.2f" % worst); check("start has flat land", starts >= 23, starts)
	check("same number, same map", MapMaker.make("coast", 8).corner == MapMaker.make("coast", 8).corner and MapMaker.make("coast", 8).corner != MapMaker.make("coast", 9).corner)
	var old := Sim.new(JSON.parse_string(FileAccess.get_file_as_string("res://daten/karte.json")), 3); var slopes := old.slope.count(1); check("old map loads", slopes > 1500 and old.wet.count(1) == 1590, slopes)
	# random digging, everything must come back with undo
	var s := Sim.new(MapMaker.make("river", 12), 2); s.money = 10000000; var rng := RandomNumberGenerator.new(); rng.seed = 6; s.founded = true; var states := [state(s)]; var used := {}; var t := Time.get_ticks_msec(); var fail := ""
	for n in 55:
		var tool: String = Sim.SHAPING[rng.randi() % 5]; var a := rng.randi_range(0, 127); var b := rng.randi_range(0, 127)
		if n % 3 == 0: var i := rng.randi_range(0, 16383); for j in 3000: if s.wet[(i + j) % 16384]: a = (i + j) % 16384 / N; b = (i + j) % N; break
		var p := do(s, tool, a, b, mini(127, a + rng.randi_range(0, 9)), mini(127, b + rng.randi_range(0, 9)))
		if p.done:
			used[tool] = used.get(tool, 0) + 1; states.append(state(s)); var e := wrong(s)
			if e and not fail: fail = "%s: %s" % [tool, e]
	check("55 random changes keep the rules", fail == "" and used.size() == 5, [fail, used, "%d ms" % (Time.get_ticks_msec() - t)])
	var ok := true
	for n in range(states.size() - 2, -1, -1): ok = s.undo() and state(s) == states[n] and ok
	check("undo restores every step", ok); ok = true
	for n in range(1, states.size()): ok = s.redo() and state(s) == states[n] and ok
	check("redo repeats every step", ok)
	# single tools
	s = Sim.new(MapMaker.make("plain", 4, 0, .5, 0), 2); var a := s.start / N; var b := s.start % N; var o := s.start
	var p := do(s, "raise", a, b, a, b); check("free before the first building", p.done and p.has("free") and s.money == 20000)
	do(s, "raise", a, b, a, b); do(s, "raise", a, b, a, b); check("three clicks make a hill", s.land[o] == 7 and wrong(s) == "", s.land[o])
	p = do(s, "level", a + 12, b, a - 12, b); check("levelling flattens it", s.land[o] == s.land[Sim.at(a + 12, b)] and not s.slope[o])
	do(s, "water", a - 2, b - 2, a + 2, b + 2); check("lake", s.wet[o] == 1); do(s, "lower", a + 3, b, a + 8, b); check("digging beside a lake keeps the lake", s.wet[Sim.at(a + 2, b)] == 1 and wrong(s) == "")
	do(s, "raise", a, b, a, b); check("raising gives dry land", s.wet[o] == 0 and s.land[o] == 5 and wrong(s) == ""); do(s, "dry", a - 4, b - 4, a + 4, b + 4); check("drained", s.wet[Sim.at(a - 2, b - 2)] == 0)
	do(s, "road", a - 6, b + 8, a + 6, b + 8); var m := s.money; p = do(s, "raise", a, b - 9, a, b - 9); check("costs money once founded", s.money < m and not p.has("free"), m - s.money)
	var y := b + 9; do(s, "level", a - 6, y, a + 6, y + 3); do(s, "road", a - 6, b + 8, a + 6, b + 8); s.money = 50000; p = do(s, "gas", a, y + 2, a, y + 2); check("plant stands", p.done, p.msg); p = do(s, "raise", a, y + 2, a, y + 2); check("no digging under buildings", not p.done and p.msg == "Gebäude im Weg", p.msg)
	do(s, "raise", a - 5, b + 8, a - 5, b + 8); check("roads follow the ground", Sim.is_road(s.tile[Sim.at(a - 5, b + 8)]) and wrong(s) == "")
	p = s.plan("raise", 0, 16383); check("huge areas refused", p.msg != ""); p = do(s, "raise", 0, 0, 0, 0); check("works at the map corner", p.done and wrong(s) == "")
	# saving, bridges to the edge, a city on a new map
	s.save("user://land_test.sav"); var r := Sim.new(); r.restore("user://land_test.sav"); check("saving keeps the land", r.corner == s.corner and r.wet == s.wet and r.founded and r.start == s.start); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://land_test.sav"))
	s = Sim.new(MapMaker.make("islands", 21, .3, .6, .2), 5); s.money = 90000; var made := false
	for x in range(5, 120):
		for z in range(1, 40):
			if not made and not s.wet[Sim.at(x, z)] and not s.slope[Sim.at(x, z)] and range(z).all(func(q): return s.wet[Sim.at(x, q)]): made = do(s, "road", x, z, x, 0).done; break
	check("bridge to the neighbour at the map edge", made); s._power(); check("neighbour is connected", s.edge_road)
	var live := 0
	for k in MapMaker.KINDS:
		s = Sim.new(MapMaker.make(k, 31), 5); s.disasters = false; a = s.start / N; b = s.start % N; do(s, "road", a - 8, b, a + 8, b); do(s, "gas", a - 5, b + 3, a - 5, b + 3); do(s, "zone", a - 8, b - 3, a - 1, b - 1, {"zone": 1}); do(s, "zone", a + 1, b + 1, a + 8, b + 3, {"zone": 5}); do(s, "zone", a + 1, b - 3, a + 5, b - 1, {"zone": 3})
		for n in 25 * 30: s.tick()
		if s.residents() > 100: live += 1
		else: print(k, " ", s.residents(), " ", s.guide())
	check("people move in on every kind of map", live == MapMaker.KINDS.size(), live)
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
