extends SceneTree
## The three densities, their buildings and what they need: Godot --headless --path spiel --script res://tests/test_dichte.gd
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func put(s: Sim, tool: String, a: int, b: int, c: int, d: int, opt := {}) -> bool: return s.apply(s.plan(tool, Sim.at(a, b), Sim.at(c, d), opt))
func city() -> Sim:
	var s := Sim.new(MapMaker.make("plain", 5, .0, .0, .0, 128), 5); s.money = 900000; s.disasters = false; s.all_unlocked = true; return s
func _init() -> void:
	for z in Sim.ZONES: var k := Sim.kind_of(z); check("code %d" % z, Sim.zone_for(k, Sim.grade_of(z) if k == 0 else 0) == z and k == [0, 0, 0, 1, 2, 3][Sim.ZONES.keys().find(z)])
	check("old saves keep their meaning", [Sim.grade_of(1), Sim.grade_of(2), Sim.kind_of(5), Sim.kind_of(6), Sim.kind_of(0)] == [0, 2, 2, 2, -1])
	var art: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/atlas_alt.json")); var missing := []; var twice := []
	for k in 4:
		for g in Sim.TILES[k].size():
			for st in Sim.TILES[k][g].size():
				for t in Sim.TILES[k][g][st]:
					if not art.has("b%d" % t) and not art.has(load("res://main.gd").PLAIN.get("b%d" % t, "")): missing.append(t)
					if g and st == 1 and t in Sim.TILES[k][0][1]: twice.append(t)
	check("every building has a picture", missing.is_empty(), missing); check("village houses stay in the village", twice.is_empty(), twice)
	var s := city(); var p := s.plan("zone", Sim.at(20, 20), Sim.at(23, 23), {"zone": 1}); check("light costs 5", p.cost == 80, p.cost); s.apply(p)
	p = s.plan("zone", Sim.at(20, 20), Sim.at(23, 23), {"zone": 7}); check("light to medium costs 2", p.cost == 32, p.cost); s.apply(p)
	p = s.plan("zone", Sim.at(20, 20), Sim.at(23, 23), {"zone": 2}); check("medium to dense costs 3", p.cost == 48, p.cost); s.apply(p)
	p = s.plan("zone", Sim.at(20, 20), Sim.at(23, 23), {"zone": 1}); check("empty land goes back for nothing", p.cost == 0 and p.cells.size() == 16, p.cost); s.undo(); check("undo", s.zone[Sim.at(20, 20)] == 7)
	check("gas is enough for a small town", Sim.THINGS.gas.power >= 500 and Sim.THINGS.coal.power > 3 * Sim.THINGS.gas.power)
	# three towns grow side by side
	var c := city(); put(c, "coal", 8, 18, 8, 18); put(c, "coal", 8, 24, 8, 24); c.apply(c.plan("grid", Sim.at(12, 12), Sim.at(82, 54), {"gap": 6}))
	for x in 9:
		for y in 6: var a := 13 + x * 7; var b := 13 + y * 7; put(c, "zone", a, b, a + 5, b + 5, {"zone": Sim.zone_for([0, 0, 1 + 2 * (x % 2), 2][(x + y) % 4], x / 3)})
	for q in [[11, 14], [11, 20], [11, 26], [11, 32], [11, 38], [11, 44], [11, 48], [11, 50], [11, 16], [11, 23], [11, 29]]: put(c, "tower", q[0], q[1], q[0], q[1])
	for q in [["school", 85, 20], ["college", 85, 27], ["hospital", 85, 34], ["police", 85, 41], ["bigpark", 85, 48]]: put(c, q[0], q[1], q[2], q[1], q[2])
	for i in 25 * 12 * 8: c.tick()
	var wrong := []; var seen := [{}, {}, {}, {}, {}, {}]; var top := [0, 0, 0]; var works := 0
	for i in Sim.N * Sim.N:
		if c.anchor[i] != i or not c.stage[i] or c.state[i] != Sim.OK: continue
		var g := Sim.grade_of(c.zone[i]) if c.kind(i) == 0 else 0; var ok := c.tile[i] in c._pool(i, c.stage[i])
		if c.kind(i): seen[c.kind(i) + 2][c.tile[i]] = true; works = maxi(works, c.stage[i]); continue
		seen[g][c.tile[i]] = true; top[g] = maxi(top[g], c.stage[i])
		if not ok and wrong.size() < 9: wrong.append([c.tile[i], c.zone[i], c.stage[i]])
	check("each density grows its own houses", wrong.is_empty(), wrong); check("many looks", seen.all(func(q): return q.size() > 5), seen.map(func(q): return q.size())); check("light stays low, dense grows tall", top[0] == 1 and top[1] <= 3 and top[2] >= 2 and works >= 3, [top, works])
	# a finished village becomes a skyline
	for x in 3:
		for y in 6: var a := 13 + x * 7; var b := 13 + y * 7; put(c, "zone", a, b, a + 5, b + 5, {"zone": Sim.zone_for([0, 0, 1 + 2 * (x % 2), 2][(x + y) % 4], 2)})
	for i in 25 * 12 * 5: c.tick()
	var left := 0; var all := 0
	for i in Sim.N * Sim.N:
		if c.anchor[i] == i and c.stage[i] == 1 and c.kind(i) == 0 and i / Sim.N < 34: all += 1; left += int(c.tile[i] in Sim.TILES[c.kind(i)][0][1])
	check("old houses give way", left * 4 < maxi(all, 1), [left, all]); check("power is counted by height", c.power_use > 0 and Sim.NEED[4] > Sim.NEED[1], c.power_use)
	c.save("user://dichte.sav"); var r := Sim.new(); check("save and load", r.restore("user://dichte.sav") and r.zone == c.zone and r.tile == c.tile and r.residents() == c.residents(), c.residents()); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://dichte.sav"))
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit(bad)
