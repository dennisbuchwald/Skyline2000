extends SceneTree
## Traffic grows with the town: a small one stays free, a bottleneck still jams, and every remedy helps.
var bad := 0
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func flat() -> Dictionary: return MapMaker.make("plain", 3, 0, 0, 0)
func put(s: Sim, tool: String, a: int, b: int, c := -1, d := -1, opt := {}) -> bool:
	var p := s.plan(tool, Sim.at(a, b), Sim.at(c if c >= 0 else a, d if d >= 0 else b), opt); var ok := s.apply(p)
	if not ok: print("refused ", tool, " ", a, " ", b, " ", p.msg)
	return ok
func jams(s: Sim) -> int: return Array(s.traffic).filter(func(v): return v > Flow.JAM).size()
## Homes on one side, work on the other, a single street between them.
func town(link: String, homes: int) -> Sim:
	var s := Sim.new(flat(), 7); s.disasters = false; s.money = 900000; s.rich = true; s.all_unlocked = true
	for k in homes + 1: put(s, "road", 20 + k * 5, 20, 20 + k * 5, 40)
	put(s, "road", 20, 40, 20 + homes * 5, 40); put(s, "road", 20, 20, 20 + homes * 5, 20)
	for k in homes: put(s, "zone", 21 + k * 5, 21, 24 + k * 5, 39, {"zone": 1})
	put(s, link, 30, 40, 30, 60)
	for k in 3: put(s, "road", 20, 60 + k * 5, 45, 60 + k * 5)
	put(s, "road", 20, 60, 20, 70); put(s, "road", 45, 60, 45, 70)
	for k in 2: put(s, "zone", 21, 61 + k * 5, 44, 64 + k * 5, {"zone": 5 if k else 3})
	put(s, "coal", 48, 63); put(s, "tower", 16, 20)
	for n in 25 * 72: s.tick()
	print(s.guide(), " power ", s.power_use, "/", s.power_max, " demand ", s.demand, " money ", s.money)
	return s
func _init() -> void:
	var s := town("main", 5); check("the small town lives", s.residents() > 700, s.residents()); check("a small town with main streets has no jam", jams(s) <= 2, [jams(s), Array(s.traffic).max()])
	var most := func(x: Sim): return range(42, 58).map(func(a): return x.traffic[Sim.at(30, 0) + a]).max() # on the link
	var o := town("road", 9); check("a plain street as the only link still jams", jams(o) > 2, [o.residents(), jams(o), most.call(o)])
	var f := Flow
	check("commuters grow with the town", f.commuters(2000, 5) < f.commuters(10000, 5) and f.commuters(10000, 5) < f.commuters(60000, 11), [f.commuters(2000, 5), f.commuters(10000, 5), f.commuters(60000, 11)])
	# a driver who looks for the way in circles is one car
	s.traffic.fill(0); s.bus_near.fill(0); s.calm.fill(0); var street := []; for x in range(22, 30): street.append(Sim.at(x, 40))
	var detour := Sim.at(22, 40)
	for n in 400: s._arrive(PackedInt32Array([detour, Sim.at(21, 40), Sim.at(22, 40), Sim.at(23, 40)]), PackedInt32Array(), 1)
	check("detours leave no traffic", s.traffic[Sim.at(21, 40)] == 0 and s.traffic[Sim.at(23, 40)] > 50, [s.traffic[Sim.at(21, 40)], s.traffic[Sim.at(23, 40)]])
	# a roundabout swallows as much as a main street
	var w := PackedInt32Array(street); s.traffic.fill(0); for n in 20: s.flow.drive(s, w, 10, "car")
	var plain := s.traffic[street[2]]; put(s, "main", 22, 40, 29, 40); s.traffic.fill(0); for n in 20: s.flow.drive(s, w, 10, "car")
	check("a main street halves it", s.traffic[street[2]] <= plain * .55, [plain, s.traffic[street[2]]])
	put(s, "round", 25, 40); var ring := Sim.at(24, 40); check("roundabout stands", Sim.is_round(s.tile[ring])); s.calm.fill(0); s.traffic.fill(0)
	for n in 20: s.flow.drive(s, PackedInt32Array([ring]), 10, "car")
	check("so does a roundabout", s.traffic[ring] <= plain * .55, s.traffic[ring])
	# advice
	var p := Sim.at(20, 30); check("advice: main street", s.jam_help(p) == "Eine Hauptstraße", s.jam_help(p)); put(s, "main", 20, 25, 20, 35); check("advice: bus", s.jam_help(p) == "Eine Buslinie", s.jam_help(p)); s.bus_near[p] = 1; check("advice: another street", s.jam_help(p) == "Eine zweite Straße", s.jam_help(p))
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit()
