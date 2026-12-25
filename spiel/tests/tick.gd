extends SceneTree
## What costs time in a growing day. -- SAVE
func _init() -> void:
	var s := Sim.new(MapMaker.make("plain", 5, .1, .1, .3, 64), 5); s.restore(OS.get_cmdline_user_args()[0]); var sum := {}; var n := 0
	for d in 75:
		var k := s.day % 25
		if k >= 3 and k <= 18:
			n += 1; var t := Time.get_ticks_usec(); s._grow(k - 3); var u := Time.get_ticks_usec(); s.flow.commute(s); var v := Time.get_ticks_usec(); s.flow.deliver(s, k); var w := Time.get_ticks_usec()
			sum.grow = sum.get("grow", 0) + u - t; sum.commute = sum.get("commute", 0) + v - u; sum.deliver = sum.get("deliver", 0) + w - v; sum.worst = maxi(sum.get("worst", 0), w - t); s.day += 1
		else: s.tick()
	print("dirty builds ", s.flow.builds, " us per day ", sum.keys().map(func(k): return [k, sum[k] / (1 if k == "worst" else n)])); quit()
