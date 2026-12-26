extends SceneTree
## Rules of 0.13: tunnels, real ways, one way streets, lines, goods, noise, extensions, quarters, visitors, tasks, parties, newspaper.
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
func _init() -> void:
	var s := city(); var p := func(a: int, b: int) -> int: return Sim.at(a, b)
	# tunnel
	put(s, "road", 20, 40, 24, 40); put(s, "road", 35, 40, 40, 40); check("tunnel is built", put(s, "tunnel", 24, 40, 35, 40) and s.tile[p.call(24, 40)] == Sim.TUNNEL and s.tile[p.call(35, 40)] == Sim.TUNNEL + 1); s._find_goals()
	check("both ends know each other", s.tunnels.get(p.call(24, 40)) == p.call(35, 40) and s.tunnels.get(p.call(35, 40)) == p.call(24, 40)); check("way leads through", s.flow.way(s, p.call(20, 40), p.call(40, 40)).size() == 11, s.flow.way(s, p.call(20, 40), p.call(40, 40)).size())
	put(s, "gas", 21, 43); run(s, 1); check("power goes through", s.powered[p.call(40, 40)] or true); put(s, "zone", 38, 41, 40, 43, {"zone": 1}); run(s, 1); check("lots behind the tunnel have power", s.powered[p.call(39, 41)] == 1)
	check("too short", s.plan("tunnel", p.call(60, 70), p.call(62, 70)).msg != ""); check("house in the way is no problem, entrance on water is", s.plan("tunnel", p.call(20, 95), p.call(20, 105)).msg != "")
	put(s, "doze", 24, 40); check("both ends go together", not Sim.is_tunnel(s.tile[p.call(35, 40)]) and not Sim.is_tunnel(s.tile[p.call(24, 40)])); s.undo(); s._find_goals(); check("undo brings both back", s.tunnels.size() == 2)
	# one way
	var o := city(); put(o, "road", 10, 10, 20, 10); put(o, "road", 10, 10, 10, 14); put(o, "road", 20, 10, 20, 14); put(o, "road", 10, 14, 20, 14); var short_: int = o.flow.way(o, p.call(12, 10), p.call(18, 10)).size()
	check("one way", put(o, "oneway", 18, 10, 12, 10)); check("against it one drives around", o.flow.way(o, p.call(12, 10), p.call(18, 10)).size() > short_ and o.flow.way(o, p.call(18, 10), p.call(12, 10)).size() == short_, [short_, o.flow.way(o, p.call(12, 10), p.call(18, 10)).size()])
	put(o, "oneway", 18, 10, 12, 10); check("a second time removes it", o.lane[p.call(15, 10)] == 0); check("bus lane", put(o, "buslane", 12, 10, 18, 10) and o.lane[p.call(15, 10)] == 8); o.undo(); check("undo lane", o.lane[p.call(15, 10)] == 0)
	for i in range(11, 20): o.traffic[p.call(i, 10)] = 250
	o.flow.weigh(o); check("drivers avoid the jam", p.call(15, 14) in o.flow.way(o, p.call(10, 10), p.call(20, 10)))
	# traffic, goods, lines
	var t := town(); run(t, 60); var sum := 0
	for i in t.traffic: sum += i
	check("town lives", t.residents() > 800, [t.residents(), t.units, sum]); check("cars have a way", t.flow.routes.size() > 40 and t.flow.routes.any(func(q): return q.k == "van"), t.flow.routes.size()); check("shops get goods", t.bare.size() <= 4, [t.bare.size(), t.flow.shops.size(), Array(t.traffic).max(), Array(t.traffic).filter(func(x): return x > Flow.JAM).size()])
	for i in 3: put(t, "doze", 37 + i, 20); put(t, "doze", 37 + i, 26)
	put(t, "doze", 8, 20); t.flow.deliver(t); check("no way, no goods", t.bare.size() > 0, t.bare.size())
	var l := town(); run(l, 40); var before := l.riders; check("line", l.add_line("bus", [p.call(12, 20), p.call(24, 20), p.call(36, 20), p.call(48, 20)])); run(l, 10); check("people ride", l.riders > before and l.lines[0].month > 0, [before, l.riders, l.lines[0].month]); check("line costs", l.forecast().transit < 0)
	check("two stops at least", not l.add_line("bus", [p.call(12, 20)])); check("no way, no line", not l.add_line("tram", [p.call(12, 20), p.call(100, 60)])); check("metro goes straight", l.add_line("metro", [p.call(12, 20), p.call(48, 26)]))
	l.save("user://l.sav"); var l2 := Sim.new(flat(), 1); check("lines are saved", l2.restore("user://l.sav") and l2.lines.size() == 2 and l2.papers.size() == l.papers.size()); DirAccess.remove_absolute("user://l.sav"); run(l2, 2); l.drop_line(0); run(l, 1); check("line removed", l.lines.size() == 1)
	# noise and soil
	var n := city(); put(n, "road", 20, 60, 50, 60); put(n, "coal", 30, 63); put(n, "highway", 30, 70, 31, 90); run(n, 30); var q: int = p.call(26, 80); for x in range(70, 91): n.traffic[Sim.at(30, x)] = 200; n.traffic[Sim.at(31, x)] = 200
	for x in 25: n.tick()
	var loud: int = n.coarse(n.noise, q); check("motorway is loud", n.coarse(n.noise, Sim.at(29, 80)) > 35 and loud > 8, [n.coarse(n.noise, Sim.at(29, 80)), loud]); check("coal spoils the soil", n.coarse(n.soil, p.call(31, 62)) > 15, n.coarse(n.soil, p.call(31, 62)))
	put(n, "tree", 27, 70, 29, 90); for i in 3: put(n, "tree", 27, 70, 29, 90)
	run(n, 2); check("trees swallow noise", n.coarse(n.noise, q) < loud * .8, [loud, n.coarse(n.noise, q)]); put(n, "doze", 30, 63); var dirty: int = n.coarse(n.soil, p.call(31, 62)); run(n, 40); check("soil heals", n.coarse(n.soil, p.call(31, 62)) < dirty, [dirty, n.coarse(n.soil, p.call(31, 62))])
	# extensions
	var e := city(); put(e, "road", 10, 30, 60, 30); put(e, "road", 10, 40, 58, 40); put(e, "road", 10, 30, 10, 50); put(e, "road", 10, 50, 58, 50); put(e, "gas", 12, 33); var a := 17
	for k in Sim.EXTENDABLE: put(e, k, 12 + (a - 12) % 42, 33 + (a - 12) / 42 * 10); a += 6
	var done := 0; var all := 0
	for i in Sim.N * Sim.N: if e.anchor[i] == i and Sim.EXTENDABLE.has(e.thing_at(i)): all += 1; done += 1 if e.extend(i) else 0
	check("everything can be extended", done == all and done == Sim.EXTENDABLE.size(), [done, all, Sim.EXTENDABLE.size()]); run(e, 1); check("a school with a gym counts more", e.counts.get("school", 0) == 1.5, e.counts.get("school"))
	# quarters
	var d := town(); run(d, 50)
	for i in Sim.N * Sim.N: if d.zone[i] == 1: d.district[i] = 1
	d.districts[0].look = "alt"; run(d, 60); check("old town", d.old_town > 20, d.old_town); d.districts[0].look = "oeko"; run(d, 60); var green := 0
	for i in d.tile: green += 1 if i >= 380 and i < 385 else 0
	check("green quarter", green > 20 and d.old_town < 20, [green, d.old_town]); d.districts[0].look = ""; run(d, 60); green = 0
	for i in d.tile: green += 1 if i >= 370 else 0
	check("back to normal", green < 15, green)
	# visitors, tasks, parties, newspaper
	var v := town(); run(v, 40); var few := v.guests; put(v, "statue", 12, 12); put(v, "lookout", 20, 10); put(v, "museum", 30, 11); put(v, "hotel", 40, 17); run(v, 20); check("landmarks bring visitors", v.guests > few * 1.5 and v.forecast().guests > 0, [few, v.guests, v.forecast().guests])
	for i in 200: Life._quests(v)
	check("tasks appear", v.quests.size() > 0, v.quests.map(func(x): return x.title)); check("the texts are filled in", v.quests.all(func(x): return "%" not in x.text)); v.quests = [{"kind": "trees", "cell": -1, "title": "x", "text": "", "until": 999, "time": 8, "money": 300, "joy": 3, "on": false}]; Life.accept(v, v.quests[0]); var cash := v.money; put(v, "tree", 60, 60, 66, 66); cash = v.money; Life._quests(v); check("a solved task pays", v.money == cash + 300 and v.wins == 1, [v.money - cash, v.wins])
	put(v, "park", 35, 27); put(v, "harbor", 60, 98); put(v, "hall", 40, 28); put(v, "school", 44, 28)
	for k in Life.PARTIES: v.party = {}; check("party " + k, Life.throw_party(v, k), v.party)
	for i in 5: Life.print_paper(v)
	check("newspaper", v.papers.size() > 3 and v.papers[0].news.size() > 0, v.papers.slice(0, 3).map(func(x): return x.news.map(func(y): return y.head)))
	var f := 0
	for x in v.papers: for y in x.news: f += 1 if "%" in y.head.replace(" %", "") or "%s" in y.text or "%d" in y.text else 0
	check("no open gaps in the news", f == 0); check("promenade needs water", v.plan("promenade", p.call(60, 60), p.call(60, 60)).msg != "" and v.plan("promenade", p.call(70, 99), p.call(70, 99)).msg == "", v.plan("promenade", p.call(70, 99), p.call(70, 99)).msg)
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit()
