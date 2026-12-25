extends SceneTree
## The help against held back clicks: does it start, end and cost little? -- x
func _init() -> void: play.call_deferred()
func play() -> void:
	change_scene_to_file("res://main.tscn"); for i in 10: await process_frame
	var m = current_scene; var bad := 0; m.set_process(false)
	if OS.get_name() == "macOS" and not m._counter: print("FAIL counter missing"); bad += 1
	m._let_through(); m._owed = 1; m._owed_at = Time.get_ticks_msec(); var t := Time.get_ticks_usec(); m._let_through(); t = Time.get_ticks_usec() - t
	if t < 10000 or t > 18000: print("FAIL waits ", t); bad += 1
	var n := 0; t = Time.get_ticks_usec(); while Time.get_ticks_usec() - t < 14000: DisplayServer.process_events(); OS.delay_usec(120); n += 1
	print("answers per frame ", n); m._owed = 1; m._soft -= 1; t = Time.get_ticks_usec(); m._let_through(); t = Time.get_ticks_usec() - t
	if m._owed or t > 5000: print("FAIL does not end ", m._owed, " ", t); bad += 1
	m._owed = 1; m._owed_at = Time.get_ticks_msec() - 2000; m._moved_at = -9999; m._let_through()
	if m._owed: print("FAIL never gives up"); bad += 1
	print("ALL PASSED" if not bad else "%d FAILED" % bad); quit()
