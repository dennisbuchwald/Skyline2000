extends SceneTree
func _init() -> void:
	var s := Sim.new({}, 5); s.restore(OS.get_cmdline_user_args()[0]); s.find_exits()
	for d in 50: s.tick()
	var dry := {}; var wet := 0; var tow := [0, 0, 0]
	for i in Sim.N * Sim.N:
		if s.thing_at(i) in ["tower", "pump"] and s.anchor[i] == i: tow[0] += 1; tow[1] += int(s.powered[i] == 1); tow[2] += s.water_supply(i)
		if s.anchor[i] == i and s.stage[i]: wet += s.watered[i]; if not s.watered[i]: var k := "near road %s powered %d" % [s.road_near(i) >= 0, s.powered[i]]; dry[k] = dry.get(k, 0) + 1
	print("people ", s.residents(), " money ", s.money, " towers ", tow, " use ", s.water_use, " max ", s.water_max, " wet houses ", wet, " dry ", dry, " stat ", s.stat, " counts ", s.counts, " month ", s.forecast()); quit()
