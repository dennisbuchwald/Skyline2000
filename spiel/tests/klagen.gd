extends SceneTree
func _init() -> void:
	var s := Sim.new({}, 5); s.restore(OS.get_cmdline_user_args()[0])
	for d in 50: s.tick()
	print("people ", s.residents(), " mood ", s.approval, " pull ", s.mood_pull(), " ", s.complaints, " ", s.city_needs().map(func(q): return [q[0], q[1]])); quit()
