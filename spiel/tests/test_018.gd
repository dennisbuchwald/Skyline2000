extends SceneTree
## Satisfaction moves people, and advice names the real cause.
var bad := 0
func check(n: String, ok: bool, info = "") -> void: bad += int(not ok); print("PASS " if ok else "FAIL ", n, "  ", info)
func _init() -> void:
	var s := Sim.new(MapMaker.make("plain", 3, .1, .2, .3, 64), 1); check("start lies on a small map", s.start > 0 and s.start < 4096 and not s.wet[s.start], s.start)
	s = Sim.new(MapMaker.make("plain", 3, 0, 0, 0, 128), 1); s.money = 100000; s.disasters = false; var p := func(a, b): return Sim.at(a, b)
	s.units = [400, 60, 80, 20]; s.approval = 30; check("anger costs people", s.mood_pull() == -200.0, s.mood_pull()); s.approval = 78; check("the middle is quiet", s.mood_pull() == 0.0); s.approval = 95; check("joy draws people", s.mood_pull() == 30.0, s.mood_pull())
	s.units = [150, 0, 0, 0]; s.approval = 10; check("a village is spared", s.mood_pull() == 0.0)
	s.units = [200, 60, 80, 20]; s.apply(s.plan("road", p.call(50, 50), p.call(60, 50))); s.apply(s.plan("zone", p.call(51, 51), p.call(59, 52), {"zone": 1})); s.apply(s.plan("gas", p.call(52, 48), p.call(52, 48))); s.apply(s.plan("tower", p.call(90, 90), p.call(90, 90))); s.apply(s.plan("gas", p.call(100, 100), p.call(100, 100)))
	for d in 60: s.tick()
	s.units = [200, 60, 80, 20]; s.reached = 2; s._power(); s._water(); s._hints(); var said := s.feed.map(func(e): return e.key)
	check("lonely tower is found", s.idle_water >= 0 and "dry" in said and "water" not in said, [s.idle_water, said]); check("lonely plant is found", "lonely" in said)
	s.apply(s.plan("tower", p.call(56, 49), p.call(56, 49))); s.apply(s.plan("road", p.call(60, 50), p.call(90, 91))); s._water(); check("connected again", s.idle_water < 0 and s.water_max == 600, [s.idle_water, s.water_max])
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit()
