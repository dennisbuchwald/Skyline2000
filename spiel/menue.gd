extends Control
## Start menu, new city, saved cities. Lies above the running city.

const YELLOW := Color("ffd21f")
const INK := Color("16181a")
## name, kind, text, seed, hills, water, trees
const MAPS := [
	["Silberfluss", "river", "Ein breiter Fluss teilt sanfte Hügel. Viel Platz auf beiden Seiten und ein guter Start für neue Bürgermeister.", 11, .4, .5, .5],
	["Waldschlucht", "river", "Der Fluss schlängelt sich durch dichten Wald und steile Hänge. Wer hier baut, braucht Brücken.", 48, .8, .7, .8],
	["Möwenstrand", "coast", "Langer Strand, dahinter viel flaches Land. Ideal für einen Hafen.", 7, .4, .5, .4],
	["Steilküste", "coast", "Schmaler Küstenstreifen, dahinter hohe Berge. Jedes ebene Feld ist wertvoll.", 23, .9, .6, .6],
	["Bärenkamm", "mountains", "Hohe Berge und viel Wald. Windräder arbeiten hier besonders gut.", 5, .7, .3, .6],
	["Spiegelsee", "mountains", "Ein See zwischen kahlen Bergketten. Die Täler warten auf deine erste Straße.", 31, 1.0, .7, .3],
	["Krabbeninsel", "islands", "Eine große Insel mit kleinen Nachbarn. Wasser gibt es überall, Platz nicht.", 9, .4, .6, .5],
	["Sieben Schwestern", "islands", "Viele kleine Inseln. Nur für Leute, die Brücken lieben.", 77, .7, .9, .7],
	["Großes Feld", "plain", "Flach bis zum Horizont. Du kannst sofort loslegen.", 3, .1, .2, .3],
	["Tausend Bäume", "plain", "Flaches Land unter dichtem Wald, dazwischen kleine Seen.", 64, .4, .5, .9],
	["Nebelfjord", "fjord", "Schmale Meeresarme zwischen steilen Bergen. Gebaut wird am Ufer oder ganz oben.", 3, .5, .5, .5],
	["Storchendelta", "delta", "Ein Fluss teilt sich in viele Arme. Flaches Land in Streifen, jeder Streifen ein Stadtteil.", 3, .5, .5, .4],
	["Dünenhaken", "spit", "Eine schmale Insel schützt die Küste. Dazwischen liegt ruhiges Wasser für Häfen.", 3, .5, .5, .3],
	["Zwillingsgipfel", "twins", "Zwei große Berge bewachen ein grünes Tal. Den Fluss dazwischen teilen sie sich.", 2, .6, .5, .5],
	["Libellenseen", "lakes", "Mehr Seen, als jemand zählen will. Fast jedes Haus bekommt Wasserblick.", 3, .4, .5, .5],
	["Fährenge", "strait", "Zwei Ufer kommen sich in der Mitte ganz nah. Eine Brücke macht daraus eine Stadt.", 3, .5, .5, .5]]
const WISH := "https://github.com/dennisbuchwald/Skyline2000/issues/new?template=stadt.yml" ## where players ask for their own city
const NAMES := ["Neu-Heilbronn", "Taubenau", "Sonnenfurt", "Lindenbrück", "Rosenhafen", "Goldstetten", "Möwenburg", "Apfelbach", "Kieselheim", "Sternwerder", "Birkenfelde", "Funkelstadt", "Marienau", "Weinhalde", "Wolkenstein", "Blaufurt"]

var ui
var main
var page := ""
var chosen := 0 ## index in MAPS, MAPS.size() is a map of your own
var wish := {"title": "", "disasters": true, "all_unlocked": false, "rich": false}
var guide := true
var back_pic: TextureRect
var shade: TextureRect
var stage: Control ## what belongs to the current page
var frames := 0
var news := Neues.new()

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP; var dark := ColorRect.new(); dark.color = Color("17313d"); add_child(dark); dark.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	back_pic = TextureRect.new(); back_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; add_child(back_pic); back_pic.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0, .38, .62]); g.colors = PackedColorArray([Color(.03, .08, .11, .82), Color(.03, .08, .11, .35), Color(.03, .08, .11, 0)]); var gt := GradientTexture2D.new(); gt.gradient = g
	shade = TextureRect.new(); shade.texture = gt; shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; add_child(shade); shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	stage = Control.new(); stage.mouse_filter = MOUSE_FILTER_IGNORE; add_child(stage); stage.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for q in [dark, back_pic, shade]: q.mouse_filter = MOUSE_FILTER_IGNORE
	var ver: Label = ui._label(self, "Beta " + ui.VERSION, 13, Color.WHITE); ver.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .8)); ver.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT); ver.grow_vertical = GROW_DIRECTION_BEGIN; ver.offset_left = 14; ver.offset_bottom = -7; ver.offset_top = -7
	add_child(news); news.found.connect(func(): if page == "start": go("start"))
	if main.autosave and ui.settings.news: news.ask(ui.VERSION)

