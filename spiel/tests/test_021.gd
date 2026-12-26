extends SceneTree
## The satirical pages: every piece is complete and fits, nothing repeats too soon, and no year runs dry.
var bad := 0
func check(n: String, ok: bool, info = "") -> void: bad += int(not ok); print("PASS " if ok else "FAIL ", n, "  ", info)
func _gcd(a: int, b: int) -> int: return a if b == 0 else _gcd(b, a % b)
func _init() -> void:
	var seen := {}; var wrong := []; var count := {}
	for pack in [["world", Kurier.WORLD, 2], ["past", Kurier.PAST, 2], ["life", Kurier.LIFE, 0], ["history", Kurier.HISTORY, 1], ["ad", Kurier.ADS, 0], ["later", Later.PIECES, 2], ["robots", Robots.PIECES, 2], ["bureau", Bureau.PIECES, 3], ["next", Kurier.NEXT, 0]]:
		count[pack[0]] = pack[1].size()
		for q in pack[1]:
			var h: String = q[pack[2]]; var t: String = q[pack[2] + 1]
			if q.size() != pack[2] + 2 or h.length() < 5 or h.length() > 45 or t.length() < 12 or t.length() > 175 or t.count("%s") > 1 or "%s" in h or "—" in h + t or "–" in h + t or seen.has(h) or not t.right(1) in ".!?": wrong.append([h, h.length(), t.length()])
			seen[h] = true
	check("every piece is complete", wrong.is_empty(), wrong); check("there are plenty", seen.size() > 500, [seen.size(), count])
	var last := 0; var dates := true; var per := {}
	for q in Kurier.WORLD: var k: int = q[0] * 12 + q[1]; dates = dates and q[1] >= 1 and q[1] <= 12 and k >= last; last = k; per[k] = per.get(k, 0) + 1
	check("the world is in order of time", dates); check("two pieces a month at most", per.values().max() <= 2, per.values().max())
	check("seasonal pieces exist", Kurier.SEASON.keys().all(func(k): return seen.has(k)))
	var all := range(1, 13).all(func(m): return Kurier.PAST.any(func(q): return q[0] == m)); check("every month has an anniversary", all)
	check("the threads are pieces of the world", (Kurier.MACHINES + Kurier.MASKS).all(func(h): return Kurier._event(h).size() == 4))
	# three hundred issues, fifteen hours of play, at the slowest and at the highest speed: the same news, whatever the calendar says
	var dice_ok := true; var by_speed := []
	for months in [14, 240]:
		var s := Sim.new(MapMaker.make("plain", 3, 0, 0, 0, 128), 1); s.title = "Testheim"; s.press = 77; var dice := s.rng.state; var when := {}; var soon := []; var small := 0; var wrong_season := 0; var parts := {}; var none := 0; var said_ := []; var used_ := {}
		for n in 420:
			s.issue = n; s.day = n * months * 25; var news := Kurier.pages(s); small += int(news.size() != 2)
			for q in news:
				none += int(not q.part or not q.head or "%s" in q.text); var p: String = q.part.split("  ·  ")[0]; parts[p] = parts.get(p, 0) + 1; used_[q.head] = true
				if when.has(q.head) and n - when[q.head] < 24: soon.append([q.head, n - when[q.head]])
				when[q.head] = n
				if Kurier.SEASON.has(q.head) and not (s.month() % 12 + 1) in Kurier.SEASON[q.head]: wrong_season += 1
				if n < 300 and Kurier.WORLD.any(func(w): return w[2] == q.head): said_.append(q.head)
		by_speed.append(said_); dice_ok = dice_ok and s.rng.state == dice
		check("two pieces in every issue", small == 0, small); check("all of them labelled", none == 0, none); check("the season is right", wrong_season == 0, wrong_season); check("no quick repeats", soon.is_empty(), soon.slice(0, 5)); check("a good mix", parts.size() == 7, parts)
		check("hours of news without a repeat", said_.size() == Array(said_).reduce(func(d, h): d[h] = true; return d, {}).size() and used_.size() > 650, [said_.size(), used_.size()])
	check("the dice of the city stay untouched", dice_ok)
	var both: int = by_speed[0].filter(func(h): return h in by_speed[1]).size(); check("nothing is lost at high speed", absi(by_speed[0].size() - by_speed[1].size()) < 25 and both > by_speed[0].size() * .8, [by_speed[0].size(), by_speed[1].size(), both])
	# the press runs by the clock on the wall
	var town := Sim.new(MapMaker.make("plain", 3, 0, 0, 0, 128), 1); var out := 0
	for i in 4000: out += int(Life.press(town, .1))
	check("no paper without readers", out == 0 and town.issue == 0, out); town.homes[0] = 200; town.units[0] = 200; check("somebody lives here", town.residents() >= 40, town.residents())
	for i in 5600: out += int(Life.press(town, .1)); town.day += 3
	check("one issue every three minutes, the first one soon", out == 3 or out == 4, out)
	for i in 60: Life.press(town, 180.0)
	check("the press waits when nobody reads", town.papers.size() == Life.PILE and Life.unread(town) == Life.PILE, town.papers.size()); town.papers[-1].read = true; check("and goes on when somebody does", Life.press(town, 180.0) and town.papers.size() == Life.PILE + 1)
	# the threads keep their order in every city
	var mixed := []; var numbers := []; var starts := {}
	for seed_ in 12:
		var g := Sim.new({}, 70 + seed_); var last_ := [-1, -1]; var got_ := [0, 0]
		for n in 120:
			g.issue = n
			for q in Kurier.pages(g):
				for k in 2: var at: int = [Kurier.MACHINES, Kurier.MASKS][k].find(q.head); if at >= 0: got_[k] += 1; if at <= last_[k]: mixed.append([seed_, q.head]); last_[k] = at
			if n == 0: starts[Kurier._world(g)[1]] = true
		numbers.append(got_)
	check("threads in their order", mixed.is_empty(), mixed.slice(0, 4)); check("machines and masks in every city", numbers.all(func(x): return x[0] >= 12 and x[1] >= 4), numbers); check("cities begin at different places", starts.size() >= 9, starts.size())
	# a thousand years, and far beyond: the endless part
	var even := true
	for q in Kurier.MIX + Later.MIX + Robots.MIX.map(func(p): return p.slice(2)): for x in q[3].size(): for y in x: even = even and _gcd(q[3][x].size(), q[3][y].size()) == 1
	check("lists share no divisor", even)
	var far := Sim.new({}, 1); far.title = "Fernau"; var heads := {}; var soon2 := []; var long_ := []; var by := {}; var stories := {}; var issues := 0; var made := {}; var near := 99999; var t0 := Time.get_ticks_msec()
	for m in range(1200, 13200):
		far.issue = m; far.day = m * 25; issues += 1; var news := Kurier.pages(far)
		if news.size() != 2: long_.append(["size", m])
		for q in news:
			var key: String = q.head + q.text.get_slice(".", 0); if stories.has(q.head + q.text) and m - stories[q.head + q.text] < 36: soon2.append([q.head, m - stories[q.head + q.text]])
			if not far.printed.has("~" + q.head) and not q.head.split(" ")[0] in ["Rente", "Winterspiele", "Uhren", "Bahnhof", "Grand", "WM", "EM", "Jahrhundertsommer", "Bundestagswahl", "Maß", "Wort"]:
				if made.has(q.head + q.text): near = mini(near, m - made[q.head + q.text])
				made[q.head + q.text] = m
			stories[q.head + q.text] = m; heads[q.head] = true; by[q.part.split("  ·  ")[0]] = by.get(q.part.split("  ·  ")[0], 0) + 1
			if q.head.length() > 50 or q.text.length() > 185 or "{" in q.head + q.text or "%" in q.head + q.text: long_.append([q.head, q.text])
	check("twelve thousand issues never run dry", long_.is_empty(), long_.slice(0, 4)); check("nothing twice within 36 issues", soon2.is_empty(), soon2.slice(0, 5)); check("an invented piece comes back after 1200 issues at the earliest", near >= 1200 and made.size() > 3000, [near / 12, made.size(), stories.size(), by]); check("the save does not grow", far.printed.size() <= seen.size(), far.printed.size()); check("it is quick", Time.get_ticks_msec() - t0 < issues * 5, Time.get_ticks_msec() - t0)
	# every game is another one, even with the same name and the same map
	var read := func(seed_: int) -> Array:
		var g := Sim.new({}, seed_); var all_ := []
		for m in 400: g.issue = m; all_.append(Kurier.pages(g)[0].head)
		return all_
	var games := [read.call(11), read.call(12), read.call(13)]; var same := 0; var early := 0
	for x in 3: for m in 400: if games[x][m] == games[(x + 1) % 3][m]: same += 1; early += int(m < 80)
	check("three games read differently", same < 1200 * .15 and early < 240 * .2, [same / 12.0, early / 2.4]); check("the same game reads the same", read.call(11) == games[0])
	var free := {}; for n in 20: free[Sim.new({}).press] = true
	check("a new city draws its own lot", free.size() == 20)
	# the strange future creeps in and never takes over
	var odd := {}; for q in Later.PIECES: odd[q[2]] = q[0]
	var often := {}; var early_ := []; var told := {}; var g2 := Sim.new({}, 9)
	for m in 1000:
		g2.issue = m
		for q in Kurier.pages(g2):
			var o: bool = odd.has(q.head) or not Kurier.ADS.any(func(x): return x[0] == q.head) and not Robots.PIECES.any(func(x): return x[2] == q.head) and Later.MIX.any(func(x): return q.head.begins_with(x[1].get_slice("{", 0)) and q.head.ends_with(x[1].get_slice("}", 1)))
			var d := m / 100; often[d] = often.get(d, 0) + (100.0 / 200 if o else 0.0); told[q.head] = true
			if o and Kurier.era(g2) < odd.get(q.head, 2040): early_.append([q.head, m])
	check("nothing of it before its year", early_.is_empty(), early_); check("none in the first hours, a little then, a quarter later", often[0] < 3 and often[1] > 2 and often[1] < 20 and often[6] > 15 and often[6] < 35, often); check("all of it gets told", odd.keys().all(func(h): return told.has(h)), odd.keys().filter(func(h): return not told.has(h)))
	# cables, forms and masks: only in their years
	var span := {}; for q in Bureau.PIECES: span[q[3]] = [q[0], q[1]]
	var lost := []; var got := {}; var masks := 0; var dull := 0
	for seed_ in [31, 32, 33]:
		var g4 := Sim.new({}, seed_)
		for m in 500:
			g4.issue = m; var y := Kurier.era(g4)
			for q in Kurier.pages(g4):
				if span.has(q.head): got[q.head] = true; dull += 1; masks += int(y in [2020, 2021]); if y < span[q.head][0] or y >= span[q.head][1]: lost.append([q.head, y])
	check("forms and masks in their years", lost.is_empty(), lost); check("enough of them, not too many", dull > 3 * 50 and dull < 3 * 130 and masks > 9, [dull / 3, masks / 3]); check("nearly all of them told", got.size() > span.size() * .9, [got.size(), span.size()])
	# the thinking machines: five acts, louder and louder, then a turn, then peace
	var acts := {}; for q in Robots.PIECES: acts[q[2]] = q[0]
	var loud := [0, 0, 0, 0, 0]; var months_ := [0, 0, 0, 0, 0]; var astray := []; var heard := {}; var early2 := 0; var again := []; var when2 := {}
	for seed_ in range(21, 27):
		var g3 := Sim.new({}, seed_); when2 = {}
		for m in 400:
			g3.issue = m; var y := Kurier.era(g3); var act := Robots.act(y); if act >= 0: months_[act] += 1
			for q in Kurier.pages(g3):
				var made_ := Robots.MIX.any(func(x): return q.head.begins_with(x[3].get_slice("{", 0)) and q.head.ends_with(x[3].get_slice("}", 1)) and x[5][0].any(func(w): return x[3].format([w]) == q.head))
				if acts.has(q.head) or made_:
					if act < 0: early2 += 1
					else: loud[act] += 1
					if acts.has(q.head) and acts[q.head] != act: astray.append([q.head, y])
					heard[q.head] = true
					if q.head.length() > 50 or q.text.length() > 185 or "{" in q.head + q.text or "%" in q.head + q.text: astray.append([q.head, q.text])
					if when2.has(q.head) and m - when2[q.head] < 24: again.append([q.head, m - when2[q.head]])
					when2[q.head] = m
	var per_year := range(5).map(func(i): return snappedf(loud[i] * 12.0 / months_[i], .1))
	check("the machines keep to their acts", astray.is_empty() and early2 == 0, [astray, early2]); check("they grow louder, then turn, then calm down", per_year[0] < per_year[1] and per_year[1] < per_year[2] and per_year[3] < per_year[2] and per_year[4] < per_year[0], per_year)
	check("nothing about them twice in 24 issues", again.is_empty(), again); check("all of it gets told somewhere", acts.keys().all(func(h): return heard.has(h)), acts.keys().filter(func(h): return not heard.has(h)))
	# printing for real, and saving
	var s := Sim.new(MapMaker.make("plain", 3, 0, 0, 0, 128), 1); s.day = 25 * 30; s.units[0] = 100; s.homes[0] = 100; s.papers = [{"month": 3, "news": [{"head": "Alt", "text": "Ohne Rubrik.", "cell": -1}]}]; s.printed = {}; s.deeds = {"round": 1}; Life.print_paper(s)
	check("city news come first", s.papers.size() == 2 and not s.papers[0].news[0].has("part") and s.papers[0].news[-1].has("part"), s.papers[0].news.map(func(q): return q.head))
	var f := "user://t21.sav"; s.save(f); var z := Sim.new({}, 2); check("saved and loaded", z.restore(f) and z.papers[0].news[-1].part == s.papers[0].news[-1].part and z.printed.size() == s.printed.size() and z.press == s.press and z.issue == s.issue and s.issue == 1); DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit()
