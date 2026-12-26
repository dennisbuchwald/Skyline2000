extends SceneTree
## Reads the newspaper aloud, to check the tone. -- SEED FROM TO (issues)
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var s := Sim.new({}, int(a[0]))
	for n in int(a[2]):
		s.issue = n; s.day = n * 14 * 25; var p := Kurier.pages(s); if n < int(a[1]): continue
		for q in p: print(n, " (", Kurier.era(s), ") [", q.part, "] ", q.head, " | ", q.text)
	quit()