func _process(_dt: float) -> void: # the city below is not drawn, but its picture for the list has to be finished first
	if not visible: frames = 0; return
	frames += 1
	if frames == 6: main.hide()

func go(p: String) -> void:
	page = p; for c in stage.get_children(): stage.remove_child(c); c.queue_free()
	shade.visible = p != "new"
	if p == "new": _new(); return
	_back(load("res://grafik/menue/stadt.jpg"), true); _start()
	match p:
		"load": _load()
		"ready": _ready_made()
		"options": ui.options(_card("Einstellungen"), false)
		"credits": _credits()
		"licence": _licence()

func back() -> void: # Esc
	if page != "start": go("start")
	elif main.playing: ui.leave_menu()

func _back(t: Texture2D, cover: bool) -> void: back_pic.texture = t; back_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
func _box(at: Rect2, pad := 14) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", ui.box(Color("0f1d25ed"), 8, pad)); stage.add_child(p); p.position = at.position; p.custom_minimum_size = at.size; return p
func _card(t: String) -> VBoxContainer: # right of the list
	var p := _box(Rect2(440, 224, 440, 0), 18); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9); p.add_child(v); ui._label(v, t, 20); return v

func _start() -> void:
	var logo := TextureRect.new(); logo.texture = load("res://grafik/zeichen/logo.svg"); logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; stage.add_child(logo); logo.position = Vector2(84, 86); logo.size = Vector2(103, 92)
	var bold := SystemFont.new(); bold.font_names = ui.root.theme.default_font.font_names; bold.font_weight = 700
	var a: Label = ui._label(stage, "Skyline", 52, Color.WHITE); a.add_theme_font_override("font", bold); a.position = Vector2(205, 80); var b: Label = ui._label(stage, "2000", 26, YELLOW); b.add_theme_font_override("font", bold); b.position = Vector2(206, 143)
	var list: Array = main.cities(); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); _box(Rect2(84, 224, 340, 0), 8).add_child(v); var on: bool = main.playing or not list.is_empty()
	for q in [["b243", "Weiterspielen", resume, on, ""], ["i_raster", "Neue Stadt", go.bind("new"), true, "new"], ["b140", "Stadt laden", go.bind("load"), not list.is_empty(), "load"], ["b269", "Fertige Städte", go.bind("ready"), true, "ready"], ["b200", "Einstellungen", go.bind("options"), true, "options"], ["b213", "Mitwirkende", go.bind("credits"), true, "credits"], ["s3", "Beenden", main.quit, true, ""]]:
		if not q[3]: continue
		var k: Button = ui._button(v, q[1], q[2]); k.icon = ui.thumb(q[0], true); k.expand_icon = true; k.add_theme_constant_override("icon_max_width", 44); k.add_theme_constant_override("h_separation", 14); k.custom_minimum_size.y = 56; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; k.add_theme_font_size_override("font_size", 19); k.add_theme_font_override("font", ui.strong)
		var here: bool = q[4] != "" and q[4] == page
		k.add_theme_stylebox_override("normal", ui.box(Color(1, 1, 1, .14) if here else Color.TRANSPARENT, 5, 6)); k.add_theme_stylebox_override("hover", ui.box(Color("d9efe3"), 5, 6)); k.add_theme_color_override("font_hover_color", Color("12232d"))
	if news.version and ui.settings.news: _newer()
	if not on: return
	var o: Dictionary = {"title": main.sim.title, "people": main.sim.residents(), "rank": main.sim.rank()} if main.playing else list[0]
	_sign(o)
func _newer() -> void: # top right, a click opens the page with the downloads
	var b: Button = ui._button(stage, "Version %s ist da. Jetzt laden" % news.version, news.open); b.name = "Neu"; b.tooltip_text = "Öffnet die Seite bei GitHub. Deine Städte bleiben erhalten."
	b.add_theme_font_size_override("font_size", 18); b.add_theme_font_override("font", ui.strong)
	for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, ui.box(YELLOW if k == "normal" else Color("ffe05c"), 7, 14))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, INK)
	b.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT); b.grow_horizontal = GROW_DIRECTION_BEGIN; b.offset_right = -36; b.offset_left = -36; b.offset_top = 36
