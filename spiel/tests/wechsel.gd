extends SceneTree
## How long a change of the tool group takes: script time and the longest frame after it. -- SAVE
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	var m = current_scene; m.autosave = false; if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.ui.guide_off = true; m.playing = true; m.sim.restore(OS.get_cmdline_user_args()[0]); m.redraw_all(); m.ui.set_speed(1)
	for i in 150: await process_frame
	for round_ in 2: for g in ["roads", "transit", "power", "waters", "zones", "safety", "care", "green", "transit", "roads", "look"]:
		var t := Time.get_ticks_usec(); m.ui.choose(g); var own := Time.get_ticks_usec() - t; var f := []; var last := t
		for k in 8: await process_frame; var u := Time.get_ticks_usec(); f.append(snappedf((u - last) / 1000.0, .1)); last = u
		print("%s choose %.1f ms, frames %s" % [g, own / 1000.0, f]); for i in 20: await process_frame
	quit()
