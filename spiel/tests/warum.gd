extends SceneTree
## Typical beginner mistakes: what happens after 3 years, and what does the game tell the player?
func go(name: String, steps: Array) -> void:
	var s := Sim.new(JSON.parse_string(FileAccess.get_file_as_string("res://daten/karte.json")), 9); var no := []
	for q in steps:
		var p := s.plan(q[0], Sim.at(q[1], q[2]), Sim.at(q[3], q[4]), {"zone": q[5]} if q.size() > 5 else {})
		if not s.apply(p): no.append(p.msg)
	for i in 900: s.tick()
	print(name, " | people ", s.residents(), " jobs ", (s.units[1] + s.units[2]) * 10, " demand ", s.demand.map(func(d): return int(d)), " power ", s.power_use, "/", s.power_max, " refused ", no, " says ", s.feed.map(func(f): return f.text))
func _init() -> void:
	var road := ["road", 70, 90, 95, 90]; var gas := ["gas", 98, 90, 98, 90]; var homes := ["zone", 80, 91, 90, 93, 1]; var work := ["zone", 71, 91, 78, 93, 5]
	go("all right", [road, gas, homes, work]); go("homes only", [road, gas, homes]); go("no power", [road, homes, work])
	go("plant apart", [road, ["gas", 98, 100, 98, 100], homes, work]); go("wind only", [road, ["wind", 80, 89, 80, 89], homes, work]); go("no road", [gas, homes, work]); go("homes and shops", [road, gas, homes, ["zone", 71, 91, 78, 93, 3]])
	quit()
