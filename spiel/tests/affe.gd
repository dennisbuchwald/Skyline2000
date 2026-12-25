extends SceneTree
## Builds nonsense at random and checks that the city stays sound. -- SEED SECONDS [SAVE]
var s: Sim; var r := RandomNumberGenerator.new(); var bad := {}; var did := {}; var last := ""
func fail(n: String, info = "") -> void:
	if not bad.has(n): bad[n] = [0, "%s | day %d after %s" % [info, s.day, last]]
	bad[n][0] += 1
func sound() -> void:
	for i in Sim.N * Sim.N:
		var o := s.anchor[i]; var t := s.tile[i]
		if o >= 0:
			if s.anchor[o] != o: fail("anchor points to a cell without building", [i, o, t]); continue
			var z := s.side(o); var x := i / Sim.N - o / Sim.N; var y := i % Sim.N - o % Sim.N
			if x < 0 or y < 0 or x >= z or y >= z: fail("cell outside of its building", [i, o, z, t])
			if o == i:
				if o / Sim.N + z > Sim.N or o % Sim.N + z > Sim.N: fail("building leaves the map", [o, z])
				else: for u in z: for v in z: if s.anchor[o + u * Sim.N + v] != o: fail("building with a hole", [o, z, u, v, t, s.stage[o]])
				if s.stage[o] and not s.zone[o]: fail("house without area", [o, t])
			if s.wet[i] and s.thing_at(o) == "" : fail("house in water", [i, o, t])
		elif s.stage[i]: fail("stage without building", [i, t])
		if s.zone[i] and not Sim.ZONES.has(s.zone[i]): fail("unknown area", s.zone[i])
		if s.zone[i] and (Sim.is_road(t) or Sim.is_rail(t)): fail("area below a street", [i, t, s.zone[i]])
		if s.lane[i] and not Sim.is_road(t): fail("lane without street", [i, t, s.lane[i]])
		if s.district[i] > s.districts.size(): fail("unknown quarter", [i, s.district[i]])
	if s.residents() < 0 or s.approval < 0 or s.approval > 100 or is_nan(s.eq) or is_nan(s.health) or is_nan(s.guests) or s.guests < 0: fail("impossible number", [s.residents(), s.approval, s.eq, s.health, s.guests])
	for l in s.lines: for q in l.stops: if q < 0 or q >= Sim.N * Sim.N: fail("stop outside")
func count() -> void: # right after the census
	var units := [0, 0, 0, 0]
	for i in Sim.N * Sim.N: if s.anchor[i] == i and s.stage[i] and s.zone[i] and s.state[i] == Sim.OK: units[s.kind(i)] += s.crowd(i)
	if units != Array(s.units): fail("wrong count of people", [units, s.units])
func cell() -> int: return Sim.at(r.randi_range(0, Sim.N - 1), r.randi_range(0, Sim.N - 1)) if r.randf() < .3 else Sim.at(clampi(focus.x + r.randi_range(-22, 22), 0, Sim.N - 1), clampi(focus.y + r.randi_range(-22, 22), 0, Sim.N - 1))
var focus := Vector2i(60, 60)
func picture() -> Array: return [s.tile.duplicate(), s.zone.duplicate(), s.anchor.duplicate(), s.stage.duplicate(), s.level.duplicate(), s.district.duplicate(), s.wet.duplicate(), s.corner.duplicate(), s.high.duplicate(), s.lane.duplicate(), s.slope.duplicate(), s.money]
const NAMES := ["tile", "zone", "anchor", "stage", "level", "district", "wet", "corner", "high", "lane", "slope", "money"]
func differ(a: Array, b: Array) -> Array:
	var o := []
	for n in a.size(): if a[n] != b[n]: o.append(NAMES[n]); if a[n] is not int: for i in a[n].size(): if a[n][i] != b[n][i]: o.append([i, a[n][i], b[n][i]]); break
	return o