func _sign(o: Dictionary) -> void: # the yellow town sign at the bottom right
	var w := Control.new(); w.mouse_filter = MOUSE_FILTER_IGNORE; stage.add_child(w); w.set_anchors_and_offsets_preset(PRESET_BOTTOM_RIGHT)
	var b: Button = ui._button(w, "", resume); b.tooltip_text = "Weiterspielen"
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -2); v.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(v)
	var big: Label = ui._label(v, o.title, 34 if o.title.length() < 20 else 24, Color("111111")); big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; var bold := SystemFont.new(); bold.font_names = ui.root.theme.default_font.font_names; bold.font_weight = 700; big.add_theme_font_override("font", bold)
	ui._label(v, _facts(o), 14, Color("111111")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var size_ := v.get_combined_minimum_size() + Vector2(76, 40); b.size = size_; v.position = Vector2(38, 20); v.size = size_ - Vector2(76, 40); w.position -= size_ + Vector2(84, 84)
	for k in ["normal", "hover", "pressed"]:
		var s: StyleBoxFlat = ui.box(YELLOW if k == "normal" else Color("ffe05c"), 8, 0); s.set_border_width_all(4); s.border_color = Color("111111"); s.shadow_color = YELLOW; s.shadow_size = 5; b.add_theme_stylebox_override(k, s)
	w.draw.connect(func(): for x in [.22, .78]: w.draw_rect(Rect2(size_.x * x - 5, size_.y, 10, 100), Color("8b979b")))
func _facts(o: Dictionary) -> String: return "%s, %s Einwohner" % [o.get("rank", "Stadt"), ui.num(int(o.people))] if int(o.people) >= 0 else "Hier warst du zuletzt"

func resume() -> void:
	if main.playing: ui.leave_menu(); return
	open(main.cities()[0])
func open(o: Dictionary) -> void:
	if main.load_city(o): ui.guide_off = main.sim.residents() >= 200; ui._old_speed = 1; ui.leave_menu(); ui.toast("Willkommen zurück in %s" % main.sim.title, true)
	else: ui.toast("Dieser Spielstand lässt sich nicht öffnen")

## Real cities to look at and to play on, by state. Saving makes a city of your own, the original stays. daten/staedte.json comes from werkzeuge/staedte_packen.py.
static func ready_cities() -> Array: return JSON.parse_string(FileAccess.get_file_as_string("res://daten/staedte.json"))
func _ready_made() -> void:
	var v := _card("Fertige Städte"); var list := ready_cities(); var groups := [] # [heading, grid, buttons]
	ui._label(v, "%d Städte auf großer Karte, alles freigeschaltet. Du spielst mit einer Kopie." % list.size(), 13, ui.SOFT)
	var find := LineEdit.new(); find.placeholder_text = "Stadt oder Bundesland suchen"; find.clear_button_enabled = true; v.add_child(find)
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc); var l := VBoxContainer.new(); l.add_theme_constant_override("separation", 7); sc.add_child(l); sc.custom_minimum_size = Vector2(586, clampf(get_viewport_rect().size.y - 440, 200, 640))
	for o: Dictionary in list:
		if groups.is_empty() or groups.back()[2] != o.state:
			var head: Label = ui._label(l, o.state, 15, YELLOW); var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); l.add_child(g); groups.append([head, g, o.state])
		o.path = "res://staedte/%s.stadt" % o.key; var b: Button = ui._button(groups.back()[1], "", _take.bind(o)); b.custom_minimum_size = Vector2(184, 158); b.tooltip_text = o.text; b.set_meta("city", o)
		var pic := TextureRect.new(); pic.texture = load("res://staedte/%s.jpg" % o.key); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; pic.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(pic); pic.position = Vector2(5, 5); pic.size = Vector2(174, 104)
		var x := VBoxContainer.new(); x.add_theme_constant_override("separation", -2); x.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(x); x.position = Vector2(10, 111); ui._label(x, o.title, 16); ui._label(x, "%s Einwohner" % ui.num(int(o.people)), 12, ui.SOFT)
	var none: Label = ui._label(l, "Noch nicht dabei. Wünsch sie dir unten.", 14, ui.SOFT); none.visible = false
	find.text_changed.connect(func(w: String):
		var some := false; w = w.strip_edges().to_lower()
		for g in groups:
			var any := false
			for b in g[1].get_children(): b.visible = w == "" or w in b.get_meta("city").title.to_lower() or w in g[2].to_lower(); any = any or b.visible
			g[0].visible = any; g[1].visible = any; some = some or any
		none.visible = not some; sc.scroll_vertical = 0)
	ui._button(v, "Deine Stadt fehlt? Wünsch sie dir auf GitHub", func(): OS.shell_open(WISH))
