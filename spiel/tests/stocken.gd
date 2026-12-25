extends SceneTree
## Finds single long frames while dragging. -- OUT [SAVE]
var m
func ev(p: Vector2, down) -> void:
	var f: float = root.content_scale_factor; var e
	if down == null: e = InputEventMouseMotion.new(); e.button_mask = 1
	else: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down
	e.position = p * f; e.global_position = p * f; Input.parse_input_event(e)
func _init() -> void: play.call_deferred()
func play() -> void:
	var args := OS.get_cmdline_user_args(); change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.autosave = false; if args.size() > 1: m.sim.restore(args[1]); m.redraw_all()
	for i in 90: await process_frame
	m.sim.money = 9999999
	for round_ in 3:
		for k in ["roads", "homes", "work"]:
			m.ui.choose(k); for i in 20: await process_frame
			var mid: Vector2 = m.get_viewport_rect().size / 2 + Vector2(40, -60 + round_ * 60); ev(mid, null); await process_frame; ev(mid, true); var log_ := []
			for i in 60:
				ev(mid + Vector2(i * 5, i * 2), null); var t := Time.get_ticks_usec(); await process_frame; var d := (Time.get_ticks_usec() - t) / 1000.0
				if d > 33: log_.append("f%d %.0fms cells %d day %d" % [i, d, m.plan.cells.size() if m.plan else -1, m.sim.day % 25])
			ev(mid + Vector2(300, 120), false)
			for i in 30:
				var t := Time.get_ticks_usec(); await process_frame; var d := (Time.get_ticks_usec() - t) / 1000.0
				if d > 33: log_.append("after f%d %.0fms day %d" % [i, d, m.sim.day % 25])
			print(round_, " ", k, " ", log_)
	quit()
