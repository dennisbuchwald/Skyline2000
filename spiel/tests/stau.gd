extends SceneTree
## Where the traffic of a city comes from. -- SAVE [MONTHS]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var s := Sim.new(); s.restore(a[0]); s.disasters = false; var months := int(a[1]) if a.size() > 1 else 12
	var tell := func(t: String):
		var all := []; var kinds := {}
		for i in Sim.N * Sim.N:
			if Sim.is_road(s.tile[i]): all.append(s.traffic[i]); var k: String = "main" if s.tile[i] == Sim.MAIN else "avenue" if s.tile[i] == Sim.AVENUE else "round" if Sim.is_round(s.tile[i]) else "street"; var e: Array = kinds.get_or_add(k, []); e.append(s.traffic[i])
		all.sort(); print(t, " people ", s.residents(), " roads ", all.size(), " mean ", all.reduce(func(x, y): return x + y, 0) / maxi(1, all.size()), " median ", all[all.size() / 2], " p90 ", all[all.size() * 9 / 10], " max ", all[-1], " jammed ", all.filter(func(v): return v > Flow.JAM).size(), " bare ", s.bare.size(), " shops ", s.flow.shops.size(), " homes ", s.flow.homes.size(), " works ", s.flow.works.size())
		for k in kinds: var e: Array = kinds[k]; e.sort(); print("   ", k, " n ", e.size(), " mean ", e.reduce(func(x, y): return x + y, 0) / e.size(), " max ", e[-1])
	tell.call("start"); print(s.doors.size(), " doors ", s.lines.size(), " lines ", s.treaties)
	var off: String = a[2] if a.size() > 2 else ""
	for n in months * 25:
		if off == "commute": s.flow.homes.clear()
		if off == "lorry": s.flow.todo = []
		s.tick()
		if n % 150 == 149: tell.call("m%d" % (n / 25 + 1))
	var worst := range(Sim.N * Sim.N).filter(func(i): return s.traffic[i] > 90); worst.sort_custom(func(x, y): return s.traffic[x] > s.traffic[y])
	print(worst.slice(0, 24).map(func(i): return "%d,%d:%d%s" % [i / Sim.N, i % Sim.N, s.traffic[i], "M" if s.tile[i] == Sim.MAIN else "R" if Sim.is_round(s.tile[i]) else "s"]))
	if a.size() > 3: # the plan of the town
		for x in range(int(a[3]), int(a[4])):
			var l := ""
			for y in range(int(a[5]), int(a[6])): var i := Sim.at(x, y); l += ("M" if s.tile[i] == Sim.MAIN else "O" if Sim.is_round(s.tile[i]) else "s") if Sim.is_road(s.tile[i]) else ("." if s.anchor[i] < 0 else "hci"[s.kind(s.anchor[i])] if s.kind(s.anchor[i]) in [0, 1, 2] else "*")
			print(l)
	quit()
