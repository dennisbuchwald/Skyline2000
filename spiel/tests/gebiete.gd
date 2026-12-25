extends SceneTree
## Pictures of the areas: locked, open, and their demand. -- OUT SAVE
var m; var out: String
func _init() -> void: play.call_deferred()
func frames(n: int) -> void: for i in n: await process_frame
func shot(n: String) -> void: await frames(6); root.get_texture().get_image().save_png(out + "/" + n + ".png")
func play() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false; m.ui.set_speed(0)
	m.new_city("easy", MapMaker.make("plain", 5, .0, .0, .1, 128)); var s: Sim = m.sim; s.disasters = false; m.ui.guide_off = true; m.ui.menu.hide() if m.ui.menu else null; m.ui.hud.show(); await frames(5)
	m.ui.choose("homes"); m.ui.wait = 0; await shot("g-anfang"); m.ui.choose("office"); await shot("g-gesperrt")
	s.restore(a[1]); m.redraw_all(); m.cam.zoom = Vector2.ONE * .5; m.cam.position = m.pos_i(s.start if s.zone.count(1) == 0 else s.zone.find(1)); m.ui.choose("shops"); m.ui.toggle("city", true); m.ui.wait = 0; await frames(30); await shot("g-alt"); m.ui.choose("look"); m.ui.toggle("budget", true); await shot("g-kasse"); quit()
