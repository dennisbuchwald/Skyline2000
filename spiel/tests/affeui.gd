extends SceneTree
## Presses everything in the running game at random. -- SEED SECONDS SAVE
var m; var r := RandomNumberGenerator.new(); var bad := {}; var last := ""; var trail := []; var n_press := {}
const SKIP := ["Beenden", "Spiel beenden"]
func fail(n: String, info = "") -> void:
	if not bad.has(n): bad[n] = [0, "%s | after %s" % [info, trail.slice(-6)]]
	bad[n][0] += 1
func frames(n: int) -> void: for i in n: await process_frame
func say(t: String) -> void: trail.append(t); printerr("STEP ", t)
func mouse(p: Vector2, down, b := 1, shift := false) -> void:
	var f: float = root.content_scale_factor; var e
	if down == null: e = InputEventMouseMotion.new()
	else: e = InputEventMouseButton.new(); e.button_index = b; e.pressed = down
	e.position = p * f; e.global_position = p * f; e.shift_pressed = shift; Input.parse_input_event(e)
func key(k: int, cmd := false, shift := false) -> void:
	for d in [true, false]:
		var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = d; e.shift_pressed = shift; e.meta_pressed = cmd; Input.parse_input_event(e)
func buttons(p: Node, o: Array) -> Array:
	if p is Button and p.is_visible_in_tree() and not p.disabled and p.text not in SKIP: o.append(p)
	for c in p.get_children(true): buttons(c, o)
	return o
func spot() -> Vector2: var z: Vector2 = m.get_viewport_rect().size; return Vector2(r.randf_range(0, z.x), r.randf_range(0, z.y))
func _init() -> void: play.call_deferred()
func play() -> void:
	if ProjectSettings.get_setting("application/config/name") != "Skyline Test": print("Only in a copy named Skyline Test: it saves, loads and deletes cities"); quit(); return
	var a := OS.get_cmdline_user_args(); r.seed = int(a[0]); seed(int(a[0])); change_scene_to_file("res://main.tscn"); await frames(8); m = current_scene; m.autosave = false
	if m.ui.menu: m.ui.menu.hide()
	m.ui.hud.show(); m.ui.founding = null; m.playing = true; m.sim.restore(a[2]); m.sim.all_unlocked = r.randf() < .8; m.sim.money = 400000; m.redraw_all(); m.ui.fresh(); m.cam.position = m.pos_i(m.sim.start); await frames(4)
	auto_accept_quit = false; Engine.max_fps = 0; var began := Time.get_ticks_msec(); var steps := 0; var slow := []
	while Time.get_ticks_msec() - began < int(a[1]) * 1000:
		steps += 1; var w := r.randf(); if m.sim.money < 50000: m.sim.money = 400000
		if w < .5:
			var all := buttons(root, [])
			if all:
				var b: Button = all[r.randi() % all.size()]; var name_ := b.text if b.text else b.tooltip_text.get_slice("\n", 0); say("button " + name_); n_press[name_] = 1; var p := b.get_global_rect().get_center()
				if r.randf() < .3: b.pressed.emit()
				else: mouse(p, null); await frames(1); mouse(p, true); await frames(1); mouse(p, false)
		elif w < .75:
			var p := spot(); var q := p if r.randf() < .3 else (p + Vector2(r.randf_range(-300, 300), r.randf_range(-200, 200))).clamp(Vector2(2, 2), m.get_viewport_rect().size - Vector2(2, 2)); var b := 1 if r.randf() < .85 else 2; var sh := r.randf() < .1
			say("drag %d %s %s tool %s %s" % [b, p.round(), q.round(), m.tool, m.opt]); mouse(p, null, b, sh); await frames(1); mouse(p, true, b, sh); await frames(1)
			for k in 3: mouse(p.lerp(q, (k + 1) / 3.0), null, b, sh); await frames(1)
			if r.randf() < .1: key(KEY_ESCAPE)
			mouse(q, false, b, sh)
		elif w < .9:
			var k: int = [KEY_ESCAPE, KEY_SPACE, KEY_TAB, KEY_L, KEY_P, KEY_F1, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_A + r.randi() % 26, KEY_A + r.randi() % 26, KEY_A + r.randi() % 26, KEY_Z, KEY_Z, KEY_S][r.randi() % 21]; var c := k == KEY_Z or k == KEY_S; var sh := r.randf() < .3; say("key %s %s %s" % [OS.get_keycode_string(k), c, sh]); key(k, c, sh)
		elif w < .95: say("wheel"); var p := spot(); for k in 6: mouse(p, true, 4 + r.randi() % 2); mouse(p, false, 4)
		elif w < .97: say("jump"); m.cam.position = m.pos_i(r.randi() % (Sim.N * Sim.N)); m.cam.zoom = Vector2.ONE * r.randf_range(.15, 1.4); m.move(Vector2.ZERO)
		else: say("size"); root.size = Vector2i(r.randi_range(1180, 2600), r.randi_range(700, 1500))
		var t := Time.get_ticks_usec(); await frames(1); t = Time.get_ticks_usec() - t; await frames(r.randi() % 3)
		if t > 60000: slow.append([t / 1000, trail.back()])
		if m.ui.founding and r.randf() < .15: say("close"); m.ui.close_founding()
		if m.ui.menu and m.ui.menu.visible and r.randf() < .15 and m.playing: say("leave"); m.ui.leave_menu()
		if not is_finite(m.cam.position.x) or not is_finite(m.cam.zoom.x) or m.cam.zoom.x <= 0: fail("camera lost", [m.cam.position, m.cam.zoom])
		if m.sim.tile.size() != Sim.N * Sim.N: fail("wrong size")
	slow.sort_custom(func(x, y): return x[0] > y[0])
	print("seed ", a[0], " steps ", steps, " different buttons ", n_press.size(), " day ", m.sim.day, " people ", m.sim.residents(), " nodes ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), " orphans ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), " slow ", slow.size(), " ", slow.slice(0, 6))
	for k in bad: print("  BAD ", k, " x", bad[k][0], "  ", bad[k][1])
	print("  ALL PASSED" if not bad else "  FAILED"); quit()
