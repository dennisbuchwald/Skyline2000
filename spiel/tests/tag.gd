extends SceneTree
## Worst and mean time of every step of a day in a saved city. -- SAVE
func _init() -> void:
	var s := Sim.new(MapMaker.make("plain", 5, .1, .1, .3, 64), 5); s.restore(OS.get_cmdline_user_args()[0]); var top := {}; var sum := {}
	for n in 100: var d := s.day % 25; var t := Time.get_ticks_usec(); s.tick(); t = Time.get_ticks_usec() - t; top[d] = maxi(top.get(d, 0), t); sum[d] = sum.get(d, 0) + t
	print("people ", s.residents(), " litter ", snappedf(s.litter, .01), " haul_max ", s.haul_max, " room ", s.waste_room(), " worst ms ", top.keys().map(func(k): return "%d:%.1f" % [k, top[k] / 1000.0])); quit()
