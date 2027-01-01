extends SceneTree
## Rules of 0.14: upkeep of a big town, quiet and main streets, rubbish.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func flat() -> Dictionary:
	var row := []; row.resize(128); row.fill(4); var zero := row.duplicate(); zero.fill(0); var d := {"LAND": [], "WATER": [], "XTER": [], "BAUM": []}
	for a in 128:
		var h := row.duplicate(); h.fill(4 if a < 61 else 5); var x := zero.duplicate(); x.fill(1 if a == 60 else 0); var w := zero.duplicate(); for b in range(100, 112): w[b] = 4
		d.LAND.append(h); d.XTER.append(x); d.BAUM.append(zero); d.WATER.append(w)
	return d
func city() -> Sim: var s := Sim.new(flat(), 7); s.money = 500000; s.all_unlocked = true; s.disasters = false; return s
func put(s: Sim, tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> bool: return s.apply(s.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt))
func run(s: Sim, months: int) -> void: for i in months * 25: s.tick()
func town() -> Sim: # homes on the left, work and shops on the right, one street between them
	var s := city(); put(s, "road", 8, 20, 50, 20); put(s, "road", 8, 26, 50, 26); put(s, "road", 8, 20, 8, 26); put(s, "road", 50, 20, 50, 26); put(s, "gas", 10, 29); put(s, "gas", 14, 29); put(s, "gas", 18, 29); put(s, "tower", 24, 28); put(s, "tower", 27, 28); put(s, "tower", 30, 28)
	put(s, "zone", 9, 21, 28, 25, {"zone": 1}); put(s, "zone", 30, 21, 37, 25, {"zone": 3}); put(s, "zone", 38, 21, 49, 25, {"zone": 5}); put(s, "zone", 9, 15, 34, 19, {"zone": 1}); return s
func full(k: int, a: int, b: int, n: int, s: Sim) -> void: # n houses in a row
	for x in n: var i := Sim.at(a + x, b); s.zone[i] = 1; s._put(i, 1, Sim.OK)
func _init() -> void:
	var p := func(a: int, b: int) -> int: return Sim.at(a, b)
	# upkeep
	var u := city(); u.units = [1000, 0, 0, 0]; check("nothing up to 10,000", u.forecast().city == 0); u.units = [3500, 0, 0, 0]; var f := u.forecast(); check("200 per 1,000 above", f.city == -5000, f.city)
	var sum := 0
	for k in f: if k != "total": sum += f[k]
	check("total adds up", absi(sum - f.total) <= 1, [sum, f.total])
	# streets
	var s := city(); var m := s.money; check("quiet", put(s, "quiet", 10, 10, 20, 10) and s.tile[p.call(15, 10)] == Sim.QUIET and s.money == m - 165, m - s.money); m = s.money
	check("main", put(s, "main", 10, 14, 20, 14) and s.tile[p.call(15, 14)] == Sim.MAIN and s.money == m - 660, m - s.money)
	put(s, "road", 10, 10, 10, 14); put(s, "road", 20, 10, 20, 14); check("a crossing keeps its kind", s.tile[p.call(10, 14)] == Sim.MAIN and s.tile[p.call(20, 10)] == Sim.QUIET and s.tile[p.call(20, 12)] == Sim.ROAD)
	s._find_goals(); s.flow.weigh(s); check("connected", s.flow.way(s, p.call(10, 12), p.call(20, 12)).size() > 5); check("drivers prefer the main street", p.call(15, 14) in s.flow.way(s, p.call(10, 12), p.call(20, 12)))
	m = s.money; check("road becomes main", put(s, "main", 20, 10, 20, 14) and s.tile[p.call(20, 12)] == Sim.MAIN, s.money - m); s.undo(); check("undo", s.tile[p.call(20, 12)] == Sim.ROAD and s.money == m)
	check("main becomes quiet", put(s, "quiet", 12, 14, 18, 14) and s.tile[p.call(15, 14)] == Sim.QUIET); check("quiet becomes road", put(s, "road", 12, 14, 18, 14) and s.tile[p.call(15, 14)] == Sim.ROAD)
	put(s, "oneway", 12, 14, 18, 14); put(s, "main", 12, 14, 18, 14); check("one way stays", s.lane[p.call(15, 14)] > 0 and s.tile[p.call(15, 14)] == Sim.MAIN); check("bridge", put(s, "main", 20, 98, 20, 114) and s.tile[p.call(20, 105)] == Sim.MAIN and s.wet[p.call(20, 105)] == 1)
	check("rail crosses", s.plan("rail", p.call(15, 5), p.call(15, 9)).msg == ""); s.traffic.fill(0); var w: PackedInt32Array = s.flow.way(s, p.call(10, 14), p.call(20, 14)); s.flow.drive(s, w, 10, "car"); check("a main street holds more", s.traffic[p.call(15, 14)] < s.traffic[p.call(10, 14)] + 1, s.traffic[p.call(15, 14)])
	# rubbish: a village needs nothing, a town does
	var t := town(); run(t, 44)
	for n in 24: if t.residents() < Sim.MESSY: run(t, 1) # growth is random, some towns need longer
	check("town", t.residents() >= Sim.MESSY, t.residents()); run(t, 24); check("without a place it piles up", t.litter > .3, t.litter); var fed: Array = t.feed.filter(func(q): return q.key == "dump"); check("message with a place", fed.size() > 0 and fed[0].cell >= 0, fed)
	check("map is red", t.trash_mark(t.litter_at) == 5); var sad := t.approval; put(t, "road", 50, 26, 56, 26); check("dump", put(t, "dump", 54, 28), t.plan("dump", p.call(54, 28), p.call(54, 28)).msg); run(t, 9); check("the carts clean up", t.litter < .1, [t.litter, t.haul_max]); check("people like it", t.approval >= sad, [sad, t.approval])
	check("carts drive", t.flow.routes.any(func(q): return q.k == "waste")); check("map is green", t.flow.homes.size() > 0 and Array(t.flow.homes).filter(func(i): return t.trash_mark(i) == 7).size() > t.flow.homes.size() * .8, t.trash_mark(t.flow.homes[0]))
	put(t, "doze", 51, 26); run(t, 26); check("cut off: rubbish comes back", t.litter > .3 and t.litter_note().begins_with("Von der Deponie"), [t.litter, t.litter_note(), t.residents(), t.approval, t.complaints])
	t.save("user://test14.sav"); var o := city(); o.restore("user://test14.sav"); check("saved", o.litter == t.litter and o.trash == t.trash and o.tile == t.tile)
	put(t, "road", 50, 26, 56, 26); t.units[0] = 3000; check("incinerator makes power", put(t, "burn", 58, 24, 58, 24) and t.supply(p.call(57, 23)) >= 0); run(t, 2); var b: Array = t.sites("burn"); check("power from rubbish", b.size() == 1 and t.supply(b[0]) > 30, [b, b and t.supply(b[0])]); check("room", t.waste_room() == 37000, t.waste_room())
	t.funds.health = 50; check("half the money, half the carts", t.waste_room() == 18500, t.waste_room())
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit()
