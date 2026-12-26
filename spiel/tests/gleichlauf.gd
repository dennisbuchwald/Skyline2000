extends SceneTree
## A fingerprint of a city after some months, to compare two versions of the rules: -- MONTHS SAVE...
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for n in range(1, a.size()):
		var s := Sim.new(MapMaker.make("plain", 1, .0, .0, .0, 128), 1); s.restore(a[n]); s.rng.seed = 7; seed(7); var out := ""
		for m in int(a[0]):
			for d in 25: s.tick()
			out += " %d" % (hash([s.tile, s.stage, s.state, s.traffic, s.value, s.crime, s.dirt, s.money, s.units, s.counts, s.homes, s.stat, s.trash, s.power_use]) % 100000)
		print("print ", a[n].get_file(), out, " feed ", s.feed.size(), " money ", s.money, " people ", s.residents())
	quit()
