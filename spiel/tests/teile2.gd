extends SceneTree
## Hitch after building: the search for goals and the net of streets, and links against the slow way. -- SAVE...
func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var s := Sim.new(MapMaker.make("plain", 1, .0, .0, .0, 128), 1); s.restore(a); s._find_goals(); var t := Time.get_ticks_usec(); s._find_goals(); print("goals ", (Time.get_ticks_usec() - t) / 1000.0); s.flow.build(s); s._find_goals(); print("net again ", s.flow.dirty); var bad := 0
		for i in Sim.N * Sim.N:
			var w := 0
			if s.tile[i] >= Sim.ROAD and Sim.is_road(s.tile[i]): for d in 4: var j := Sim.step(i, d); if j >= 0 and s.linked(i, d) and s.lane[i] != (d ^ 1) + 1 and s.lane[j] != (d ^ 1) + 1: w |= (17 if Sim.is_ramp(s.tile[j]) else 1) << d
			if Sim.is_gate(s.tile[i]): continue
			if w != s.links[i]: bad += 1
		print("PASS" if not bad else "FAIL", " links ", bad)
	quit()
