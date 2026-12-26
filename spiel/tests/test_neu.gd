extends SceneTree
## Checks for services, transit, hills, money tools and disasters.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func flat() -> Dictionary:
	var row := []; row.resize(128); row.fill(4); var zero := row.duplicate(); zero.fill(0); var d := {"LAND": [], "WATER": [], "XTER": [], "BAUM": []}
	for a in 128: # river at b = 100, a one step hill from a = 60 on
		var h := row.duplicate(); h.fill(4 if a < 61 else 5); var x := zero.duplicate(); x.fill(1 if a == 60 else 0); var w := zero.duplicate(); w[100] = 4; w[101] = 4
		d.LAND.append(h); d.XTER.append(x); d.BAUM.append(zero); d.WATER.append(w)
	return d
func city() -> Sim: var s := Sim.new(flat(), 7); s.money = 200000; s.all_unlocked = true; s.disasters = false; return s
func put(s: Sim, tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> bool: return s.apply(s.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt))
func run(s: Sim, months: int) -> void:
	for i in months * 25: s.tick()
func broken(s: Sim) -> int:
	var n := 0
	for i in 16384:
		var o := s.anchor[i]
		if o >= 0 and (s.anchor[o] != o or s.tile[o] != s.tile[i] or s.stage[o] != s.stage[i] or s.wet[i]): n += 1
	return n
