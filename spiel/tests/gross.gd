extends SceneTree
## Builds a full city and saves it. -- SIZE OUT MONTHS
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var size := int(a[0]); var s := Sim.new(MapMaker.make("plain", 5, .1, .1, .3, size), 5); s.money = 99999999; s.all_unlocked = true; s.disasters = false
	for x in range(0, size - 40, 42): for y in range(0, size - 40, 42):
		s.apply(s.plan("grid", Sim.at(x, y), Sim.at(mini(x + 42, size - 1), mini(y + 42, size - 1)), {"gap": 6})); var n := 0
		for u in range(x, x + 42, 7): for v in range(y, y + 42, 7):
			n += 1
			if n in [8, 22]: s.apply(s.plan("fusion", Sim.at(mini(u + 3, size - 3), mini(v + 3, size - 3)), Sim.at(mini(u + 3, size - 3), mini(v + 3, size - 3))))
			else: s.apply(s.plan("zone", Sim.at(u, v), Sim.at(mini(u + 7, size - 1), mini(v + 7, size - 1)), {"zone": [2, 5, 2, 3][n % 4]}))
	var sum := {}; var top := {}; var began := Time.get_ticks_msec(); var months := 0
	while months < int(a[2]) and Time.get_ticks_msec() - began < 50000:
		months += 1
		for d in 25:
			s.caps = [999999, 999999, 999999, 9999]; var t := Time.get_ticks_usec(); s.tick(); t = Time.get_ticks_usec() - t
			if months > int(a[2]) - 8: sum[d] = sum.get(d, 0) + t; top[d] = maxi(top.get(d, 0), t)
	s.save(a[1]); print("size ", size, " months ", months, " people ", s.residents(), " worst ms per day ", top.keys().map(func(k): return "%d:%d" % [k, top[k] / 1000])); quit()
