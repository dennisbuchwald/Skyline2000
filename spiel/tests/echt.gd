extends SceneTree
## A real start without arguments: opens the menu, goes on with an old city, saves and quits. Only for a copy of the project.
var bad := 0
func _init() -> void: play.call_deferred()
func frames(n: int) -> void:
	for i in n: await process_frame
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func play() -> void:
	if ProjectSettings.get_setting("application/config/name") == "Skyline 2000": print("only in a copy"); quit(); return
	change_scene_to_file("res://main.tscn"); await frames(10); var m = current_scene; var out := OS.get_environment("OUT")
	check("starts in the menu", m.ui.menu and m.ui.menu.visible and not m.playing and m.speed == 0); var list: Array = m.cities(); check("old city listed", list.size() >= 1 and list[0].path == m.AUTO, list); m.ui.menu.go("load"); await frames(3); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/e-start.png")
	var before := FileAccess.get_md5(m.AUTO); m.ui.menu.resume(); await frames(20); check("goes on", m.playing and m.sim.residents() > 0 and not m.ui.founding, [m.sim.residents(), m.sim.title]); await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(out + "/e-stadt.png")
	m.sim.title = "Altes Heilbronn"; m.ui.save_city(); await frames(4); list = m.cities(); check("saved in its own file", list[0].title == "Altes Heilbronn" and not list[0].auto); check("old file untouched", FileAccess.get_md5(m.AUTO) == before)
	print("FAILED %d" % bad if bad else "ALL PASSED"); m.quit()
