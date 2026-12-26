extends "res://tests/test_014.gd"
## 0.16: the crew that rebuilds streets, reasons for empty shops, moods off by default
func _init() -> void:
	var p := func(a: int, b: int) -> int: return Sim.at(a, b)
	var s := city(); put(s, "road", 10, 10, 20, 10); var i: int = p.call(15, 10)
	s.wrecks[i] = s.tile[i]; s._clear(i, false); s.wrecks[i] = Sim.ROAD; s.money = 1000; var cost := s.repair_cost(); check("a wreck costs", cost > 0, cost)
	s.mend = false; s._mend(); check("switched off nothing happens", not Sim.is_road(s.tile[i]) or s.tile[i] < Sim.ROAD); s.mend = true; s.money = 0; s._mend(); check("no money, only a note", s.wrecks.size() == 1 and s.feed.any(func(q): return q.key == "mend"))
	s.money = 1000; run(s, 1); check("the crew comes within a month", s.wrecks.is_empty() and s.tile[i] == Sim.ROAD, [s.wrecks, s.tile[i]]); check("and is paid", s.money <= 1000 - cost, s.money)
	s.mend = false; s.save("user://test16.sav"); var o := city(); o.restore("user://test16.sav"); check("the switch is saved", not o.mend)
	var t := FileAccess.get_file_as_string("res://ui.gd"); check("moods are off by default", '"night": false, "seasons": false, "weather": false' in t)
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit()
