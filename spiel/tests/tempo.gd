extends SceneTree
## Time per day of a full city: ... --script res://tests/tempo.gd -- SIZE
func _init() -> void:
	var size := int(OS.get_cmdline_user_args()[0]); var s := Sim.new(MapMaker.make("plain", 5, .1, .1, .3, size), 5); s.money = 99999999; s.all_unlocked = true; s.disasters = false
	for a in range(0, size - 40, 42): for b in range(0, size - 40, 42):
		s.apply(s.plan("grid", Sim.at(a, b), Sim.at(a + 42, b + 42) if Sim.at(a + 42, b + 42) >= 0 else Sim.at(a + 35, b + 35), {"gap": 6}))
		var n := 0
		for x in range(a, a + 42, 7): for y in range(b, b + 42, 7):
			n += 1
			if n in [8, 22]: s.apply(s.plan("fusion", Sim.at(mini(x + 3, size - 3), mini(y + 3, size - 3)), Sim.at(mini(x + 3, size - 3), mini(y + 3, size - 3))))
			else: s.apply(s.plan("zone", Sim.at(x, y), Sim.at(mini(x + 7, size - 1), mini(y + 7, size - 1)), {"zone": [2, 5, 2, 3][n % 4]}))
	var sum := {}; var top := {}
	for d in 25 * 60:
		s.caps = [999999, 999999, 999999, 1000]; var t := Time.get_ticks_usec(); var k := s.day % 25; s.tick(); t = Time.get_ticks_usec() - t
		if d > 25 * 40: k = 5 if k > 5 and k < 19 else k; sum[k] = sum.get(k, 0) + t; top[k] = maxi(top.get(k, 0), t)
	var all := 0; for k in sum: all += sum[k]
	print("size ", size, " residents ", s.residents(), " mean day ", all / 475, " us, worst per day of month ", top); quit()
