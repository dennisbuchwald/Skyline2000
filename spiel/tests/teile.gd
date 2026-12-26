extends SceneTree
## What the long days of a big city are made of: -- SAVE
func _init() -> void:
	var s := Sim.new(MapMaker.make("plain", 1, .0, .0, .0, 128), 1); s.restore(OS.get_cmdline_user_args()[0]); s.disasters = false; for d in 50: s.tick()
	for k in ["_month_start", "_find_goals", "_power", "_census", "_wishes", "_count_links", "find_exits", "_measure", "_mend", "_tidy", "_chance", "_voices", "_hints", "_people", "_milestones", "_echo", "forecast", "_smooth", "_water"]:
		var t := Time.get_ticks_usec(); s.call(k); print(k, " ", (Time.get_ticks_usec() - t) / 1000.0, "  dirty ", s.goals_dirty, s.flow.dirty)
	var u := Time.get_ticks_usec(); Life.month(s); print("Life.month ", (Time.get_ticks_usec() - u) / 1000.0); u = Time.get_ticks_usec(); Life.print_paper(s); print("Life.paper ", (Time.get_ticks_usec() - u) / 1000.0); u = Time.get_ticks_usec(); s.flow.weigh(s); print("Flow.weigh ", (Time.get_ticks_usec() - u) / 1000.0)
	for d in 25: var g := s.goals_dirty or s.flow.dirty; s.tick(); if (s.goals_dirty or s.flow.dirty) and not g: print("dirty after day ", (s.day - 1) % 25)
	quit()
