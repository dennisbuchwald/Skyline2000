extends SceneTree
## Fair start: normal money, nothing unlocked, real map.
func _init() -> void:
	var s := Sim.new(JSON.parse_string(FileAccess.get_file_as_string("res://daten/karte.json")), 9); var no := 0
	for q in [["road", 70, 90, 95, 90], ["road", 70, 97, 95, 97], ["road", 70, 90, 70, 97], ["road", 95, 90, 95, 97], ["gas", 98, 93, 98, 93], ["zone", 71, 91, 80, 96, 5], ["zone", 81, 91, 84, 96, 3], ["zone", 85, 91, 94, 96, 1], ["zone", 85, 87, 94, 89, 1]]:
		if not s.apply(s.plan(q[0], Sim.at(q[1], q[2]), Sim.at(q[3], q[4]), {"zone": q[5]} if q.size() > 5 else {})): no += 1
	print("not built ", no, ", left ", s.money)
	for y in 10:
		for i in 300: s.tick()
		if y in [0, 1, 2, 4, 9]: print("year ", y + 1, ": ", s.residents(), " people, ", s.money, " $, points ", s.points, ", power ", s.power_use, "/", s.power_max)
	quit()
