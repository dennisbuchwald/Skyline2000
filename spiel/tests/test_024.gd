extends SceneTree
## The slower climb: every step opens with its people and its goal, nothing closes again, old cities keep everything.
var bad := 0
func check(name: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", name, info])
	if not ok: bad += 1
func city() -> Sim: var s := Sim.new(MapMaker.make("plain", 5, .0, .0, .0, 128), 5); s.money = 900000; s.disasters = false; return s
func _init() -> void:
	var s := city(); var c := Sim.at(40, 40)
	for k in ["school", "hospital", "dump", "burn", "police", "fire", "prison", "bus", "lines", "college"]: check(k + " is closed at first", not s.has(k) and s.plan(k, c, c).msg != "", s.lock_note(k))
	for k in ["gas", "coal", "wind", "pump", "tower", "clean", "park", "road", "main", "round", "tree", "library"]: check(k + " is free", s.has(k))
	check("no bus line yet", not s.add_line("bus", [c, c + 5]))
	s.units[0] = 19; s._open_steps(); check("190 people: no school", not s.has("school"))
	s.units[0] = 20; s._open_steps(); check("200 people: school", s.has("school") and s.has("hospital") and s.has("dump") and not s.has("police"))
	s.units[0] = 60; s._open_steps(); check("no police without a school", not s.has("police") and s.feed[0].key == "goal_school", s.feed[0].text); check("the note names the goal", "Schule" in s.lock_note("police"), s.lock_note("police"))
	s.counts = {"school": 1}; s._open_steps(); check("a school brings police and firemen", s.has("police") and s.has("fire"))
	s.units[0] = 100; s.stat = {"all": 100, "lit": 100, "wet": 89}; s._open_steps(); check("too many dry houses", not s.zone_open(7), s.lock_note(7)); s.stat.wet = 90; s._open_steps(); check("terraced houses", s.zone_open(7))
	s.units[0] = 400; s._open_steps(); check("offices want a college", s.has("college") and not s.zone_open(10), s.lock_note(10)); s.counts.college = 1; s._open_steps(); check("offices", s.zone_open(10))
	s.units[0] = 800; s.approval = 59; for n in 20: s._open_steps()
	check("grumpy people want no towers", not s.zone_open(2), s.lock_note(2)); s.approval = 60; for n in 11: s._open_steps()
	check("eleven months are too short", not s.zone_open(2), s.lock_note(2)); s._open_steps(); check("a happy year brings towers", s.zone_open(2))
	s.units[0] = 0; s.counts = {}; s.approval = 0; s._open_steps(); check("nothing closes again", Sim.STEPS.all(func(q): return q[2].all(func(k): return s.is_open(k))))
	var sum := 0; for k in Sim.UNLOCKS: sum += Sim.UNLOCKS[k][1]
	check("points for everything, only at the end", Sim.POINTS.size() == Sim.MILESTONES.size() and Sim.POINTS.reduce(func(x, y): return x + y) == sum, sum)
	for q in Sim.STEPS: check("goal has words: %s" % q[3], q[1] == "" or s.goal_text(q[1]) != "", s.goal_text(q[1]))
	# saves
	s = city(); s.units[0] = 30; s._open_steps(); s.content = 7; s.save("user://k.sav"); var l := Sim.new(); check("save and load", l.restore("user://k.sav") and l.opened == s.opened and l.content == 7 and not l.has("police"))
	for r in [0, 2, 3, 4]:
		var d: Dictionary = FileAccess.open("user://k.sav", FileAccess.READ).get_var(); d.erase("steps"); d.erase("content"); d.opened = {}; d.reached = r
		var w := FileAccess.open("user://alt.sav", FileAccess.WRITE); w.store_var(d); w.close(); var o := Sim.new(); check("old city loads", o.restore("user://alt.sav"))
		check("old city, rank %d, keeps its buildings and areas" % r, o.has("police") and o.has("bus") and o.has("college") and o.zone_open(7) == (r >= 2) and o.zone_open(10) == (r >= 3) and o.zone_open(2) == (r >= 4), o.opened.keys())
	for f in ["k", "alt"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://%s.sav" % f))
	var free := city(); free.all_unlocked = true; check("free building opens all", free.has("police") and free.zone_open(2) and free.has("lines") and free.has("fusion"))
	for a in OS.get_cmdline_user_args():
		var o := Sim.new(); check("real save", o.restore(a), a); check("nothing lost", Sim.STEPS.all(func(q): return q[2].all(func(k): return o.is_open(k))), o.opened.keys())
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit(bad)