func _take(o: Dictionary) -> void:
	if main.load_city(o): main.cam.position = main.pos(o.at[0], o.at[1]); main.redraw_all(); ui.guide_off = true; ui._old_speed = 1; ui.leave_menu(); ui.toast("Willkommen in %s" % main.sim.title, true)
	else: ui.toast("Diese Stadt lässt sich nicht öffnen")

func _load() -> void:
	var v := _card("Stadt laden"); var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc); var l := VBoxContainer.new(); l.size_flags_horizontal = SIZE_EXPAND_FILL; l.add_theme_constant_override("separation", 6); sc.add_child(l); var list: Array = main.cities()
	for o: Dictionary in list:
		var h := HBoxContainer.new(); h.size_flags_horizontal = SIZE_EXPAND_FILL; l.add_child(h); var b: Button = ui._button(h, "", open.bind(o)); b.custom_minimum_size = Vector2(0, 84); b.size_flags_horizontal = SIZE_EXPAND_FILL; b.set_meta("city", o)
		var pic := TextureRect.new(); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; pic.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(pic); pic.position = Vector2(6, 6); pic.size = Vector2(115, 72)
		var file: String = o.path.get_basename() + ".jpg"; pic.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(file))) if FileAccess.file_exists(file) else ui.thumb("b140", true)
		if not FileAccess.file_exists(file): pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var t := Time.get_datetime_dict_from_unix_time(int(o.time) + Time.get_time_zone_from_system().bias * 60); var when := "%d. %s, %02d:%02d Uhr" % [t.day, ui.MONTH_NAMES[t.month - 1], t.hour, t.minute]
		var x := VBoxContainer.new(); x.add_theme_constant_override("separation", 0); x.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(x); x.position = Vector2(134, 11); ui._label(x, o.title, 16)
		ui._label(x, _facts(o) if int(o.people) >= 0 else "Ohne Bild und Zahlen", 13, ui.SOFT); ui._label(x, ("Automatisch, " if o.auto else "") + when, 13, ui.SOFT)
		var d: Button = ui._button(h, "×", func(): _drop(o)); d.tooltip_text = "In den Papierkorb legen"; d.custom_minimum_size.x = 34
	sc.custom_minimum_size.y = minf(list.size() * 90, 450)
	if not list: go("start")
func _drop(o: Dictionary) -> void:
	for c in stage.get_children(): stage.remove_child(c); c.queue_free()
	_start(); var v := _card("%s in den Papierkorb legen?" % o.title); ui._label(v, "Du kannst den Spielstand dort wiederherstellen.", 14, ui.SOFT); var h := HBoxContainer.new(); v.add_child(h); ui._button(h, "In den Papierkorb", func(): main.drop_city(o); go("load")); ui._button(h, "Behalten", go.bind("load"))

func _credits() -> void:
	var v := _card("Mitwirkende")
	for q in [["Vorbild", "Die Städtebau-Klassiker der 90er"], ["Gebäude und Symbole", "Eigene 3D-Modelle, gerendert in Blender"], ["Spiel-Engine", "Godot Engine, MIT-Lizenz, godotengine.org"], ["Karten der Städte", "© OpenStreetMap-Mitwirkende, ODbL"]]: ui._label(v, q[0], 13, ui.SOFT); ui._label(v, q[1], 16)
	ui._button(v, "Lizenzen der Spiel-Engine", func(): go("licence"))
	ui._label(v, "Danke fürs Bauen!", 16, YELLOW)
func _licence() -> void: # the engine asks for this text to come along
	var v := _card("Lizenzen der Spiel-Engine"); var t := TextEdit.new(); t.text = Neues.licences(); t.editable = false; t.add_theme_color_override("font_readonly_color", Color("d6e3e8")); t.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY; t.add_theme_font_size_override("font_size", 12); t.custom_minimum_size = Vector2(560, 440); v.add_child(t); ui._button(v, "Zurück", go.bind("credits"))

