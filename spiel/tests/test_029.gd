extends SceneTree
## New versions, key names and the page with the licences.
var bad := 0; var m
func ok(t: String, good: bool, v = "") -> void: print("PASS " if good else "FAIL ", t, " ", v); bad += int(not good)
func _init() -> void: play.call_deferred()
func play() -> void:
	ok("numbers, not letters", Neues.newer("0.10.0", "0.9.1") and not Neues.newer("0.9.1", "0.10.0") and Neues.newer("1.0.0", "0.99.9"))
	ok("the same is not newer", not Neues.newer("0.29.0", "0.29.0")); ok("nonsense is ignored", not Neues.newer("9.9", "0.1.0") and not Neues.newer("", "0.1.0") and not Neues.newer("1.0.0\n[url]", "0.1.0"))
	var n := Neues.new(); root.add_child(n); var hits := [0]; n.found.connect(func(): hits[0] += 1)
	for t in ["", "{", "[]", "null", "{\"tag_name\": 5}", "{\"tag_name\": \"v0.28.0\"}"]: n.read(t, "0.29.0")
	ok("broken or old answers change nothing", n.version == "" and hits[0] == 0); n.read("{\"tag_name\": \"v0.30.0\"}", "0.29.0"); ok("a newer one is told", n.version == "0.30.0" and hits[0] == 1)
	var ui_ := load("res://ui.gd"); ok("keys on Windows", ui_.key("⌘Z  ⇧⌘Z", false) == "Strg+Z  Strg+Shift+Z" and ui_.key("⌘Q", false) == "Alt+F4"); ok("keys on the Mac", ui_.key("⌘S", true) == "⌘S")
	ok("licences are there", Neues.licences().contains("Juan Linietsky") and Neues.licences().length() > 20000, Neues.licences().length())
	change_scene_to_file("res://main.tscn")
	for i in 8: await process_frame
	m = current_scene; m.autosave = false; m.ui.open_menu("start"); await process_frame; var menu = m.ui.menu
	ok("no hint without a new version", menu.stage.find_child("Neu", true, false) == null); menu.news.read("{\"tag_name\": \"v9.0.0\"}", m.ui.VERSION); await process_frame; await process_frame
	var b: Button = menu.stage.find_child("Neu", true, false); ok("the hint stands at the top right", b != null and m.get_viewport_rect().encloses(b.get_global_rect()) and b.text.contains("9.0.0"))
	if OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		var out: String = OS.get_cmdline_user_args()[0]
		for p in ["start", "credits", "licence", "options"]:
			menu.go(p)
			for i in 20: await process_frame
			await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png("%s/%s.png" % [out, p])
	menu.go("licence"); await process_frame; ok("the licence page opens", menu.page == "licence")
	print("FAILED %d" % bad if bad else "ALL PASSED"); quit()
