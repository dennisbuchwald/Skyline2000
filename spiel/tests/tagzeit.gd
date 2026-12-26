extends SceneTree
## How long each kind of day takes: -- SAVE [MONTHS]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var s := Sim.new(MapMaker.make("plain", 1, .0, .0, .0, 128), 1); s.restore(a[0]); s.disasters = false; var sum := {}; var top := {}; var months := int(a[1]) if a.size() > 1 else 3
	var began := Time.get_ticks_usec()
	for m in months * 25:
		var d := s.day % 25; var t := Time.get_ticks_usec(); s.tick(); var e := (Time.get_ticks_usec() - t) / 1000.0; sum[d] = sum.get(d, 0.0) + e / months; top[d] = maxf(top.get(d, 0.0), e)
	print("month ", int((Time.get_ticks_usec() - began) / 1000.0 / months), " ms  ", sum.keys().map(func(k): return "%d:%.0f" % [k, sum[k]])); var t := Time.get_ticks_usec()
	for n in 50: s.flow.commute(s)
	print("commute ", (Time.get_ticks_usec() - t) / 50000.0); t = Time.get_ticks_usec(); for n in 10: s.flow.collect(s)
	print("collect ", (Time.get_ticks_usec() - t) / 10000.0); t = Time.get_ticks_usec(); s.flow.weigh(s); print("weigh ", (Time.get_ticks_usec() - t) / 1000.0); t = Time.get_ticks_usec(); s.flow.build(s); print("build ", (Time.get_ticks_usec() - t) / 1000.0); t = Time.get_ticks_usec(); s.forecast(); print("forecast ", (Time.get_ticks_usec() - t) / 1000.0); quit()