# --- new city -----------------------------------------------------------

func _new() -> void:
	if not wish.title: wish.title = NAMES[0] if main.cities().is_empty() else NAMES.pick_random()
	var p := _box(Rect2(24, 24, 300, 0), 0); var all := VBoxContainer.new(); all.add_theme_constant_override("separation", 0); p.add_child(all); var top: Button = ui._button(all, "‹  Neue Stadt", go.bind("start")); top.alignment = HORIZONTAL_ALIGNMENT_LEFT; top.add_theme_font_size_override("font_size", 16)
	for k in [["normal", Color("0b161c")], ["hover", Color("1b2f39")]]: var s: StyleBoxFlat = ui.box(k[1], 0, 10); s.content_margin_left = 14; s.corner_radius_top_left = 8; s.corner_radius_top_right = 8; top.add_theme_stylebox_override(k[0], s)
	var m := MarginContainer.new(); for e in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + e, 14)
	all.add_child(m); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); m.add_child(v)
	ui._label(v, "Stadtname", 14, ui.SOFT); var h := HBoxContainer.new(); v.add_child(h); var e := LineEdit.new(); e.text = wish.title; e.max_length = 24; e.size_flags_horizontal = SIZE_EXPAND_FILL; e.add_theme_font_size_override("font_size", 18); h.add_child(e); e.text_changed.connect(func(t): wish.title = t.strip_edges()); e.text_submitted.connect(func(_t): e.release_focus())
	ui._pic(h, load("res://grafik/zeichen/wuerfel.svg"), "Namen würfeln", func(): _dice(); e.text = wish.title, 42, 24)
	ui._label(v, "Schwierigkeit", 14, ui.SOFT); var note := Label.new(); ui._pickone(v, [["easy", "Leicht"], ["normal", "Mittel"], ["hard", "Schwer"]], ui.new_map.level, func(k): ui.new_map.level = k; note.text = _note())
	note.text = _note(); note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; note.add_theme_font_size_override("font_size", 12); note.add_theme_color_override("font_color", ui.SOFT); note.custom_minimum_size = Vector2(270, 50); v.add_child(note)
	ui._label(v, "Größe", 14, ui.SOFT); ui._pickone(v, [[128, "Klassisch"], [256, "Groß, 4×"]], ui.new_map.size, func(k): ui.new_map.size = k; _preview())
	ui._switch(v, "Katastrophen", wish.disasters, func(x): wish.disasters = x); ui._switch(v, "Alles freischalten", wish.all_unlocked, func(x): wish.all_unlocked = x); ui._switch(v, "Unbegrenztes Geld", wish.rich, func(x): wish.rich = x); ui._switch(v, "Erste Schritte zeigen", guide, func(x): guide = x)
	var b: Button = ui._button(v, "Stadt gründen", _found); b.add_theme_font_size_override("font_size", 18); b.add_theme_font_override("font", ui.strong); b.custom_minimum_size.y = 46; b.name = "Los"
	for k in [["normal", YELLOW], ["hover", Color("ffe05c")], ["pressed", Color("ffe05c")]]: b.add_theme_stylebox_override(k[0], ui.box(k[1], 6, 9))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, INK)
	card = _box(Rect2(0, 24, 300, 0)); card.set_anchors_and_offsets_preset(PRESET_TOP_RIGHT); card.grow_horizontal = GROW_DIRECTION_BEGIN; card.offset_right = -24; card.offset_left = -324; card.offset_top = 24
	var strip := _box(Rect2(0, 0, 0, 0), 10); strip.set_anchors_preset(PRESET_BOTTOM_WIDE); strip.grow_vertical = GROW_DIRECTION_BEGIN; strip.offset_left = 24; strip.offset_right = -24; strip.offset_bottom = -34; strip.offset_top = -34
	var r := GridContainer.new(); r.columns = ceili((MAPS.size() + 1) / 2.0); r.size_flags_horizontal = SIZE_SHRINK_CENTER; r.add_theme_constant_override("h_separation", 6); r.add_theme_constant_override("v_separation", 4); strip.add_child(r); var g := ButtonGroup.new()
	for n in MAPS.size() + 1:
		var own := n == MAPS.size(); var k: Button = ui._button(r, "Eigene Karte" if own else MAPS[n][0], func(): chosen = n; _choose_map(), true); k.button_group = g; k.set_pressed_no_signal(n == chosen); k.icon = load("res://grafik/zeichen/wuerfel.svg" if own else "res://grafik/menue/mini%d.png" % n); k.expand_icon = true; k.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; k.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP; k.custom_minimum_size = Vector2(116, 92); k.add_theme_font_override("font", ui.strong); k.add_theme_font_size_override("font_size", 12); k.tooltip_text = "" if own else MAPS[n][2]
		k.add_theme_stylebox_override("normal", ui.box(Color.TRANSPARENT, 5, 4))
		if own: k.add_theme_color_override("icon_pressed_color", Color("12232d")); k.add_theme_color_override("icon_hover_pressed_color", Color("12232d")); k.add_theme_constant_override("icon_max_width", 40)
	_choose_map()
