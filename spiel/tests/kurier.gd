extends SceneTree
## The newspaper on screen, for the README. -- OUT SAVE
var m
func _init() -> void: run.call_deferred()
func run() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false; var s: Sim = m.sim; if m.ui.menu: m.ui.menu.hide(); m.ui.menu = null
	m.ui.guide_off = true; s.restore(a[1]); s.disasters = false; m.redraw_all(); m.ui.set_speed(0); m.jump(s.start); m.select(-1); for i in 20: await process_frame
	s.day = 41 * 25; s.papers = []; s.said = {}; s.feed = []; s.party = {}; s.deeds = {}; s.issue = 41; s.printed = {}; s.lately = {"park": s.issue}
	for i in 150: await process_frame # the city has to be drawn before anyone can take its picture
	Life.print_paper(s); s.feed = []; m.ui.fresh(); m.ui.toggle("paper", true)
	for i in 60: await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(a[0] + "/zeitung.png"); print("picture ", s.papers[0].get("jpg", []).size() > 0); quit()