func _init() -> void:
	var a := OS.get_cmdline_user_args(); r.seed = int(a[0]); seed(int(a[0])); var size: int = [128, 128, 64, 256][r.randi() % 4]; if a.size() > 2: size = 128
	s = Sim.new(MapMaker.make(["plain", "islands", "river", "hills"][r.randi() % 4], int(a[0]), r.randf(), r.randf(), r.randf(), size), int(a[0])); if a.size() > 2: s.restore(a[2])
	s.all_unlocked = true; s.money = 500000; focus = Vector2i(s.start / Sim.N, s.start % Sim.N)
	var tools: Array = Sim.THINGS.keys() + Sim.SHAPING
	for q in ["road", "road", "road", "quiet", "main", "avenue", "rail", "line", "zone", "zone", "zone", "zone", "zone", "tree", "park", "district", "doze", "doze", "move", "move", "grid", "round", "tunnel", "oneway", "buslane", "highway", "ramp", "ramp"]: for g in 2: tools.append(q)
	s.districts = [{"name": "A", "quiet": false, "relief": false}, {"name": "B", "quiet": true, "relief": true}]
	var began := Time.get_ticks_msec(); var steps := 0
	while Time.get_ticks_msec() - began < int(a[1]) * 1000:
		steps += 1; if s.money < 100000: s.money = 500000
		if r.randf() < .02: focus = Vector2i(r.randi_range(0, Sim.N - 1), r.randi_range(0, Sim.N - 1))
		var w := r.randf()
		if w < .62:
			var t: String = tools[r.randi() % tools.size()]; var from := cell(); var to := from if r.randf() < .3 else cell(); var opt := {}
			if t == "zone": opt.zone = Sim.ZONES.keys()[r.randi() % Sim.ZONES.size()]
			if t == "district": opt.id = r.randi_range(0, 2)
			if t == "grid": opt.gap = r.randi_range(3, 8)
			if r.randf() < .1: opt.fill = true
			if t in ["oneway", "buslane"] and r.randf() < .2: opt.off = true
			if t == "move" and r.randf() < .8: for g in 200: var c := cell(); if s.anchor[c] >= 0 and not s.stage[s.anchor[c]]: from = c; break
			last = "%s %d %d %s" % [t, from, to, opt]; var before := picture(); var p := s.plan(t, from, to, opt)
			if differ(before, picture()): fail("plan changes the city: " + t, differ(before, picture()))
			if s.apply(p):
				did[t] = did.get(t, 0) + 1; var after := picture()
				if r.randf() < .25:
					if not s.undo(): fail("no undo: " + t)
					elif differ(before, picture()): fail("undo differs: " + t, differ(before, picture()))
					if not s.redo(): fail("no redo: " + t)
					elif differ(after, picture()): fail("redo differs: " + t, differ(after, picture()))
		elif w < .67: last = "undo"; for g in r.randi_range(1, 5): s.undo()
		elif w < .69: last = "redo"; s.redo()
		elif w < .72: last = "strike"; s.strike(["fire", "storm", "quake", "flood", "ufo", "tornado", "meteor", "monster"][r.randi() % 8])
		elif w < .74: 
			last = "extend"; var g := 0
			while g < 100 and not s.extend(maxi(0, s.anchor[cell()])): g += 1
		elif w < .76: 
			last = "line"; var st := []
			for g in 400:
				var c := cell()
				if Sim.is_road(s.tile[c]) and st.size() < 4: st.append(c)
			if s.add_line(["bus", "tram", "metro"][r.randi() % 3], st): did.line = did.get("line", 0) + 1
		elif w < .77 and s.lines: last = "drop"; s.drop_line(r.randi() % s.lines.size())
		elif w < .79: last = "money"; s.borrow() if r.randf() < .5 else s.repay(); s.tax[r.randi() % 4] = r.randi_range(0, 20); s.laws[s.LAWS.keys()[r.randi() % s.LAWS.size()]] = r.randf() < .5; s.funds[s.funds.keys()[r.randi() % 5]] = r.randi_range(0, 120)
		elif w < .80: last = "repair"; s.repair()
		elif w < .81:
			last = "treaty"; s.sign_treaty(r.randi() % 4, s.TREATIES.keys()[r.randi() % s.TREATIES.size()])
			for q in s.quests: if r.randf() < .5: Life.accept(s, q)
		elif w < .82:
			last = "save"; s.find_exits() # counted once a month, loading does it at once
			var f := "user://affe%s.sav" % a[0]; var before := picture(); s.save(f); var b := Sim.new({}, 1); if not b.restore(f): fail("cannot load")
			var old := s; s = b; if differ(before, picture()): fail("loaded city differs", differ(before, picture()))
			for k in Sim.SAVED: if old.get(k) != s.get(k): fail("lost while loading: " + k)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
		else: last = "days"; for g in r.randi_range(1, 30):
				var hot := not s.fires.is_empty(); s.tick(); if s.day % 25 == 22 and not hot and not s.fires and not s.storm: count()
		if steps % 12 == 0: sound()
	print("seed ", a[0], " size ", size, " steps ", steps, " day ", s.day, " people ", s.residents(), " did ", did)
	for k in bad: print("  BAD ", k, " x", bad[k][0], "  ", bad[k][1])
	if not bad: print("  ALL PASSED")
	quit()
