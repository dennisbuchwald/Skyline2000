extends SceneTree
## How long the window needs after a new size: -- SAVE
func _init() -> void: play.call_deferred()
func play() -> void:
	var a := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.playing = true; m.sim.restore(a[0]); m.redraw_all(); m.ui.fresh(); m.cam.position = m.pos_i(m.sim.start); m.ui.set_speed(0); for i in 90: await process_frame
	for z in [Vector2i(1400, 900), Vector2i(1410, 900), Vector2i(1420, 905), Vector2i(1900, 1100), Vector2i(2400, 1400), Vector2i(1300, 800)]:
		var t := Time.get_ticks_usec(); var before: float = m.ui_scale; root.size = z; print("set ", (Time.get_ticks_usec() - t) / 1000.0); for k in 24: t = Time.get_ticks_usec(); await process_frame; var e := (Time.get_ticks_usec() - t) / 1000.0; if e > 25: print("  frame ", k, " ", e, " scale ", before, " ", m.ui_scale)
	for n in 3000: await process_frame; if m._holes.is_empty(): print('holes gone after ', n); break
	quit()
