extends SceneTree
## Checks for money rules and the three levels.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func town(l: String) -> Sim: # a small working town
	var s := Sim.new(MapMaker.make("plain", 5, 0, 0, 0), 5); s.begin(l); s.disasters = false; var o := s.start; var a := o / 128; var b := o % 128
	for q in [["road", a - 10, b, a + 10, b], ["gas", a - 8, b + 3, a - 8, b + 3], ["zone", a - 4, b + 1, a + 3, b + 3, 1], ["zone", a + 4, b + 1, a + 10, b + 3, 5]]:
		var p := s.plan(q[0], Sim.at(q[1], q[2]), Sim.at(q[3], q[4]), {"zone": q[5]} if q.size() > 5 else {})
		if not s.apply(p): print("FAIL not built ", q, p.msg); bad += 1
	return s
func months(s: Sim, n: int) -> void:
	for i in n * 25: s.tick()
func _init() -> void:
	var gain := {}
	for l in Sim.LEVELS: var s := town(l); months(s, 24); gain[l] = s.tax_money(0) * 1000.0 / s.residents()
	check("taxes: easy > normal > hard", gain.easy > gain.normal and gain.normal > gain.hard, gain)
	var h := town("hard"); check("hard starts with a loan", h.loans == [3] and h.forecast().loans == -300)
	var m := town("easy"); months(m, 13); var before := m.money; var f: Dictionary = m.forecast(); for i in 25: m.tick()
	check("paid every month", absf(m.money - before - f.total / 12.0) < 30, [m.money - before, f.total / 12]); check("sum adds up", f.total == f.tax + f.laws + f.roads + f.trade + f.loans + Sim.FUNDS.keys().reduce(func(x, k): return x + f[k], 0))
	m.laws["sales"] = true; check("laws count", m.forecast().laws == m.law_money("sales"))
	# help and bankruptcy
	var e := town("easy"); months(e, 12); e.money = -100; e.tax = [0, 0, 0, 0]; months(e, 1); check("the state helps", e.money > 5000 and e.aid == 1, e.money); e.money = -100; months(e, 1); check("twice on easy", e.aid == 2); e.money = -100; months(e, 1); check("not a third time", e.money < 0 and e.aid == 2)
	var x := town("hard"); months(x, 12); x.money = -100; months(x, 1); check("no help on hard", x.money < 1000 and x.aid == 0, x.money); check("not broke yet", not x.broke); x.money = -20500; months(x, 1); check("broke", x.broke); x.fresh_start(); months(x, 1); check("fresh start", not x.broke and x.money > 4000 and x.loans.is_empty(), x.money)
	var n := town("normal"); months(n, 12); n.money = 500
	for i in 16384:
		if n.thing_at(i) == "gas" and n.anchor[i] == i: n.ruin(i); break
	months(n, 2); check("help when the only plant is gone", n.aid == 1 and n.money > 5000, n.money)
	n.save("user://test_geld.sav"); var l := Sim.new(); check("saved", l.restore("user://test_geld.sav") and l.aid == 1 and l.game_level == "normal"); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_geld.sav"))
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit(bad)
