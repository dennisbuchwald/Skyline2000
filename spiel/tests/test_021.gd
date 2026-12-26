extends SceneTree
## The satirical pages: every piece is complete and fits, nothing repeats too soon, and no year runs dry.
var bad := 0
func check(n: String, ok: bool, info = "") -> void: bad += int(not ok); print("PASS " if ok else "FAIL ", n, "  ", info)
func _init() -> void:
	var seen := {}; var wrong := []; var count := {}
	for pack in [["world", Kurier.WORLD, 2], ["past", Kurier.PAST, 2], ["life", Kurier.LIFE, 0], ["ad", Kurier.ADS, 0], ["next", Kurier.NEXT, 0]]:
		count[pack[0]] = pack[1].size()
		for q in pack[1]:
			var h: String = q[pack[2]]; var t: String = q[pack[2] + 1]
			if q.size() != pack[2] + 2 or h.length() < 5 or h.length() > 42 or t.length() < 12 or t.length() > 175 or t.count("%s") > 1 or "%s" in h or "—" in h + t or "–" in h + t or seen.has(h) or not t.right(1) in ".!?": wrong.append([h, h.length(), t.length()])
			seen[h] = true
	check("every piece is complete", wrong.is_empty(), wrong); check("there are plenty", seen.size() > 320, [seen.size(), count])
	var last := 0; var dates := true; var per := {}
	for q in Kurier.WORLD: var k: int = q[0] * 12 + q[1]; dates = dates and q[1] >= 1 and q[1] <= 12 and k >= last; last = k; per[k] = per.get(k, 0) + 1
	check("the world is in order of time", dates); check("two pieces a month at most", per.values().max() <= 2, per.values().max())
	var all := range(1, 13).all(func(m): return Kurier.PAST.any(func(q): return q[0] == m)); check("every month has an anniversary", all)
	# a hundred years of papers
	var s := Sim.new(MapMaker.make("plain", 3, 0, 0, 0, 128), 1); s.title = "Testheim"; var dice := s.rng.state; var when := {}; var soon := []; var small := 0; var month_wrong := 0; var parts := {}; var none := 0; var placeholders := 0
	for m in 1200:
		s.day = m * 25; var news := Kurier.pages(s); small += int(news.size() != 2)
		for q in news:
			none += int(not q.part or not q.head); placeholders += int("%s" in q.text); var p: String = q.part.split("  ·  ")[0]; parts[p] = parts.get(p, 0) + 1
			if when.has(q.head) and m - when[q.head] < 36: soon.append([q.head, m - when[q.head]])
			when[q.head] = m
			for w in Kurier.WORLD:
				if w[2] == q.head and (w[1] != m % 12 + 1 or w[0] > 2000 + m / 12): month_wrong += 1
	check("two pieces in every issue", small == 0, small); check("all of them labelled", none == 0 and placeholders == 0, [none, placeholders]); check("nothing out of its time", month_wrong == 0, month_wrong); check("no quick repeats", soon.is_empty(), soon.slice(0, 5)); check("a good mix", parts.size() == 5, parts); check("almost everything gets printed", when.size() > seen.size() * .95, [when.size(), seen.size()])
	check("the dice of the city stay untouched", s.rng.state == dice)
	s.day = 25 * (6 * 12 + 5); check("June 2006 brings its summer", Kurier.pages(s)[0].head == "Sommermärchen im ganzen Land")
	# another city, another order
	var a := Sim.new({}, 1); var b := Sim.new({}, 1); a.title = "Ahausen"; b.title = "Bestadt"; var same := 0
	for m in 60: a.day = m * 25; b.day = m * 25; same += int(Kurier.pages(a)[1].head == Kurier.pages(b)[1].head)
	check("two cities read differently", same < 30, same)
	# printing for real, and saving
	s.day = 25 * 30; s.units[0] = 100; s.homes[0] = 100; s.papers = [{"month": 3, "news": [{"head": "Alt", "text": "Ohne Rubrik.", "cell": -1}]}]; s.printed = {}; s.deeds = {"round": 1}; Life.print_paper(s)
	check("city news come first", s.papers.size() == 2 and not s.papers[0].news[0].has("part") and s.papers[0].news[-1].has("part"), s.papers[0].news.map(func(q): return q.head))
	var f := "user://t21.sav"; s.save(f); var z := Sim.new({}, 2); check("saved and loaded", z.restore(f) and z.papers[0].news[-1].part == s.papers[0].news[-1].part and z.printed.size() == s.printed.size()); DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit()
