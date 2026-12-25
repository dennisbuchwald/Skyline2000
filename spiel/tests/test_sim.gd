extends SceneTree
## Headless checks: Godot --headless --path spiel --script res://tests/test_sim.gd
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func flat() -> Dictionary:
	var row := []; row.resize(128); row.fill(4); var zero := row.duplicate(); zero.fill(0); var d := {"LAND": [], "WATER": [], "XTER": [], "BAUM": []}
	for a in 128: d.LAND.append(row); d.XTER.append(zero); d.BAUM.append(zero); var w := zero.duplicate(); w[100] = 4; w[101] = 4; d.WATER.append(w)
	return d
func put(s: Sim, tool: String, a: int, b: int, c: int, d: int, opt := {}) -> bool: return s.apply(s.plan(tool, Sim.at(a, b), Sim.at(c, d), opt))
func town(s: Sim, power := true) -> void:
	if power: put(s, "coal", 8, 20, 8, 20)
	for r in 5: put(s, "road", 10, 20 + r * 7, 50, 20 + r * 7)
	put(s, "road", 10, 20, 10, 48); put(s, "road", 30, 20, 30, 48); put(s, "road", 50, 20, 50, 48)
	for r in 4:
		put(s, "zone", 11, 21 + r * 7, 29, 26 + r * 7, {"zone": 2})
		put(s, "zone", 31, 21 + r * 7, 39, 26 + r * 7, {"zone": 3 if r < 2 else 5}); put(s, "zone", 40, 21 + r * 7, 49, 26 + r * 7, {"zone": 5})
func run(s: Sim, months: int) -> void:
	for i in months * 25: s.tick()
func _init() -> void:
	var s := Sim.new(flat(), 5); s.money = 100000; town(s); var t := Time.get_ticks_usec(); var worst := 0
	for i in 60 * 25: var q := Time.get_ticks_usec(); s.tick(); worst = maxi(worst, Time.get_ticks_usec() - q)
	var stages := [0, 0, 0, 0, 0]; var broken := 0; var empty := 0
	for i in Sim.N * Sim.N:
		var o := s.anchor[i]
		if o == i and s.stage[i]:
			stages[s.stage[i]] += 1
			if s.state[i] == Sim.ABANDONED: empty += 1
		if o >= 0 and (s.anchor[o] != o or s.tile[o] != s.tile[i] or s.stage[o] != s.stage[i]): broken += 1
	check("town grows", s.residents() > 1000, [s.units, s.demand, stages, "empty %d" % empty])
	check("buildings consistent", broken == 0, broken)
	check("milestones and points", s.reached >= 2 and s.points > 0, [s.reached, s.points])
	check("speed", worst < 60000, "avg %d us, worst day %d us" % [(Time.get_ticks_usec() - t) / 1500, worst])
	check("dirt, value, crime move", Array(s.dirt).max() > 10 and Array(s.value).max() > 40, [Array(s.dirt).max(), Array(s.value).max(), Array(s.crime).max()])
	check("money books", s.forecast().tax > 0, s.forecast())
	print("feed: ", s.feed.map(func(f): return f.text))
	s.save("user://t.sav"); var l := Sim.new(); check("save and load", l.restore("user://t.sav") and l.tile == s.tile and l.money == s.money and l.units == s.units)
	var n := Sim.new(flat(), 5); n.money = 100000; town(n, false); run(n, 24); check("nothing grows without power", n.residents() == 0, n.units)
	var u := Sim.new(flat(), 5); var t0 := u.tile.duplicate(); var z0 := u.zone.duplicate(); town(u); var k := u.history.size(); var t1 := u.tile.duplicate(); var m1 := u.money
	for i in k: u.undo()
	check("undo exact", u.tile == t0 and u.zone == z0 and u.money == 20000, [k, u.money])
	for i in k: u.redo()
	check("redo exact", u.tile == t1 and u.money == m1)
	var g := Sim.new(flat(), 5); g.all_unlocked = true
	put(g, "zone", 20, 21, 25, 23, {"zone": 1}); put(g, "road", 18, 20, 40, 20)
	var up := g.plan("zone", Sim.at(20, 21), Sim.at(25, 23), {"zone": 2}); check("light to dense costs the difference", up.cost == 18 * 5, up.cost)
	var av := g.plan("avenue", Sim.at(18, 20), Sim.at(40, 20)); check("road to avenue", av.cost == 23 * 30 and g.apply(av), av.cost)
	g._power(); check("no plant, no power", g.powered[Sim.at(20, 21)] == 0)
	put(g, "road", 0, 20, 18, 20); g._power(); check("neighbours sell power", g.edge_road and g.powered[Sim.at(20, 21)] == 1)
	put(g, "gas", 30, 23, 30, 23); g._power(); check("surplus is sold", g.power_trade < 0 and g.forecast().trade > 0, g.power_trade)
	var o := g.anchor[Sim.at(30, 23)]; var c0 := g.supply(o); check("extension adds power", g.extend(o) and g.supply(o) == c0 * 3 / 2 and not g.extend(o))
	check("bridge", g.plan("road", Sim.at(40, 95), Sim.at(40, 105)).cost == 9 * 10 + 100)
	check("bridge must end on land", g.plan("road", Sim.at(40, 95), Sim.at(40, 100)).msg != "")
	check("locked tools stay locked", u.plan("zoo", Sim.at(60, 60), Sim.at(60, 60)).msg != "")
	put(g, "district", 20, 21, 25, 23, {"id": 1}); g.districts[0].quiet = true; put(g, "zone", 20, 21, 25, 23, {"zone": 2}); check("quiet district limits height", g.max_stage(Sim.at(20, 21)) == 2)
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit(1 if bad else 0)
