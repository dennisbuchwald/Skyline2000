extends SceneTree
## What saved cities have reached: -- SAVES...
func _init() -> void:
	for f in OS.get_cmdline_user_args():
		var s := Sim.new({}, 1); if not s.restore(f): continue
		for i in 52: s.tick()
		print(f.get_file().left(24), " y", s.day / 300, " p", s.residents(), " $", s.money, " appr", s.approval, " guests", int(s.guests), "/", Life.beds(s), " wins", s.wins, " eq", int(s.eq), " ziele ", s.earned.size(), " ", Marks.ALL.keys().filter(func(k): return not s.earned.has(k)), " riders", s.riders, " high", s.homes[2] * 10, " off", s.units[3] * 10, " fc", s.forecast().total, " ", s.counts.keys().filter(func(k): return k not in ["park", "tree"]).map(func(k): return "%s%s" % [k, s.counts[k]]))
	quit()
