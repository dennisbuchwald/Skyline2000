extends SceneTree
func _init() -> void:
	for n in 10:
		var o := []
		for size in [64, 128, 256]:
			var q: Array = load("res://menue.gd").MAPS[n]; var s := Sim.new(MapMaker.make(q[1], q[3], q[4], q[5], q[6], size), 1); s.begin("normal"); var flat := 0
			for i in size * size: flat += int(not s.wet[i] and not s.slope[i])
			var a: int = s.start / Sim.N; var b: int = s.start % Sim.N; var p := s.plan("road", s.start, Sim.at(mini(a + 12, Sim.N - 1), b)); var g := s.plan("gas", s.start, Sim.at(a + 3, b + 3))
			o.append([size, a, b, "wet" if s.wet[s.start] else "dry", "flat %d%%" % (100 * flat / size / size), p.cost, p.msg, g.cost, g.msg])
		print(o)
	quit()