func _init() -> void:
	var s := city()
	check("road climbs the hill", put(s, "road", 50, 50, 70, 50) and s.tile[Sim.at(60, 50)] == Sim.ROAD)
	check("plinth is priced", s.plan("gas", Sim.at(60, 53), Sim.at(60, 53)).cost == 2000 + 160, s.plan("gas", Sim.at(60, 53), Sim.at(60, 53)).cost)
	put(s, "gas", 53, 53); put(s, "zone", 58, 51, 62, 53, {"zone": 1}); put(s, "zone", 64, 51, 69, 53, {"zone": 5}); run(s, 24)
	var hill := 0
	for b in range(51, 54): hill += 1 if s.stage[Sim.at(60, b)] else 0
	check("houses grow on the slope", hill > 0, hill)
	check("rail crosses a road", put(s, "rail", 56, 45, 56, 49) and put(s, "rail", 56, 49, 56, 49) == false and put(s, "rail", 57, 46, 57, 49), "")
	var x := s.plan("rail", Sim.at(65, 47), Sim.at(65, 49)); x = s.plan("rail", Sim.at(52, 46), Sim.at(52, 56)); check("no rail through buildings", x.msg != "", x.msg)
	var c := city(); put(c, "road", 20, 20, 40, 20); check("right angle crossing", put(c, "rail", 30, 15, 30, 25) and c.tile[Sim.at(30, 20)] == Sim.CROSS_A)
	check("road stays usable on crossing", Sim.is_road(c.tile[Sim.at(30, 20)]) and Sim.is_rail(c.tile[Sim.at(30, 20)]))
	check("no rail along a road", c.plan("rail", Sim.at(33, 20), Sim.at(36, 20)).msg != ""); c.undo(); check("crossing undone", c.tile[Sim.at(30, 20)] == Sim.ROAD)
	# water
	var w := city(); put(w, "road", 10, 98, 30, 98); put(w, "gas", 12, 96); put(w, "pump", 20, 99); put(w, "pump", 25, 97); run(w, 1); w.tick(); w.tick(); w._power(); w._water()
	check("pump at the river is stronger", w.water_supply(Sim.at(20, 99)) == 165 and w.water_supply(Sim.at(25, 97)) == 75, [w.water_supply(Sim.at(20, 99)), w.water_supply(Sim.at(25, 97))])
	put(w, "zone", 15, 97, 19, 97, {"zone": 1}); run(w, 12); check("houses get water", w.watered[Sim.at(17, 97)] == 1 and w.water_use > 0, w.water_use)
	check("harbor needs a shore", w.plan("harbor", Sim.at(40, 60), Sim.at(40, 60)).msg != "" and w.plan("harbor", Sim.at(40, 98), Sim.at(40, 98)).msg == "")
	# transit: two road nets that only the metro links
	var m := city(); put(m, "road", 10, 20, 25, 20); put(m, "road", 40, 20, 55, 20); put(m, "gas", 10, 23); put(m, "gas", 55, 23); put(m, "zone", 14, 21, 24, 23, {"zone": 1}); put(m, "zone", 41, 21, 52, 23, {"zone": 5}); run(m, 24); var without: int = m.units[2]
	put(m, "metro", 20, 19); put(m, "metro", 45, 19); run(m, 36); check("metro links both parts", without == 0 and m.units[2] > 0 and m.riders > 0, [without, m.units[2], m.riders])
	var r := city(); put(r, "road", 10, 20, 25, 20); put(r, "road", 40, 20, 55, 20); put(r, "gas", 10, 23); put(r, "gas", 55, 23); put(r, "zone", 14, 21, 24, 23, {"zone": 1}); put(r, "zone", 41, 21, 52, 23, {"zone": 5}); put(r, "rail", 18, 16, 48, 16); put(r, "station", 21, 18); put(r, "station", 46, 18); run(r, 48); check("railway carries people", r.riders > 0 and r.residents() > 100, [r.residents(), r.riders])
	# money
	var f := city(); f.money = 0; check("loan", f.borrow() and f.money == 10000 and f.forecast().loans == -100 * Sim.LEVELS.easy[6]); check("repay", f.repay() and f.money == 0 and f.loans.is_empty()); f.borrow(); f.borrow(); check("bank stops lending", not f.borrow())
	f.units = [500, 200, 300, 0]; f.laws.sales = true; check("law earns money", f.forecast().laws > 0, f.forecast().laws); f.laws.green = true; check("law costs money", f.forecast().laws < 0, f.forecast().laws)
	f.money = 9000; put(f, "police", 30, 30); f.funds.police = 50; check("half budget", f.forecast().police == -50)
	# gifts
	var g := Sim.new(flat(), 3); check("villa locked at start", g.plan("villa", Sim.at(30, 30), Sim.at(30, 30)).msg != ""); g.units[0] = 250; check("villa is free once", put(g, "villa", 30, 30) and g.money == 20000 and not put(g, "villa", 40, 40)); g.undo(); check("undo gives it back", put(g, "villa", 40, 40))
	# disasters
	var d := city(); put(d, "coal", 8, 20)
	for k in 5: put(d, "road", 10, 20 + k * 7, 50, 20 + k * 7)
	put(d, "road", 10, 20, 10, 48); put(d, "road", 50, 20, 50, 48)
	for k in 4: put(d, "zone", 11, 21 + k * 7, 34, 26 + k * 7, {"zone": 2}); put(d, "zone", 35, 21 + k * 7, 49, 26 + k * 7, {"zone": 5})
	d.mend = false; run(d, 36); var before := d.residents(); d.disasters = true
	for k in ["fire", "quake", "tornado", "flood", "ufo", "quake"]: d.strike(k); run(d, 3)
	var rub := 0
	for t in d.tile: rub += 1 if Sim.is_rubble(t) else 0
	check("disasters leave rubble and no broken buildings", rub > 0 and broken(d) == 0, [before, d.residents(), rub, broken(d)])
	d.fires = {}; d.storm = {}; d.disasters = false; var fee := d.repair_cost(); check("one click repair", d.repair() and d.repair_cost() == 0 and Sim.is_road(d.tile[Sim.at(30, 27)]), fee)
	if "coal" not in d.counts: put(d, "coal", 8, 20)
	run(d, 36); check("the city rebuilds", d.residents() > before * .7, d.residents())
	d.ignite(d._random_building()); d.strike("tornado"); d.save("user://t2.sav"); var l := Sim.new(); check("save during disaster", l.restore("user://t2.sav") and l.fires == d.fires and l.storm == d.storm and l.corner == d.corner); run(l, 24); check("fire ends", l.fires.is_empty() and l.storm.is_empty(), l.fires.size())
	if FileAccess.file_exists("user://alt.sav"): var o := Sim.new(); check("old save loads", o.restore("user://alt.sav") and o.residents() > 0, o.residents()); run(o, 12); check("old save keeps running", o.residents() > 0, o.residents())
	DirAccess.remove_absolute("user://t2.sav"); print("FAILED %d" % bad if bad else "ALL PASSED"); quit(1 if bad else 0)
