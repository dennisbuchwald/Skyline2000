extends SceneTree
## The paper on the real screen: runs by time played, piles up, opens with the oldest unread. -- OUT SAVE
var bad := 0
func check(n: String, ok: bool, info = "") -> void: bad += int(not ok); print("PASS " if ok else "FAIL ", n, "  ", info)
func _init() -> void: run.call_deferred()
func press(ui, words: String) -> bool:
	for b in ui.side_panel.find_children("*", "Button", true, false): if b.text == words and not b.disabled: b.pressed.emit(); return true
	return false
func run() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; var s: Sim = m.sim; if m.ui.menu: m.ui.menu.hide(); m.ui.menu = null
	m.ui.guide_off = true; s.restore(a[1]); s.disasters = false; m.redraw_all(); m.ui.fresh(); m.ui.set_speed(0); m.jump(s.start); for i in 100: await process_frame
	check("an old save starts a new count", s.issue == 0 and s.ink > 100 and Life.unread(s) == 0, [s.issue, s.ink, s.papers.size()])
	var before := s.papers.size(); m.ui.set_speed(3); var t0 := Time.get_ticks_msec(); var d0 := s.day
	while Time.get_ticks_msec() - t0 < 12000: await process_frame
	check("full speed for twelve seconds prints nothing", s.issue == 0 and s.day > d0 + 100, [s.issue, s.day - d0])
	s.ink = 179.5; for i in 90: await process_frame
	check("then the issue comes", s.issue == 1 and Life.unread(s) == 1 and m.ui.badges.paper.visible and m.ui.badges.paper.text == "1", [s.issue, m.ui.badges.paper.text])
	for k in 3: s.ink = 179.9; for i in 40: await process_frame
	m.ui.set_speed(0); check("four unread", Life.unread(s) == 4 and m.ui.badges.paper.text == "4", m.ui.badges.paper.text)
	m.ui.toggle("paper", true); for i in 40: await process_frame
	check("it opens with the oldest one", m.ui._issue == 3 and Life.unread(s) == 3, [m.ui._issue, Life.unread(s)])
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0] + "/neu_1.png")
	check("next page", press(m.ui, "Neuer ›") and m.ui._issue == 2 and Life.unread(s) == 2, m.ui._issue)
	m.ui.set_speed(1); s.ink = 179.9; for i in 60: await process_frame
	check("a new issue does not turn the page", s.issue == 5 and m.ui._issue == 3 and s.papers[m.ui._issue].no == 2, [m.ui._issue, s.papers[m.ui._issue].no]); m.ui.set_speed(0)
	check("to the newest", press(m.ui, "Zur neuesten") and m.ui._issue == 0 and Life.unread(s) == 0 and not m.ui.badges.paper.visible)
	for i in 30: await process_frame
	check("the newest has its picture", s.papers[0].get("jpg", PackedByteArray()).size() > 1000)
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0] + "/neu_2.png")
	s.save("user://t.sav"); var z := Sim.new(); z.restore("user://t.sav"); check("saved and loaded", z.issue == 5 and Life.unread(z) == 0 and z.papers.size() == s.papers.size()); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://t.sav"))
	print("ALL PASSED" if not bad else "FAILED %d" % bad); quit()