func _dice() -> void:
	var old: String = wish.title
	while wish.title == old: wish.title = NAMES.pick_random()
func _note() -> String: var t: String = ui.LEVEL_NOTE[ui.new_map.level].split(": ")[1]; return t.left(1).to_upper() + t.substr(1) + "."
var card: PanelContainer
var facts: VBoxContainer
func _choose_map() -> void:
	for c in card.get_children(): card.remove_child(c); c.queue_free()
	var own := chosen == MAPS.size(); var v := VBoxContainer.new(); card.add_child(v); var nm: Dictionary = ui.new_map
	if not own: var q: Array = MAPS[chosen]; nm.kind = q[1]; nm.seed = q[3]; nm.hills = q[4]; nm.water = q[5]; nm.trees = q[6]
	ui._label(v, "Eigene Karte" if own else MAPS[chosen][0], 24); var t: Label = ui._label(v, "Stelle ein, was du magst. Der Würfel baut ein neues Land daraus." if own else MAPS[chosen][2], 14); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.x = 270
	if own:
		var kinds := GridContainer.new(); kinds.columns = 3; v.add_child(kinds); var g := ButtonGroup.new()
		for k in MapMaker.KINDS: var b: Button = ui._button(kinds, MapMaker.KINDS[k][0], func(): nm.kind = k; _preview(), true); b.button_group = g; b.set_pressed_no_signal(k == nm.kind); b.tooltip_text = MapMaker.KINDS[k][1]; b.size_flags_horizontal = SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", 13)
		for q in [["hills", "Berge"], ["water", "Wasser"], ["trees", "Bäume"]]: ui._slide(v, q[1], nm[q[0]], .1, func(x): nm[q[0]] = x; _preview())
		var d: Button = ui._button(v, "Andere Karte würfeln", func(): nm.seed = randi() % 1000000; _preview()); d.icon = load("res://grafik/zeichen/wuerfel.svg"); d.expand_icon = true; d.add_theme_constant_override("icon_max_width", 18); d.custom_minimum_size.y = 34
	facts = VBoxContainer.new(); v.add_child(facts); _preview(); card.reset_size.call_deferred()
func _preview() -> void:
	var nm: Dictionary = ui.new_map; var d := MapMaker.make(nm.kind, nm.seed, nm.hills, nm.water, nm.trees, nm.size); ui.draft = d
	if chosen < MAPS.size() and nm.size == 128: _back(load("res://grafik/menue/karte%d.jpg" % chosen), true)
	else: _back(ImageTexture.create_from_image(ui.relief(d)), false)
	for c in facts.get_children(): facts.remove_child(c); c.queue_free()
	var n: int = nm.size; var dry := 0; var flat := 0; var high := 0
	for i in n * n:
		if d.wet[i]: continue
		var c := i / n * (n + 1) + i % n; var a: int = d.corner[c]; dry += 1; high = maxi(high, a); flat += int(a == d.corner[c + 1] and a == d.corner[c + n + 1] and a == d.corner[c + n + 2])
	for q in [["Landschaft", MapMaker.KINDS[nm.kind][0]], ["Land", "%d %%" % roundi(dry * 100.0 / n / n)], ["Davon eben", "%d %%" % roundi(flat * 100.0 / maxi(dry, 1))], ["Höchster Berg", "%d Stufe%s" % [high - 4, "" if high == 5 else "n"] if high > 4 else "keiner"]]: ui._row(facts, q[0], q[1])
func _found() -> void:
	var o := wish.duplicate(); if not o.title: o.title = "Neue Stadt"
	main.new_city(ui.new_map.level, ui.draft, o); main.playing = true; ui.guide_off = not guide; ui._old_speed = 1; wish.title = ""; ui.leave_menu()
