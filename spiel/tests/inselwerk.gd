extends SceneTree
func _init() -> void:
	var s := Sim.new({}, 5); s.restore(OS.get_cmdline_user_args()[0]); print("start ", s.start / Sim.N, ",", s.start % Sim.N, " power ", s.power_use, "/", s.power_max)
	for e in s.feed: if e.key in ["lonely", "short", "dark"]: print(e.day, " ", e.key, " ", e.cell / Sim.N, ",", e.cell % Sim.N)
	for i in Sim.N * Sim.N:
		if s.anchor[i] == i and s.supply(i) > 0:
			print(s.thing_at(i), " at ", i / Sim.N, ",", i % Sim.N)
			for x in range(-6, 11):
				var l := ""
				for y in range(-9, 20): var j := Sim.at(i / Sim.N + x, i % Sim.N + y); l += "?" if j < 0 else "P" if s.anchor[j] == i else "B" if s.anchor[j] >= 0 else "#" if Sim.is_road(s.tile[j]) else "~" if s.wet[j] else "z" if s.zone[j] else "." if not s.slope[j] else "/"
				print(l)
	quit()
