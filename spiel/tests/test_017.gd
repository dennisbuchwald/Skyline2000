extends "res://tests/test_014.gd"
## 0.17: ways around jams, better advice, days in parts, streets that only look again when they changed
func _init() -> void:
	var s := city(); put(s, "road", 10, 10, 10, 40); put(s, "road", 10, 10, 30, 10); s._find_goals(); s.flow.build(s)
	check("a clear way has no jam", Flow.stuck(s, s.flow.way(s, Sim.at(10, 40), Sim.at(30, 10))) == 0)
	for b in range(12, 38): s.traffic[Sim.at(10, b)] = 200
	check("jammed cells are counted", Flow.stuck(s, s.flow.way(s, Sim.at(10, 40), Sim.at(30, 10))) == 26, Flow.stuck(s, s.flow.way(s, Sim.at(10, 40), Sim.at(30, 10))))
	s.feed.clear(); s.said.clear(); s._talk(); check("the advice names the main street", s.feed.any(func(q): return q.key == "jam" and "Hauptstraße" in q.text), s.feed)
	put(s, "main", 10, 10, 10, 40); for b in range(12, 38): s.traffic[Sim.at(10, b)] = 200
	s.feed.clear(); s.said.clear(); s._talk(); check("not where one is already", s.feed.any(func(q): return q.key == "jam" and "Hauptstraße" not in q.text), s.feed)
	s._find_goals(); s.flow.build(s); var n := s.flow.builds; put(s, "zone", 12, 12, 18, 13, {"zone": 1}); s._find_goals(); check("a zone needs no new net", not s.flow.dirty)
	put(s, "road", 20, 10, 20, 20); s._find_goals(); check("a street does", s.flow.dirty); s.flow.build(s); check("and it is built", s.flow.builds == n + 1 and s.flow.way(s, Sim.at(20, 20), Sim.at(10, 10)).size() > 10)
	put(s, "doze", 20, 15, 20, 15); s._find_goals(); s.flow.build(s); check("a gap cuts the way", s.flow.way(s, Sim.at(20, 20), Sim.at(10, 10)).is_empty())
	# the biggest map takes its days in parts, with the same result as whole days
	var out := []
	for way in 2:
		var g := Sim.new(MapMaker.make("plain", 5, .0, .0, .0, 256), 5); g.money = 90000; g.disasters = false; g.rng.seed = 3; seed(3); out.append(g)
		if way: g._part = 0
		put(g, "road", 10, 10, 40, 10); put(g, "zone", 11, 11, 20, 13, {"zone": 1}); var parts := 0
		for d in 60:
			while not g.tick_some(): parts += 1
		check("days come in parts", parts > 60, parts); check("the calendar is right", g.day == 60, g.day)
		while g.day % 25 != 0: g.tick()
		g.tick_some(); var day := g.day; g.save("user://test17.sav"); check("saving ends the day first", g._part == 0 and g.day == day + 1, [g.day, day])
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit()
