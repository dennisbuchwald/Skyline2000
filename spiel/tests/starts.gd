extends SceneTree
## Is there room to begin around the start of every map?
func _init() -> void:
	for kind in ["plain", "coast", "river", "lake", "island", "mountain", "hills", "valley"]:
		var few := []; var got := 0
		for nr in range(1, 13):
			var map := MapMaker.make(kind, nr, .3, .3, .3)
			if map.is_empty(): continue
			var s := Sim.new(map, nr); var flat := 0; var a := s.start / Sim.N; var b := s.start % Sim.N; got += 1
			for x in range(-14, 15): for y in range(-14, 15): var i := Sim.at(a + x, b + y); if i >= 0 and not s.wet[i] and not s.slope[i]: flat += 1
			if flat < 420: few.append([nr, flat])
		print(kind, " maps ", got, " cramped ", few)
	quit()
