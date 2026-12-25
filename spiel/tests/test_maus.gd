extends SceneTree
## The mouse asked from the system: events that come half a second late must not build twice. Needs a window.
var bad := 0; var m
func _init() -> void: play.call_deferred()
func check(n: String, ok: bool, info = "") -> void:
	print("%s %s %s" % ["PASS" if ok else "FAIL", n, info]); if not ok: bad += 1
func spot(i: int) -> Vector2: return (m.pos_i(i) + Vector2(0, 16) - m.cam.position) * m.cam.zoom + m.get_viewport_rect().size / 2
func late(p: Vector2, down = null) -> void: # the real event
	var e = InputEventMouseMotion.new() if down == null else InputEventMouseButton.new()
	if down != null: e.button_index = 1; e.pressed = down
	e.position = p; m._unhandled_input(e)
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 8: await process_frame
	m = current_scene; m.new_city("easy", MapMaker.make("plain", 5, .0, .0, .0)); m.set_process(false); m.direct = true; m.ui.guide_off = true; m.ui.set_speed(0); m.ui.choose("look"); for i in 5: await process_frame
	var s: Sim = m.sim; var a := s.start; var b := a + 8 * Sim.N; m.cam.position = m.pos_i(a); m.set_tool("road")
	m._ask_mouse(false, spot(a)); check("hover follows", m.hover == a); m._ask_mouse(true, spot(a)); check("press is seen at once", m.drag_from == a)
	m._ask_mouse(true, spot(b)); check("drag follows without any event", m.hover == b and m.plan.cells.size() == 9, m.plan.cells.size())
	late(spot(a), true); late(spot(a)); check("late press and motion change nothing", m.drag_from == a and m.hover == b)
	m._ask_mouse(false, spot(b)); check("release builds", s.tile[b] != 0 and s.history.size() == 1 and m.drag_from < 0); late(spot(b), false); check("late release builds nothing", s.history.size() == 1 and m.drag_from < 0)
	# a quick click: both events come after the fact
	m.set_tool("tree"); var c := a + 3; var n := s.history.size(); m._ask_mouse(true, spot(c)); m._ask_mouse(false, spot(c)); late(spot(c), true); late(spot(c), false); check("one click, one tree", s.history.size() == n + 1, s.history.size() - n)
	# events on time, the system state one frame behind
	n = s.history.size(); c = a + 5; m._ask_mouse(false, spot(c)); late(spot(c), true); m._ask_mouse(true, spot(c)); late(spot(c), false); m._ask_mouse(false, spot(c)); check("events on time build once", s.history.size() == n + 1, s.history.size() - n)
	# too fast for the frame: only the events tell of it
	n = s.history.size(); c = a + 7; m._ask_mouse(false, spot(c)); late(spot(c), true); late(spot(c), false); m._ask_mouse(false, spot(c)); check("very short click counts", s.history.size() == n + 1, s.history.size() - n)
	# pressing on the interface must not start a street behind it
	m.set_tool("road"); n = s.history.size(); m._ask_mouse(false, Vector2(-50, 20)); m._ask_mouse(true, Vector2(-50, 20)); m._ask_mouse(true, spot(c)); check("a press outside starts nothing", m.drag_from < 0); m._ask_mouse(false, spot(c)); check("and builds nothing", s.history.size() == n)
	# an open menu lies over the map, the click only closes it
	m._ask_mouse(false, spot(c)); var pop := PopupMenu.new(); pop.add_item("Speichern"); root.add_child(pop); pop.popup(Rect2i(300, 300, 200, 100)); for i in 3: await process_frame
	m._ask_mouse(false, spot(c)); pop.hide(); m._ask_mouse(true, spot(c)); check("click with an open menu builds nothing", m.drag_from < 0); m._ask_mouse(false, spot(c)); check("still nothing", s.history.size() == n); pop.queue_free(); await process_frame
	m._ask_mouse(false, spot(c)); m.set_tool("look"); var p: Vector2 = m.cam.position; m._ask_mouse(true, spot(c)); m._ask_mouse(true, spot(c) + Vector2(60, 0)); check("the map can be dragged", m.cam.position.x < p.x - 20, m.cam.position - p); m._ask_mouse(false, spot(c)); check("and stops", not m.panning)
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
