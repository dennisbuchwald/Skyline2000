extends SceneTree
## The ready-made cities: all there, alive, lit, and a copy when saved.
const SHELF_ := "user://staedte-test"
var bad := 0; var m; var SHELF := SHELF_ + ("" if OS.get_cmdline_user_args().size() < 2 else OS.get_cmdline_user_args()[1])
func ok(t: String, good: bool, v = "") -> void: print("PASS " if good else "FAIL ", t, " ", v); bad += int(not good)
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false; m.shelf = SHELF; m.ui.open_menu("start"); await process_frame; var menu = m.ui.menu; menu.go("ready"); for i in 20: await process_frame
	var list: Array = menu.stage.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("city")); var all: Array = menu.ready_cities(); ok("every city is in the menu", list.size() == all.size() and all.size() >= 5, list.size())
	ok("all inside the window", not list.is_empty() and list.all(func(b): return b.get_global_rect().end.x < m.get_viewport_rect().end.x) and m.get_viewport_rect().encloses(list[0].get_parent().get_parent().get_parent().get_global_rect()), list[0].get_global_rect())
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args(): await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[0] + "/fertige.png")
	var find: LineEdit = menu.stage.find_children("*", "LineEdit", true, false)[0]; find.text = "köl"; find.text_changed.emit("köl"); ok("the search finds Köln", list.filter(func(b): return b.visible).map(func(b): return b.get_meta("city").title) == ["Köln"]); find.text_changed.emit("")
	var a := OS.get_cmdline_user_args(); var part: Array = all if a.size() < 3 else all.filter(func(o): return all.find(o) % int(a[2]) == int(a[1])) # OUT [PART PARTS]
	for city: Dictionary in part:
		var q := [city.key, city.title]
		if m.ui.menu == null or not menu.visible: m.ui.open_menu("ready"); await process_frame; menu = m.ui.menu
		menu.go("ready"); await process_frame; var b: Button = menu.stage.find_children("*", "Button", true, false).filter(func(x): return x.has_meta("city") and x.get_meta("city").title == q[1])[0]; var o: Dictionary = b.get_meta("city"); b.pressed.emit()
		await process_frame; m.ui.set_speed(0); var s: Sim = m.sim; ok("%s opens" % q[1], s.title == q[1] and Sim.N == 256 and m.playing and s.residents() == int(o.people), s.residents())
		var dark := 0; for i in Sim.N * Sim.N: dark += int(s.anchor[i] == i and not s.powered[i])
		ok("%s: everything has power" % q[1], dark == 0, dark); ok("%s: open to play on" % q[1], s.all_unlocked and not s.rich and s.money == 500000 and s.slot == "" and not s.disasters)
		ok("%s: the view is over the city" % q[1], m.cam.position.distance_to(m.pos(o.at[0], o.at[1])) < 2, m.cam.position)
		if q[0] == "heilbronn": ok("the villa stands in Heilbronn", s.names.keys().any(func(i): return s.name_at(i) == "Villa Gabel"))
		if q[0] == "traumstadt": Marks._look(s); ok("dream city shows every landmark", s.marks.size() == Marks.ALL.size(), s.marks.size())
		for i in 75: s.tick()
		ok("%s: lives on" % q[1], s.approval >= 75 and s.residents() > int(o.people) * .93 and s.money > 500000, [s.approval, s.residents(), s.money])
	var was: PackedByteArray = FileAccess.get_file_as_bytes("res://staedte/%s.stadt" % part.back().key); ok("saving works", m.store()); ok("it is a city of your own", m.sim.slot != "" and m.cities().any(func(o): return o.title == part.back().title and not o.auto), m.cities().size()); await create_timer(.5).timeout; ok("the original stays", FileAccess.get_file_as_bytes("res://staedte/%s.stadt" % part.back().key) == was)
	for f in DirAccess.get_files_at(SHELF): DirAccess.remove_absolute(SHELF + "/" + f)
	DirAccess.remove_absolute(SHELF); print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
