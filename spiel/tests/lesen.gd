extends SceneTree
## Reads the newspaper aloud, to check the tone. -- SEED YEAR...
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var s := Sim.new({}, int(a[0]))
	for m in 3600: 
		s.day = m * 25; var p := Kurier.pages(s); if not str(2000 + m / 12) in a: continue
		for q in p: print(2000 + m / 12, "-", m % 12 + 1, " [", q.part, "] ", q.head, " | ", q.text)
	quit()
