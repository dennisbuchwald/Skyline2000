extends SceneTree
## Checks for motorways and ramps.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func flat() -> Dictionary:
	var row := []; row.resize(128); row.fill(4); var zero := row.duplicate(); zero.fill(0); var d := {"LAND": [], "WATER": [], "XTER": [], "BAUM": []}
	for a in 128: # river at b = 100
		var w := zero.duplicate(); w[100] = 4; w[101] = 4; d.LAND.append(row); d.XTER.append(zero); d.BAUM.append(zero); d.WATER.append(w)
	return d
func city(seed_ := 7) -> Sim: var s := Sim.new(flat(), seed_); s.money = 900000; s.all_unlocked = true; s.disasters = false; return s
func why(s: Sim, tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> String: return s.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt).msg
func put(s: Sim, tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> bool: return s.apply(s.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt))
func run(s: Sim, months: int) -> void:
	for i in months * 25: s.tick()
func state(s: Sim) -> Array: return [s.tile.duplicate(), s.zone.duplicate(), s.high.duplicate(), s.money]
func towns(s: Sim) -> void: # homes left, industry far right, no road between
	for x in [10, 70]: put(s, "road", x, 30, x + 14, 30); put(s, "gas", x + 2, 33); put(s, "road", x + 11, 27, x + 11, 30)
	put(s, "zone", 14, 31, 24, 33, {"zone": 1}); put(s, "zone", 14, 27, 24, 29, {"zone": 1}); put(s, "zone", 74, 31, 84, 33, {"zone": 5}); put(s, "zone", 74, 27, 84, 29, {"zone": 5})
func _init() -> void:
	var s := city(); s.all_unlocked = false; check("needs points", why(s, "highway", 20, 20, 30, 20) != ""); s.all_unlocked = true
	put(s, "road", 25, 10, 25, 30); put(s, "rail", 31, 10, 31, 30); put(s, "tree", 40, 20); var before := state(s)
	var p := s.plan("highway", Sim.at(20, 20), Sim.at(49, 21)); check("price per block", p.cost == 15 * 100, p.cost)
	check("built above road and rail", s.apply(p) and s.over(Sim.at(25, 20)) and s.tile[Sim.at(25, 20)] == Sim.ROAD and s.tile[Sim.at(31, 21)] == Sim.RAIL and s.tile[Sim.at(40, 20)] == 0)
	var after := state(s); s.undo(); check("undo", state(s) == before); s.redo(); check("redo", state(s) == after)
	check("not twice", why(s, "highway", 20, 20, 49, 21) != ""); check("nothing below but ways", why(s, "gas", 40, 20) != "" and why(s, "zone", 40, 20, 41, 21, {"zone": 1}) != "" and put(s, "road", 40, 15, 40, 26))
	check("water can be crossed", put(s, "highway", 60, 90, 60, 110)); check("not through buildings", put(s, "gas", 60, 60) and why(s, "highway", 60, 50, 60, 70) != "")
	# ramps
	check("ramp needs a motorway", why(s, "ramp", 80, 80) != ""); check("ramp needs a road", why(s, "ramp", 45, 19) == "Braucht eine Straße davor", why(s, "ramp", 45, 19)); check("not on the road below", why(s, "ramp", 25, 19) != "", why(s, "ramp", 25, 19))
	check("ramp adds its road", put(s, "ramp", 26, 19) and s.tile[Sim.at(26, 19)] == Sim.RAMP + 3 and s.tile[Sim.at(26, 18)] == Sim.ROAD); check("ramp opens at its foot only", s.linked(Sim.at(26, 18), 3) and not s.linked(Sim.at(25, 19), 0) and not s.linked(Sim.at(26, 19), 1))
	check("rail avoids ramps", why(s, "rail", 22, 19, 30, 19) != ""); check("no hill under a ramp", why(s, "raise", 26, 19) != ""); check("no motorway on a ramp", why(s, "highway", 26, 18, 30, 18) != "")
	before = state(s); check("bulldozer takes the top first", put(s, "doze", 25, 20) and not s.over(Sim.at(25, 20)) and s.tile[Sim.at(25, 20)] == Sim.ROAD and s.over(Sim.at(23, 20)) and s.over(Sim.at(27, 20)))
	s.undo(); check("bulldozer undone", state(s) == before); put(s, "doze", 26, 20); check("ramp goes with its motorway", s.tile[Sim.at(26, 19)] == 0, s.tile[Sim.at(26, 19)]); s.undo()
	put(s, "raise", 40, 24, 46, 30); put(s, "raise", 41, 25, 45, 29); check("deck stays above hills", put(s, "highway", 42, 22, 42, 40) and range(128 * 128).all(func(i): return not s.over(i) or s.deck_at(i / 128, i % 128) >= s.corners_of(i)[0] + .89))
	# traffic: two towns that only the motorway links
	var a := city(); towns(a); run(a, 24); var without: int = a.units[2]
	check("motorway with ramps", put(a, "highway", 20, 24, 83, 24) and put(a, "ramp", 21, 26) and put(a, "ramp", 81, 26))
	run(a, 36); var used := 0
	for v in a.way_traffic: used = maxi(used, v)
	check("people commute on it", without == 0 and a.units[2] > 0 and used > 0, [without, a.units, used]); check("it costs upkeep", a.forecast().roads < -20, a.forecast().roads)
	check("no link to outside yet", a.way_links == 0 and a.caps[2] == 1500); put(a, "highway", 83, 24, 127, 24); run(a, 2); check("outside link lifts the industry cap", a.way_links == 1 and a.caps[2] == 3000, a.caps)
	# relief: same city with and without
	var jams := []
	for n in 2:
		var sum := 0
		for seed_ in [3, 4, 5]:
			var c := city(seed_); towns(c); put(c, "road", 24, 30, 70, 30); put(c, "zone", 74, 34, 84, 36, {"zone": 5})
			if n: put(c, "highway", 26, 24, 69, 24); put(c, "road", 28, 27, 28, 30); put(c, "road", 66, 27, 66, 30); put(c, "ramp", 28, 26); put(c, "ramp", 66, 26)
			run(c, 48)
			for x in range(35, 60): sum += c.traffic[Sim.at(x, 30)]
		jams.append(sum)
	check("it takes cars off the road", jams[1] < jams[0], jams)
	# saving
	var f := "user://test_autobahn.sav"; a.save(f); var l := city(); put(l, "highway", 2, 60, 20, 60); check("saved and loaded", l.restore(f) and l.high == a.high and l.way_traffic == a.way_traffic); run(l, 3); DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	var power := city(); put(power, "gas", 20, 20); put(power, "road", 22, 20, 25, 20); put(power, "highway", 26, 20, 60, 20); put(power, "road", 62, 20, 70, 20); put(power, "zone", 64, 21, 66, 22, {"zone": 1}); run(power, 1); power._power(); check("it carries power", power.powered[Sim.at(65, 21)] == 1)
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit(bad)
