extends SceneTree
## Why does a city not grow? -- SAVE
func _init() -> void:
	var s := Sim.new({}, 5); s.restore(OS.get_cmdline_user_args()[0]); s.find_exits()
	for d in 50: s.tick()
	print("people ", s.residents(), " demand ", s.demand.map(func(d): return int(d)), " wish ", s.wish.map(func(d): return int(d)), " caps ", s.caps, " units ", s.units, " tax ", s.tax, " eq ", int(s.eq), " workers ", snappedf(s.workers, .01), " laws ", s.laws)
	for z in Sim.ZONES:
		var n := 0; var free := 0; var why := {}; var st := [0, 0, 0, 0, 0]; var ab := 0
		for i in Sim.N * Sim.N:
			if s.zone[i] != z: continue
			n += 1
			if s.anchor[i] < 0: free += 1
			if s.anchor[i] == i: st[s.stage[i]] += 1; ab += int(s.state[i] != Sim.OK)
			if s.anchor[i] < 0: for w in s.why(i): why[w] = why.get(w, 0) + 1
		if n: print("  ", Sim.ZONES[z][0], " cells ", n, " free ", free, " want ", int(s.want(z)), " open ", s.zone_open(z), " stages ", st, " not ok ", ab, " why ", why)
	print("  feed ", s.feed.slice(0, 12).map(func(e): return e.text)); quit()
