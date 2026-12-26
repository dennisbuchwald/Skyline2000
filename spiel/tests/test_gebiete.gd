extends SceneTree
## Areas open with the city, every one has its own demand, old saves keep theirs: ... --script res://tests/test_gebiete.gd [-- SAVE]
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func put(s: Sim, tool: String, a: int, b: int, c: int, d: int, opt := {}) -> bool: return s.apply(s.plan(tool, Sim.at(a, b), Sim.at(c, d), opt))
func city() -> Sim: var s := Sim.new(MapMaker.make("plain", 5, .0, .0, .0, 128), 5); s.money = 900000; s.disasters = false; return s
func open(s: Sim) -> Array: return Sim.ZONES.keys().filter(func(z): return s.zone_open(z))
func _init() -> void:
	var s := city(); check("a new city starts with three areas", open(s) == [1, 3, 5], open(s))
	s.approval = 90; s.stat = {"all": 10, "lit": 10, "wet": 10}; s.counts = {"school": 1, "college": 1}
	for q in [[500, [1, 3, 5]], [1000, [1, 7, 3, 5]], [4000, [1, 7, 3, 5, 10]], [8000, [1, 7, 2, 3, 5, 10]]]:
		s.units[0] = q[0] / 10; for n in 12: s._open_steps()
		check("%d residents" % q[0], open(s) == q[1], open(s))
	check("the news say so", s.feed.any(func(m): return "Stadthäuser" in m.text) and s.feed.any(func(m): return "Hochhäuser" in m.text), s.feed.map(func(m): return m.text))
	s.units[0] = 0; check("they stay open", open(s).size() == 6); var f := city(); f.all_unlocked = true; check("everything free", open(f).size() == 6)
	# demand per kind of home
	s = city(); s.units = [300, 100, 250, 0]; s.homes = [300, 0, 0]; s.demand[0] = 100.0; s._wishes(); check("a village only wants houses", s.wish[0] == 100.0, s.wish)
	s.opened = {7: true, 2: true}; s.units[0] = 1500; s.homes = [1500, 0, 0]; s._wishes(); check("only gardens: the rest is wanted", s.wish[1] > 400 and s.wish[2] > 100 and s.wish[0] < 0, s.wish)
	s.homes = [0, 0, 1500]; s._wishes(); check("only towers: gardens are wanted", s.wish[0] > 400 and s.wish[2] < 0, s.wish)
	s.homes = [1500, 0, 0]; s.demand[0] = -900.0; s._wishes(); check("no work, no newcomers", s.wish.max() < 0, s.wish)
	s.units[0] = 800; var small := s.home_shares(); s.units[0] = 6000; var large := s.home_shares(); check("big cities live taller", large[2] > small[2] and large[0] < small[0], [small, large])
	# offices follow schooling
	s.eq = 60; var dull := s.office_share(); s.eq = 110; check("clever people fill offices", s.office_share() > dull * 3, [dull, s.office_share()])
	# everything but homes grows with the city
	s = city(); put(s, "zone", 20, 20, 25, 25, {"zone": 5}); var at_ := []
	for r in 5: s.reached = r; at_.append(s.max_stage(Sim.at(21, 21)))
	s.opened[2] = true; at_.append(s.max_stage(Sim.at(21, 21))); check("works grow with the city", at_ == [1, 1, 2, 3, 3, 4], at_)
	# a whole town with all six areas
	s = city(); s.all_unlocked = true; put(s, "coal", 10, 18, 10, 18); s.apply(s.plan("grid", Sim.at(12, 12), Sim.at(54, 47), {"gap": 6}))
	for x in 6: for y in 5: var a := 13 + x * 7; var b := 13 + y * 7; put(s, "zone", a, b, a + 5, b + 5, {"zone": [1, 7, 2, 3, 5, 10][(x + y * 2) % 6]})
	for i in 25 * 12 * 8: s.tick()
	check("all six live", s.homes.min() > 0 and s.units.min() > 0, [s.homes, s.units]); var dirty := 0
	for i in Sim.N * Sim.N: if s.zone[i] and s.anchor[i] >= 0 and s.stage[i] and s.tile[i] < 0: dirty += 1
	var words := {}; for z in Sim.ZONES: words[Sim.ZONES[z][0]] = [int(s.want(z)), s.wish_note(z)]
	print(words); s.save("user://g.sav"); var l := Sim.new(); check("save and load", l.restore("user://g.sav") and l.homes == s.homes and l.zone == s.zone and l.tax.size() == 4, [l.homes, s.homes])
	# a city from before
	var d: Dictionary = FileAccess.open("user://g.sav", FileAccess.READ).get_var(); d.erase("opened"); d.erase("steps"); d.erase("homes"); d.all_unlocked = false; d.reached = 1
	for k in ["tax", "demand", "units", "units_relief", "caps"]: d[k].pop_back()
	for i in d.zone.size(): d.zone[i] = {3: 8, 10: 4, 5: 6}.get(d.zone[i], d.zone[i])
	var w := FileAccess.open("user://g.sav", FileAccess.WRITE); w.store_var(d); w.close(); var o := Sim.new(); check("old city loads", o.restore("user://g.sav") and o.zone == s.zone and o.units == s.units, [o.units, s.units]); check("and keeps its areas", open(o).size() == 6, open(o))
	for i in 25 * 24: o.tick()
	check("and lives on", o.residents() > s.residents() * .7, [s.residents(), o.residents()]); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://g.sav"))
	var arg := OS.get_cmdline_user_args()
	if arg:
		var r := Sim.new(); check("real save", r.restore(arg[0]), arg[0]); var p := r.residents(); print(open(r), r.units, r.homes); for i in 25 * 24: r.tick()
		check("two years later", r.residents() > p * .7, [p, r.residents(), r.units, r.demand, r.wish])
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit(bad)
