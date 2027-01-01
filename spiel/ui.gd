extends CanvasLayer
## Panels, toolbar and readouts, built in code.

const DARK := Color("152730ee")
const EDGE := Color(1, 1, 1, .14)
const SOFT := Color("a8bcc2")
const BLUE := Color("4db5e6")
const MONTH_NAMES := ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]
const SEASONS := [["Winter", "snow"], ["Frühling", "bloom"], ["Sommer", "sun"], ["Herbst", "leaf"]]
const EVENTS := ["year", "aid", "debt", "deal", "cut", "m", "gift_", "mark", "prize", "paper", "fire", "wreck", "storm", "quake", "flood"] ## what the newspaper prints, the rest are voices
const MONTHS := ["Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez"]
const TOOLS := [["doze", "Abriss", "doze"], ["terrain", "Gelände", "land"], ["roads", "Straßen", "road"], ["transit", "Bahn, Bus, Hafen", "rail"], ["energy", "Strom", "bolt"], ["waters", "Wasser", "tap"], ["waste", "Müll", "trash"], ["homes", "Gebiete", "zones"], ["district", "Viertel", "dist"], ["safety", "Sicherheit", "badge"], ["care", "Bildung, Arzt", "book"], ["green", "Freizeit", "park"], ["tree", "Bäume", "tree"], ["gifts", "Besonderes", "star"], ["marks", "Wahrzeichen", "marks"], ["look", "Ansehen", "look"], ["move", "Verschieben", "move"], ["pick", "Pipette", "pick"], ["undo", "Zurück", "undo"], ["redo", "Vor", "redo"]]
const HINTS := {"doze": "Fläche ziehen und abreißen.", "move": "Gebäude festhalten und an den neuen Platz ziehen.", "pick": "Ein Klick nimmt das passende Werkzeug."}
const VERSION := "0.29.0"
const KEYS := {"look": "Esc", "doze": "X", "move": "V", "pick": "P", "terrain": "T", "tree": "B", "roads": "R", "transit": "U", "homes": "H", "shops": "G", "work": "I", "office": "Z", "energy": "K", "waters": "N", "waste": ".", "safety": "F", "care": "C", "green": "J", "gifts": "O", "marks": ",", "district": "Y", "undo": "⌘Z", "redo": "⇧⌘Z"}
const HELP := [["W A S D", "Karte bewegen"], ["Q  E", "Raus und rein zoomen"], ["Shift + Klick", "Ganzen Block füllen"], ["Shift bei Straßen", "Am letzten Ende weiterbauen"], ["H  G  I  Z", "Wohnen, Gewerbe, Industrie, Büro"], ["Tab", "Nächste Auswahl im Werkzeug"], ["Esc, Rechtsklick", "Werkzeug und Auswahl loslassen"], ["Leertaste", "Pause"], ["Enter", "Linie fertig stellen"], ["1  2  3", "Tempo"], ["Shift + 1 bis 9", "Ansichten"], ["⌘Z  ⇧⌘Z", "Zurück und vor"], ["⌘S", "Speichern"], ["M", "Musik an und aus"], ["L", "Übersichtskarte"], ["F1", "Diese Hilfe"]]
const GROUPS := {
	"terrain": [["raise", "Anheben", {}, "i_raise"], ["lower", "Absenken", {}, "i_lower"], ["level", "Einebnen", {}, "i_level"], ["water", "Wasser", {}, "i_water"], ["dry", "Trockenlegen", {}, "i_dry"]],
	"roads": [["road", "Straße, 10 $", {}, "r3"], ["quiet", "Wohnstraße, 15 $", {}, "wo3"], ["avenue", "Allee, 40 $", {}, "a3"], ["main", "Hauptstraße, 60 $", {}, "ha3"], ["highway", "Autobahn, 100 $", {}, "hi"], ["ramp", "Auffahrt, 25 $", {}, "hr"], ["grid", "Raster 6 × 6", {"gap": 6}, "i_raster"], ["grid", "Raster 4 × 4", {"gap": 4}, "i_raster"], ["round", "Kreisverkehr, 200 $", {}, "i_kreis"], ["tunnel", "Tunnel, 150 $", {}, "tu1"], ["oneway", "Einbahnstraße, 5 $", {}, "@oneway"], ["buslane", "Busspur, 5 $", {}, "@buslane"]],
	"tree": [["tree", "Wald, 3 $", {}, "@wood", "Rechteck ziehen"], ["tree", "Reihe", {"row": 1}, "@row"], ["tree", "Reihe mit Abstand", {"row": 2}, "@gaps"]],
	"transit": [["lines", "Buslinie, 50 $ je Halt", {"kind": "bus"}, "bu_0", "Klicke Halte auf der Straße an. Letzten Halt nochmal klicken: fertig."], ["lines", "Straßenbahn, 150 $ je Halt", {"kind": "tram"}, "tr_0", "Fährt am Stau vorbei. Halte anklicken, letzten Halt nochmal klicken."], ["lines", "U-Bahn-Linie, 600 $ je Halt", {"kind": "metro"}, "metro", "Fährt unter allem durch. Halte anklicken, letzten Halt nochmal klicken."], ["rail", "Schiene, 25 $", {}, "s3"], ["station"], ["bus"], ["metro"], ["harbor"], ["airport"]],
	"energy": [["gas"], ["coal"], ["oil"], ["wind"], ["solar"], ["atom"], ["micro"], ["fusion"], ["line", "Leitung, 2 $", {}, "p1"]],
	"waters": [["pump"], ["tower"], ["clean"]],
	"waste": [["dump"], ["burn"]],
	"safety": [["police"], ["fire"], ["prison"]],
	"care": [["school"], ["hospital"], ["college"], ["library"], ["museum"]],
	"green": [["park", "Kleiner Park, 20 $", {}], ["park", "Parks in Reihe", {"row": 1}], ["bigpark"], ["zoo"], ["stadium"], ["promenade"], ["hotel"]],
	"gifts": [["villa"], ["hall"], ["statue"], ["lookout"], ["arc1"], ["arc2"], ["arc3"], ["arc4"]],
	"marks": [["windmuehle"], ["pisa"], ["brandenburg"], ["bigben"], ["kolosseum"], ["atomium"], ["neuschwanstein"], ["fernsehturm"], ["eye"], ["elphi"], ["sagrada"], ["torso"], ["arena"], ["eiffel"]],
}
const NOTES := {"road": "Bringt Strom und Wasser mit", "avenue": "Weniger Schmutz, schöner", "quiet": "Leise und langsam, schöner wohnen. Durchfahrer bleiben weg", "main": "Vier Spuren: schluckt doppelt so viele Autos, ist aber laut", "highway": "Schnell, Straßen laufen darunter durch", "ramp": "Zwischen Straße und Autobahn setzen", "rail": "Verbindet Bahnhöfe", "line": "Strom ohne Straße", "raise": "Fläche ziehen, eine Stufe hoch", "lower": "Fläche ziehen, eine Stufe tiefer", "level": "Auf die Höhe vom Startfeld", "water": "Legt See, Fluss oder Kanal an", "dry": "Macht Wasser zu Land", "grid": "Rechteck ziehen, Straßen entstehen", "round": "Auf Kreuzung klicken, weniger Stau", "tunnel": "Von einer Seite des Berges zur anderen ziehen", "oneway": "In Fahrtrichtung über die Straße ziehen, weniger Stau. Nochmal ziehen nimmt sie weg", "buslane": "Über die Straße ziehen. Buslinien werden schneller und beliebter"}
const ZONE_KEYS := ["homes", "shops", "work", "office"]
const AREAS := {1: ["@home1", "Freistehende Häuser mit Garten"], 7: ["@home2", "Reihenhäuser und Altbauten"], 2: ["@home3", "Wohntürme, brauchen viel Strom und Wasser"], 3: ["@shop2", "Läden und Kaufhäuser, wachsen mit der Stadt"], 5: ["@work2", "Höfe, Fabriken und Werke, viel Arbeit, viel Schmutz"], 10: ["@shop3", "Saubere Arbeit, braucht gebildete Leute"]}
const VIEWS := [["", "Normal", "look"], ["power", "Strom", "bolt"], ["water", "Wasser", "drop"], ["traffic", "Verkehr", "car"], ["dirt", "Schmutz", "dirt"], ["value", "Landwert", "value"], ["crime", "Kriminalität", "crime"], ["fire_cover", "Brandschutz", "flame"], ["district", "Viertel", "dist"], ["lines", "Linien", "lines"], ["noise", "Lärm", "noise"], ["soil", "Boden", "soil"], ["trash", "Müll", "trash"]]
const LEVEL_NOTE := {"easy": "Leicht: hohe Steuern, das Land hilft zweimal, 8 Jahre kaum Katastrophen", "normal": "Mittel: gute Steuern, das Land hilft einmal, 5 Jahre kaum Katastrophen", "hard": "Schwer: Startgeld ist geliehen, wenig Steuern, keine Hilfe"}
var main
var root: Control
var hud: Control ## everything that belongs to the running city
var menu: Control
var photo := false
var strong: SystemFont ## for titles and numbers
var settings := {"size": 1, "map": false, "full": false, "fine": true, "night": false, "seasons": false, "weather": false, "news": true} ## the moods are off until somebody wants them
var date_label: Label
var pop_label: Label
var power_label: Label
var money_label: Label
var month_label: Label
var title_label: Label
var title_money: Label
var season_label: Label
var season_pics := []
var city_button: Button
var chip: Label ## tool at the top left
var chip_note: Label
var rank_button: Button
var play_button: Button
var tempo_button: Button
var faces: Control
var badges := {} ## unread news per panel
var bubbles := [] ## fresh news on screen, {m, left}
var heard = null
var map_box: PanelContainer
var pull: PanelContainer ## open menu of the top bar
var pulled := -1
var pull_buttons := []
var catcher: Control
var city_month := -1
var cost: Label
var toast_label: Label
var toast_left := 0.0
var bars := []
var sub: PanelContainer
var side_panel: PanelContainer
var feed_box: VBoxContainer
var mini_map: TextureRect
var frame: Control
var tool_buttons := {}
var view_buttons := {}
var current := "look"
var open := "" ## what the right panel shows: info, budget, stars, menu
var wait := 0.0
var info_month := 0
var water_label: Label
var sum_day := -1
var sum_builds := -1
var monthly := 0
var guide_box: PanelContainer
var guide_mark := ""
var guide_off := false

func box(c: Color, r := 10, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_content_margin_all(pad); return s
func glass(r := 8, pad := 10) -> StyleBoxFlat: # what every panel is made of
	var s := box(DARK, r, pad); s.set_border_width_all(1); s.border_color = EDGE; s.shadow_color = Color(0, 0, 0, .22); s.shadow_size = 7; s.shadow_offset = Vector2(0, 2); return s
static func key(t: String, mac := OS.get_name() == "macOS") -> String: # the same keys as they are called on Windows
	return t if mac else t.replace("⇧⌘", "Strg+Shift+").replace("⌘Q", "Alt+F4").replace("⌘", "Strg+")
func sym(n: String) -> Texture2D: return load("res://grafik/symbole/%s.png" % n)

func _ready() -> void:
	var th := Theme.new(); var f := SystemFont.new(); f.font_names = PackedStringArray(["Avenir Next", "SF Pro Text", "Segoe UI", "Helvetica Neue", "Arial"]); f.font_weight = 500; strong = SystemFont.new(); strong.font_names = f.font_names; strong.font_weight = 600; th.default_font = f; th.default_font_size = 14
	th.set_stylebox("panel", "PanelContainer", glass())
	for q in [["normal", Color(1, 1, 1, .08)], ["hover", Color(1, 1, 1, .18)], ["pressed", Color("d9efe3")], ["hover_pressed", Color("d9efe3")], ["disabled", Color(1, 1, 1, .03)]]: th.set_stylebox(q[0], "Button", box(q[1], 5, 7))
	var fo := box(Color.TRANSPARENT, 5, 7); fo.set_border_width_all(2); fo.border_color = Color("ffd21f"); th.set_stylebox("focus", "Button", fo)
	var tip := box(Color("0b161cf5"), 5, 7); th.set_stylebox("panel", "TooltipPanel", tip); th.set_stylebox("normal", "LineEdit", box(Color("0b161c"), 5, 8)); var typing_ := box(Color("0b161c"), 5, 8); typing_.set_border_width_all(1); typing_.border_color = BLUE; th.set_stylebox("focus", "LineEdit", typing_)
	th.set_color("font_pressed_color", "Button", Color("12232d")); th.set_color("font_hover_pressed_color", "Button", Color("12232d")); th.set_color("font_color", "Label", Color("eef3f2")); th.set_color("font_color", "Button", Color("eef3f2"))
	root = Control.new(); root.theme = th; root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(hud); hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load_settings()
	side_panel = PanelContainer.new(); _dock(side_panel, Control.PRESET_BOTTOM_RIGHT, Vector2(-70, -122)); side_panel.custom_minimum_size.x = 310; side_panel.hide()
	feed_box = VBoxContainer.new(); _dock(feed_box, Control.PRESET_BOTTOM_RIGHT, Vector2(-70, -122)); feed_box.custom_minimum_size.x = 300; feed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map(); _toolbox(); _bottom(); _top_bar()
	cost = _label(root, ""); cost.add_theme_stylebox_override("normal", box(Color("0e1b22f5"), 6, 7)); cost.hide(); cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_label = _label(root, ""); toast_label.add_theme_stylebox_override("normal", box(Color("a8322af5"), 8, 10)); toast_label.hide(); toast_label.z_index = 10; toast_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); toast_label.position.y = 64
	guide_box = PanelContainer.new(); _dock(guide_box, Control.PRESET_CENTER_TOP, Vector2(0, 58)); guide_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	choose("look"); set_speed(1); refresh()

func _load_settings() -> void:
	var c := ConfigFile.new()
	if main.autosave and c.load("user://einstellungen.cfg") == OK:
		for k in settings: settings[k] = c.get_value("ui", k, settings[k])
		settings.size = clampi(int(settings.size), 0, 2)
		if not c.get_value("ui", "moods", false): for k in ["night", "seasons", "weather"]: settings[k] = false # up to 0.15.0 they were on by themselves
	if not settings.fine: main.use_art(false)
	if settings.full: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
func set_art(new_: bool) -> void: # the other set of pictures, at once and for the whole city
	if new_ == main.fine: return
	main.use_art(new_); keep("fine", new_); _cut.clear(); _sheet = null; main.redraw_all(); choose(current)
func keep(k: String, v) -> void:
	settings[k] = v
	if not main.autosave: return
	var c := ConfigFile.new()
	for q in settings: c.set_value("ui", q, settings[q])
	c.set_value("ui", "moods", true); c.save("user://einstellungen.cfg")

func _dock(c: Control, preset: int, at: Vector2) -> void:
	hud.add_child(c); c.set_anchors_preset(preset); c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if at.x < 0 else Control.GROW_DIRECTION_END; c.grow_vertical = Control.GROW_DIRECTION_BEGIN if at.y < 0 else Control.GROW_DIRECTION_END
	c.offset_left = at.x; c.offset_right = at.x; c.offset_top = at.y; c.offset_bottom = at.y

func _label(p: Node, t: String, size := 14, c := Color("eef3f2")) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", size); if size >= 15: l.add_theme_font_override("font", strong)
	l.add_theme_color_override("font_color", c); p.add_child(l); return l
func _button(p: Node, t: String, job: Callable, toggle_ := false) -> Button:
	var b := Button.new(); b.text = t; b.toggle_mode = toggle_; b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(func(): main.sound.play("klick", .6); job.call()); p.add_child(b); return b
## A button that is only its picture.
func _pic(p: Node, t: Texture2D, tip: String, job: Callable, size := 40, inner := 30, toggle_ := false) -> Button:
	var b := _button(p, "", job, toggle_); b.icon = t; b.expand_icon = true; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.tooltip_text = tip; b.custom_minimum_size = Vector2(size, size); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for q in [["normal", Color.TRANSPARENT], ["hover", Color(1, 1, 1, .16)], ["pressed", BLUE], ["hover_pressed", BLUE.lightened(.15)]]: b.add_theme_stylebox_override(q[0], box(q[1], 6, (size - inner) / 2))
	return b
func _switch(p: Node, t: String, on: bool, job: Callable) -> Button: # a row with a sliding knob
	var b := _button(p, t, func(): pass, true); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.button_pressed = on; b.custom_minimum_size.y = 30
	for k in ["normal", "hover", "pressed", "hover_pressed"]: b.add_theme_stylebox_override(k, box(Color(1, 1, 1, .07 if k.begins_with("hover") else 0), 5, 2))
	for k in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(k, Color("eef3f2"))
	b.draw.connect(func(): var y := b.size.y / 2 - 11; var x := b.size.x - 40; b.draw_style_box(box(Color("4faf74") if b.button_pressed else Color("3a4d55"), 11, 0), Rect2(x, y, 38, 22)); b.draw_circle(Vector2(x + (27 if b.button_pressed else 11), y + 11), 8, Color.WHITE, true, -1, true))
	b.toggled.connect(func(x): job.call(x)); return b
func _slide(p: Node, t: String, v: float, step: float, job: Callable) -> void:
	var r := HBoxContainer.new(); p.add_child(r); _label(r, t).custom_minimum_size.x = 100; var sl := HSlider.new(); sl.max_value = 1; sl.step = step; sl.value = v; sl.custom_minimum_size = Vector2(140, 22); sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sl.focus_mode = Control.FOCUS_NONE; r.add_child(sl); sl.value_changed.connect(job)
func _pickone(p: Node, list: Array, now, job: Callable) -> void: # [value, text]: one of them is on
	var r := HBoxContainer.new(); p.add_child(r); var g := ButtonGroup.new()
	for q in list: var b := _button(r, q[1], func(): job.call(q[0]), true); b.button_group = g; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.set_pressed_no_signal(q[0] == now)
## Dark title bar with a cross. Gives back the column below it.
func _head(p: PanelContainer, t: String, pic: String, shut: Callable, tip: String) -> VBoxContainer:
	p.add_theme_stylebox_override("panel", glass(7, 0)); var all := VBoxContainer.new(); all.add_theme_constant_override("separation", 0); p.add_child(all)
	var bar := PanelContainer.new(); var sb := box(Color(.02, .06, .09, .5), 0, 5); sb.corner_radius_top_left = 6; sb.corner_radius_top_right = 6; sb.content_margin_left = 12; bar.add_theme_stylebox_override("panel", sb); all.add_child(bar)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 9); bar.add_child(h); var i := TextureRect.new(); i.custom_minimum_size = Vector2(24, 24); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; h.add_child(i); i.visible = pic != ""; if pic: i.texture = sym(pic)
	var l := _label(h, t, 15); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var b := _button(h, "×", shut); b.custom_minimum_size = Vector2(28, 0); b.tooltip_text = tip; b.add_theme_stylebox_override("normal", box(Color.TRANSPARENT, 5, 3)); b.add_theme_stylebox_override("hover", box(Color(1, 1, 1, .16), 5, 3)); b.add_theme_font_size_override("font_size", 18)
	var m := MarginContainer.new(); for e in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + e, 11)
	all.add_child(m); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); m.add_child(v); v.set_meta("title", l); v.set_meta("pic", i); return v
func thumb(n: String, square := false) -> Texture2D:
	if n.begins_with("@"): return sym(n.substr(1))
	if n.begins_with("i_"): return load("res://grafik/%s.png" % n)
	var t := AtlasTexture.new(); var r: Array = main.art[n].r; t.atlas = main.sheet(main.art[n]); t.region = Rect2(r[0], r[1], r[2], r[3])
	if square: var q := maxf(r[2], r[3]); t.margin = Rect2((q - r[2]) / 2, (q - r[3]) / 2, q - r[2], q - r[3])
	return t
static func num(n: int) -> String:
	var s := str(absi(n)); var o := ""
	while s.length() > 3: o = "." + s.right(3) + o; s = s.left(-3)
	return ("-" if n < 0 else "") + s + o

# --- top bar ------------------------------------------------------------

const PULLS := ["Datei", "Tempo", "Optionen", "Katastrophen", "Fenster", "Zeitung"]
func _top_bar() -> void:
	catcher = Control.new(); hud.add_child(catcher); catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); catcher.hide(); catcher.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: pull_down(-1))
	var p := PanelContainer.new(); var sb := glass(0, 0); sb.content_margin_left = 8; sb.content_margin_right = 12; sb.border_width_left = 0; sb.border_width_top = 0; sb.border_width_right = 0; p.add_theme_stylebox_override("panel", sb); hud.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); p.custom_minimum_size.y = 44
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 0); p.add_child(h)
	for n in PULLS.size():
		var b := _button(h, PULLS[n], func(): pull_down(-1 if pulled == n else n)); b.custom_minimum_size.y = 43; b.add_theme_font_override("font", strong); pull_buttons.append(b); b.mouse_entered.connect(func(): if pulled >= 0 and pulled != n: pull_down(n))
		for q in [["normal", 0.0], ["hover", .13], ["pressed", .18]]: var k := box(Color(1, 1, 1, q[1]), 0, 7); k.content_margin_left = 13; k.content_margin_right = 13; b.add_theme_stylebox_override(q[0], k)
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
	var s := Control.new(); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(s)
	var bell := _pic(h, load("res://grafik/zeichen/glocke.svg"), "Meldungen", func(): toggle("voices"), 38, 22); bell.name = "Glocke"
	_pic(h, load("res://grafik/zeichen/rad.svg"), "Einstellungen", func(): toggle("options"), 38, 22); _pic(h, load("res://grafik/zeichen/hilfe.svg"), "Tasten, F1", func(): toggle("keys"), 38, 22)
	var c := CenterContainer.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(c); c.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); c.offset_bottom = 43
	var t := HBoxContainer.new(); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.add_theme_constant_override("separation", 0); c.add_child(t); title_label = _label(t, "", 16); title_money = _label(t, "", 16, Color("7fe3a0"))
	pull = PanelContainer.new(); pull.add_theme_stylebox_override("panel", glass(7, 5)); hud.add_child(pull); pull.hide()

func _pull_items(n: int) -> Array: # [text, what stands on the right, job]
	var s: Sim = main.sim; var so: Sound = main.sound; var on := func(x: bool) -> String: return "an" if x else "aus"
	match n:
		0: return [["Neue Stadt …", "", found], ["Speichern", key("⌘S"), save_city], ["Als neuen Stand speichern", "", func(): s.slot = ""; save_city()], ["Stadt laden …", "", open_menu.bind("load")], ["Hauptmenü", "", open_menu.bind("start")], ["Beenden", key("⌘Q"), main.quit]]
		1: return [["Pause" if main.speed else "Weiter", "Leertaste", pause], ["Normal", "1", set_speed.bind(1)], ["Schnell", "2", set_speed.bind(2)], ["Sehr schnell", "3", set_speed.bind(3)]]
		2: return [["Musik", on.call(so.volume.music > 0), func(): so.set_volume("music", 0.0 if so.volume.music > 0 else .6)], ["Geräusche", on.call(so.volume.effects > 0), func(): so.set_volume("effects", 0.0 if so.volume.effects > 0 else .8)], ["Auto-Abriss", on.call(s.tidy), func(): s.tidy = not s.tidy], ["Katastrophen", on.call(s.disasters), func(): s.disasters = not s.disasters], ["Alle Einstellungen …", "", toggle.bind("options", true)]]
		3:
			var out := []
			for k in Sim.DISASTERS: out.append([Sim.DISASTERS[k], "", s.strike.bind(k)])
			return out
		4: return [["Stadt", "", toggle.bind("city", true)], ["Kasse", "", toggle.bind("budget", true)], ["Gesetze", "", toggle.bind("laws", true)], ["Punkte", "", toggle.bind("stars", true)], ["Wahrzeichen", "", toggle.bind("marks", true)], ["Nachbarstädte", "", toggle.bind("towns", true)], ["Zeitraffer der Stadt", "", film], ["Übersichtskarte", "L", func(): show_map(not map_box.visible)], ["Nur die Stadt zeigen", "", show_all.bind(false)]]
	return [["Zeitung lesen", "", toggle.bind("paper", true)], ["Meldungen", "", toggle.bind("voices", true)]]
func pull_down(n: int) -> void:
	pulled = n; catcher.visible = n >= 0; pull.visible = n >= 0
	for k in pull_buttons.size(): var b: Button = pull_buttons[k]; b.modulate = Color.WHITE if n < 0 or k == n else Color(1, 1, 1, .7)
	for c in pull.get_children(): pull.remove_child(c); c.queue_free()
	if n < 0: return
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); v.custom_minimum_size.x = 210; pull.add_child(v)
	for q in _pull_items(n):
		var b := _button(v, q[0], func(): pull_down(-1); q[2].call()); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_stylebox_override("normal", box(Color.TRANSPARENT, 4, 7)); b.add_theme_stylebox_override("hover", box(BLUE, 4, 7)); b.add_theme_color_override("font_hover_color", Color("08202c"))
		if q[1]: var l := _label(b, q[1], 14, SOFT); l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); l.offset_right = -8; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.custom_minimum_size.x = 120 + b.get_minimum_size().x
	pull.position = Vector2(pull_buttons[n].global_position.x, 44); pull.reset_size()

# --- toolbox on the left ------------------------------------------------

func _toolbox() -> void:
	var p := PanelContainer.new(); var sb := glass(8, 7); sb.content_margin_top = 0; sb.content_margin_bottom = 7; p.add_theme_stylebox_override("panel", sb); _dock(p, Control.PRESET_TOP_LEFT, Vector2(14, 58)); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); p.add_child(v)
	var grip := Control.new(); grip.custom_minimum_size.y = 14; v.add_child(grip); var gs := box(Color(1, 1, 1, .15), 0, 0); gs.corner_radius_top_left = 7; gs.corner_radius_top_right = 7; grip.draw.connect(func(): grip.draw_style_box(gs, Rect2(-6, 1, grip.size.x + 12, 13)))
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 4); g.add_theme_constant_override("v_separation", 4); v.add_child(g)
	var skin := {}
	for q in [["normal", "knopf"], ["hover", "knopf_hell"], ["pressed", "knopf_an"], ["hover_pressed", "knopf_an"]]: var x := StyleBoxTexture.new(); x.texture = load("res://grafik/zeichen/%s.svg" % q[1]); x.set_content_margin_all(5); skin[q[0]] = x
	for t in TOOLS:
		var b := _pic(g, sym(t[2]), "%s, Taste %s" % [t[1], key(KEYS[t[0]]) if t[0] != "homes" else "H, G, I, Z"], choose.bind(t[0]), 46, 36, true); b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS; tool_buttons[t[0]] = b
		for k in skin: b.add_theme_stylebox_override(k, skin[k])
	sub = PanelContainer.new(); _dock(sub, Control.PRESET_BOTTOM_LEFT, Vector2(140, -120)); sub.custom_minimum_size.x = 372; sub.hide()
	var st := PanelContainer.new(); _dock(st, Control.PRESET_TOP_LEFT, Vector2(140, 58)); st.custom_minimum_size = Vector2(230, 0); st.mouse_filter = Control.MOUSE_FILTER_IGNORE; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); st.add_child(h); var w := VBoxContainer.new(); w.size_flags_horizontal = Control.SIZE_EXPAND_FILL; w.add_theme_constant_override("separation", 0); h.add_child(w)
	chip = _label(w, "", 16); chip_note = _label(w, "", 13, Color("7fe3a0")); season_pics.append(_image(h, "sun", 32))
	worry = _label(w, "", 13, Color("ffc27a")); worry.hide()
func _wish(z: int) -> float: return clampf(main.sim.want(z) / 2000.0, 0, 1) if main.sim.units[Sim.kind_of(z)] < main.sim.caps[Sim.kind_of(z)] else 0.0
func _wish_word(z: int) -> String: var x := _wish(z); return "Hoher Bedarf" if x > .5 else "Bedarf" if x > .2 else "Wenig Bedarf" if x > .04 else "Kein Bedarf"
func _zone_lock(z: int) -> String: return "%s: %s" % [Sim.ZONES[z][0], main.sim.lock_note(z)]
func _wish_bar(b: Button, z: int) -> void: # a thin line on the tile: colour of the area and how much it is wanted
	b.draw.connect(func():
		var w := b.size.x - 16; b.draw_style_box(box(Color(1, 1, 1, .14), 2, 0), Rect2(8, b.size.y - 8, w, 4))
		if main.sim.zone_open(z): b.draw_style_box(box(main.zone_color(z), 2, 0), Rect2(8, b.size.y - 8, w * maxf(_wish(z), .04), 4)))
	bars.append(b); b.tree_exiting.connect(func(): bars.erase(b))
func _image(p: Node, n: String, size: int) -> TextureRect:
	var i := TextureRect.new(); i.texture = sym(n); i.custom_minimum_size = Vector2(size, size); i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; i.size_flags_vertical = Control.SIZE_SHRINK_CENTER; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(i); return i
func _chip() -> void: # what the mouse does right now
	if not chip or not sub_title: return
	var t := "Ansehen"; var note := "Läuft"
	for q in TOOLS: if q[0] == ("homes" if current in ZONE_KEYS else current): t = q[1]
	if GROUPS.has(current) or current in ZONE_KEYS:
		if _choice: t += ": " + _choice[0]; note = _choice[1] if _choice[1] else note
	chip.text = t
	for q in VIEWS: if q[0] and q[0] == main.view: note = "Ansicht " + q[1]
	chip_note.text = "*PAUSIERT*" if not main.speed else note

# --- the two bars at the bottom -----------------------------------------

func _pill(p: Node, wide := 1.0) -> HBoxContainer:
	var b := PanelContainer.new(); var sb := box(Color(.03, .08, .11, .55), 6, 0); sb.set_border_width_all(1); sb.border_color = EDGE; sb.content_margin_left = 12; sb.content_margin_right = 12; b.add_theme_stylebox_override("panel", sb); b.custom_minimum_size.y = 32; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.size_flags_stretch_ratio = wide; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; p.add_child(b)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 8); b.add_child(h); return h
func _hit(h: Control, tip: String, job: Callable) -> void: # the whole pill reacts
	var b: Control = h.get_parent(); b.tooltip_text = tip; b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == 1: main.sound.play("klick", .6); job.call())
	b.mouse_entered.connect(func(): b.modulate = Color(1.25, 1.25, 1.25)); b.mouse_exited.connect(func(): b.modulate = Color.WHITE)
func _bottom() -> void:
	var p := PanelContainer.new(); var sb := glass(0, 0); sb.border_width_left = 0; sb.border_width_right = 0; sb.border_width_bottom = 0; p.add_theme_stylebox_override("panel", sb); hud.add_child(p); p.set_anchors_preset(Control.PRESET_BOTTOM_WIDE); p.grow_vertical = Control.GROW_DIRECTION_BEGIN; p.offset_top = -106; p.offset_bottom = 0; p.offset_left = 0; p.offset_right = 0
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); p.add_child(v); var r1 := PanelContainer.new(); var hell := box(Color(.36, .5, .57, .22), 0, 0); hell.content_margin_left = 14; hell.content_margin_right = 14; r1.add_theme_stylebox_override("panel", hell); r1.custom_minimum_size.y = 56; v.add_child(r1)
	var a := HBoxContainer.new(); a.add_theme_constant_override("separation", 10); r1.add_child(a); var night := Color(.03, .08, .11, .6)
	var mb := _pic(a, sym("map"), "Übersichtskarte, Taste L", func(): show_map(not map_box.visible)); mb.add_theme_stylebox_override("normal", box(night, 20, 6))
	rank_button = _button(a, "", func(): toggle("stars")); rank_button.custom_minimum_size = Vector2(130, 40); rank_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER; rank_button.alignment = HORIZONTAL_ALIGNMENT_LEFT; rank_button.add_theme_font_override("font", strong)
	for q in [["normal", night], ["hover", Color(1, 1, 1, .16)], ["pressed", Color(1, 1, 1, .2)]]: var k := box(q[1], 20, 0); k.content_margin_left = 50; k.content_margin_right = 18; rank_button.add_theme_stylebox_override(q[0], k)
	var star := sym("star"); rank_button.draw.connect(func():
		var s: Sim = main.sim; var goal := 1.0; var o := Vector2(20, 20)
		if s.reached < Sim.MILESTONES.size(): var from: int = Sim.MILESTONES[s.reached - 1][0] if s.reached else 0; goal = clampf(float(s.residents() - from) / (Sim.MILESTONES[s.reached][0] - from), 0, 1)
		rank_button.draw_arc(o, 17.5, 0, TAU, 48, Color("3b4f5a"), 4, true); if goal > 0: rank_button.draw_arc(o, 17.5, -PI / 2, -PI / 2 + TAU * goal, 48, Color("9be24a"), 4, true)
		rank_button.draw_texture_rect(star, Rect2(9.5, 9, 21, 21), false))
	city_button = _button(a, "", func(): choose("homes" if sub.visible == false or not current in ZONE_KEYS else "look")); city_button.custom_minimum_size = Vector2(162, 40); city_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var town := sym("town")
	for q in [["normal", night], ["hover", Color(1, 1, 1, .16)], ["pressed", Color(1, 1, 1, .2)]]: city_button.add_theme_stylebox_override(q[0], box(q[1], 20, 0))
	city_button.draw.connect(func():
		city_button.draw_texture_rect(town, Rect2(10, 6, 28, 28), false)
		var list := Sim.ZONES.keys().filter(func(z): return main.sim.zone_open(z)); var gap := 30.0 / list.size(); var thick := minf(5.5, gap - 1.2)
		for n in list.size(): var y: float = 5 + gap * n + (gap - thick) / 2; city_button.draw_style_box(box(Color(1, 1, 1, .12), 2, 0), Rect2(46, y, 102, thick)); city_button.draw_style_box(box(main.zone_color(list[n]), 2, 0), Rect2(46, y, 102 * maxf(_wish(list[n]), .04), thick)))
	bars.append(city_button); bars.append(rank_button)
	var mid := HBoxContainer.new(); mid.alignment = BoxContainer.ALIGNMENT_CENTER; mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; mid.add_theme_constant_override("separation", 5); a.add_child(mid)
	for n in range(1, VIEWS.size()): var q: Array = VIEWS[n]; view_buttons[q[0]] = _pic(mid, sym(q[2]), "Ansicht %s%s" % [q[1], ", Shift + %d" % (n + 1) if n < 9 else ""], func(): show_view("" if main.view == q[0] else q[0]), 40, 30, true)
	_pic(a, sym("coin"), "Kasse", func(): toggle("budget")); _pic(a, sym("law"), "Gesetze", func(): toggle("laws")); _pic(a, sym("town"), "Zustand der Stadt", func(): toggle("city"))
	var cam_ := _pic(a, sym("cam"), "Nur die Stadt zeigen", show_all.bind(false)); cam_.add_theme_stylebox_override("normal", box(night, 20, 6))
	var r2 := MarginContainer.new(); r2.size_flags_vertical = Control.SIZE_EXPAND_FILL; for e in ["left", "right"]: r2.add_theme_constant_override("margin_" + e, 14)
	v.add_child(r2); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); r2.add_child(h)
	var t := _pill(h, 1.05); t.get_parent().get_theme_stylebox("panel").content_margin_left = 1; t.get_parent().get_theme_stylebox("panel").content_margin_right = 1; play_button = _pic(t, load("res://grafik/zeichen/pause.svg"), "", pause, 30, 16); date_label = _label(t, "", 15); date_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL; date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tempo_button = _pic(t, null, "Tempo, Tasten 1 bis 3", func(): set_speed(main.speed % 3 + 1), 44, 30); tempo_button.custom_minimum_size.y = 30
	tempo_button.draw.connect(func(): for n in 3: tempo_button.draw_colored_polygon(PackedVector2Array([Vector2(7 + n * 10, 9), Vector2(17 + n * 10, 15), Vector2(7 + n * 10, 21)]), Color(BLUE, 1.0 if n < main.speed else .3)))
	var z := _pill(h, .75); season_pics.append(_image(z, "sun", 22)); season_label = _label(z, "", 15)
	var e := _pill(h, 1.5); _image(e, "bolt", 21); power_label = _label(e, "", 15); var gap := Control.new(); gap.custom_minimum_size.x = 6; e.add_child(gap); _image(e, "drop", 21); water_label = _label(e, "", 15); e.get_parent().tooltip_text = "Strom und Wasser: verbraucht / möglich"
	var o := _pill(h, 1.0); place = _label(o, "", 15); place.clip_text = true; place.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; place.size_flags_horizontal = Control.SIZE_EXPAND_FILL; place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _hit(o, "Zustand der Stadt", func(): toggle("city"))
	var w := _pill(h, .8); _image(w, "people", 22); pop_label = _label(w, "", 15); _hit(w, "Einwohner", func(): toggle("city"))
	var m := _pill(h, 1.45); _image(m, "coin", 23); money_label = _label(m, "", 15); month_label = _label(m, "", 13); _hit(m, "Geld und Ergebnis im Monat", func(): toggle("budget"))
	var g := _pill(h, 1.0); faces = Control.new(); faces.custom_minimum_size = Vector2(132, 26); faces.size_flags_vertical = Control.SIZE_SHRINK_CENTER; faces.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_child(faces); _hit(g, "Stimmung", func(): toggle("city"))
	faces.draw.connect(func(): var on := clampi(main.sim.approval / 20, 0, 4) if main.sim.residents() else -1; for n in 5: _face(Vector2(13 + n * 26.5, 13), n, n == on))
	var rr := VBoxContainer.new(); rr.add_theme_constant_override("separation", 9); _dock(rr, Control.PRESET_BOTTOM_RIGHT, Vector2(-14, -122))
	for q in [["dove", "voices", "Meldungen"], ["people", "city", "Bürger"], ["paper", "paper", "Zeitung"]]:
		var b := _pic(rr, sym(q[0]), q[2], func(): toggle(q[1]), 44, 30); b.add_theme_stylebox_override("normal", box(Color("122630f0"), 22, 7)); b.add_theme_stylebox_override("hover", box(Color("345363"), 22, 7))
		if q[1] != "city": var l := _label(b, "", 11, Color.WHITE); l.add_theme_stylebox_override("normal", _badge()); l.position = Vector2(29, -2); l.hide(); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; badges[q[1]] = l
var place: Label
var worry: Label ## what the city misses most
func _badge() -> StyleBoxFlat: var s := box(Color("d9402f"), 8, 0); s.content_margin_left = 5; s.content_margin_right = 5; return s
func _face(p: Vector2, n: int, on: bool) -> void:
	var r := 12.0 if on else 9.5; var f := r / 11.0; var ink := Color("16222a"); faces.draw_circle(p, r, [Color("ef6a58"), Color("f09a4f"), Color("ffe08a"), Color("a8d85c"), Color("5cc98a")][n] if on else Color(.58, .64, .66, .36), true, -1, true)
	for x in [-3.6, 3.6]: faces.draw_circle(p + Vector2(x, -2.8) * f, 1.4 * f, ink, true, -1, true)
	var q := PackedVector2Array(); var bend: float = [-3.2, -1.6, 0.0, 1.8, 3.4][n]
	for k in 9: var u := k / 4.0 - 1; q.append(p + Vector2(u * 5, 4.2 - bend * .5 + bend * (1 - u * u)) * f)
	faces.draw_polyline(q, ink, 1.7 * f, true)

# --- small map ----------------------------------------------------------

func _map() -> void:
	map_box = PanelContainer.new(); map_box.add_theme_stylebox_override("panel", glass(7, 7)); _dock(map_box, Control.PRESET_TOP_RIGHT, Vector2(-14, 58)); map_box.visible = settings.map
	mini_map = TextureRect.new(); mini_map.custom_minimum_size = Vector2(260, 130); mini_map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; map_box.add_child(mini_map)
	mini_map.gui_input.connect(func(e):
		if e is InputEventMouse and e.button_mask & 1: main.cam.position = Vector2((e.position.x / mini_map.size.x - .5) * 128 * Sim.N, e.position.y / mini_map.size.y * 64 * Sim.N - 190); main.move(Vector2.ZERO))
	frame = Control.new(); frame.mouse_filter = Control.MOUSE_FILTER_IGNORE; frame.clip_contents = true; mini_map.add_child(frame); frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.draw.connect(func(): var q: Rect2 = main.seen(); var z := mini_map.size; frame.draw_rect(Rect2((q.position.x / (128.0 * Sim.N) + .5) * z.x, (q.position.y + 190) / (64.0 * Sim.N) * z.y, q.size.x / (128.0 * Sim.N) * z.x, q.size.y / (64.0 * Sim.N) * z.y), Color.WHITE, false, 1.5))
func show_map(on: bool) -> void: map_box.visible = on; keep("map", on); _map_mark = []; wait = 0; _place_map()
func _place_map() -> void: # a tall panel on the right pushes the map aside
	var x := -14.0 if not side_panel.visible else -546.0 if open == "paper" else -394.0; map_box.offset_left = x; map_box.offset_right = x
func show_all(on: bool) -> void: # false: nothing but the city
	photo = not on; hud.visible = on; cost.hide()
	if photo: let_go(); toast("Ein Klick zeigt alles wieder", true)

# --- new city -----------------------------------------------------------

var founding: Control ## menu or question above the city, keeps clicks away from the map
var new_map := {"kind": "river", "seed": 11, "hills": .4, "water": .5, "trees": .5, "level": "easy", "size": 128}
var draft := {}
var _old_speed := 1

func open_menu(page := "start") -> void:
	if founding and founding != menu: return
	if not founding: _old_speed = main.speed if main.playing else 1; set_speed(0); let_go(); pull_down(-1); main.store(true)
	if not menu: menu = preload("res://menue.gd").new(); menu.ui = self; menu.main = main; root.add_child(menu); menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.move_child(toast_label, -1)
	founding = menu; menu.show(); hud.hide(); guide_box.hide(); cost.hide(); main.fit(); menu.go(page)
func leave_menu() -> void: # back to the city
	founding = null; menu.hide(); hud.show(); main.fit(); main.show(); set_speed(_old_speed); refresh()
func found() -> void: open_menu("new")
func escape() -> void:
	if pulled >= 0: pull_down(-1)
	else: let_go()
func fresh() -> void: # another city is on the table
	bubbles.clear(); heard = main.sim.feed[0] if main.sim.feed else null; _bubbles(); city_month = -1; sum_day = -1; used = {}; guide_mark = ""; open = ""; _side()
	for k in badges: badges[k].text = ""; badges[k].hide()
	_count()
	if current != "look": choose("look")
	show_view("")

## Shared by the start menu and the panel of the running city.
func options(v: Node, in_city: bool) -> void:
	var so: Sound = main.sound; var s: Sim = main.sim
	for b in Sound.NAMES: _slide(v, Sound.NAMES[b], so.volume[b], .05, func(x): so.set_volume(b, x))
	if so.has_classic(): _switch(v, "Klang von früher", so.classic, func(x): so.set_classic(x)).tooltip_text = "Die alten Töne aus den 90ern"
	if so.own() or not so.has_classic(): _button(v, "Alte Töne verwalten" if so.own() else "Klang von früher einrichten", func(): old_sounds(in_city)).tooltip_text = "Töne aus deinem eigenen SimCity 2000 benutzen"
	_label(v, "Größe der Anzeige", 13, SOFT); _pickone(v, [[0, "Klein"], [1, "Normal"], [2, "Groß"]], settings.size, func(x): keep("size", x); main.fit())
	if ResourceLoader.exists("res://grafik/atlas_neu_d.webp"): _label(v, "Grafik", 13, SOFT); _pickone(v, [[true, "Neu"], [false, "Klassisch"]], main.fine, set_art)
	_switch(v, "Vollbild", DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, func(x): keep("full", x); DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if x else DisplayServer.WINDOW_MODE_WINDOWED))
	_label(v, "Stimmung", 13, SOFT)
	for e in [["night", "Tag und Nacht", "Abends gehen Laternen und Fenster an"], ["seasons", "Jahreszeiten", "Schnee, Blüten und buntes Laub"], ["weather", "Wetter", "Regen, Nebel und Wolken. Nur fürs Auge."]]: _switch(v, e[1], settings[e[0]], func(x): keep(e[0], x)).tooltip_text = e[2]
	_switch(v, "Nach neuen Versionen suchen", settings.news, func(x): keep("news", x)).tooltip_text = "Fragt beim Start einmal bei GitHub nach"
	if not in_city: return
	_label(v, "Diese Stadt", 13, SOFT); _switch(v, "Zufällige Katastrophen", s.disasters, func(x): s.disasters = x); _switch(v, "Auto-Abriss", s.tidy, func(x): s.tidy = x).tooltip_text = "Räumt Ruinen nach einem halben Jahr und Schutt weg, kostenlos"
	_switch(v, "Bautrupp", s.mend, func(x): s.mend = x).tooltip_text = "Repariert zerstörte Straßen einmal im Monat, zum normalen Preis"
	var h := HBoxContainer.new(); v.add_child(h); _button(h, "Nächstes Lied", so.skip); _button(h, "Erste Schritte zeigen", func(): guide_off = false; guide_mark = "-"; toggle("options"))

## Reads the old sounds from the player's own copy of the classic, with help on where to look.
func old_sounds(in_city: bool) -> void:
	var so: Sound = main.sound; var back := ColorRect.new(); back.color = Color(.02, .07, .1, .6); root.add_child(back); back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); back.name = "old_sounds"
	var mid := CenterContainer.new(); back.add_child(mid); mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", box(Color(DARK, 1), 14, 22)); mid.add_child(card)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.custom_minimum_size.x = 460; card.add_child(v); _label(v, "Klang von früher", 20)
	_wrap(_label(v, "Hast du SimCity 2000 auf diesem Rechner? Dann holt sich das Spiel die alten Töne aus deinem eigenen Exemplar. Alles bleibt auf deinem Rechner, es wird nichts hochgeladen."))
	_wrap(_label(v, "1. Drücke auf Automatisch suchen.\n2. Nichts gefunden? Wähle den Ordner selbst oder zieh ihn in dieses Fenster. Auch ein Zip geht.\n3. Der richtige Ordner enthält SC2000.DAT (DOS) oder SOUNDS (Windows)."))
	_wrap(_label(v, "DOS-Fassung: Geräusche und Musik. Windows-Fassung: nur Geräusche.", 13, SOFT))
	var tell := _label(v, "Schon eingerichtet." if so.own() else "", 14, Color("f2c230")); _wrap(tell); var reader := AlteToene.new(); var row := HBoxContainer.new(); v.add_child(row); var tick := Timer.new(); back.add_child(tick); var work := []
	var start := func(places: Array):
		if not reader.busy(): reader.begin(places, ProjectSettings.globalize_path(Sound.OWN), Sound.CLASSIC_SONGS); tick.start(.2)
	work.append(_button(row, "Automatisch suchen", func(): start.call(AlteToene.places())))
	work.append(_button(row, "Ordner wählen", func():
		var d := FileDialog.new(); d.use_native_dialog = true; d.access = FileDialog.ACCESS_FILESYSTEM; d.file_mode = FileDialog.FILE_MODE_OPEN_DIR; d.title = "Ordner mit SimCity 2000"; back.add_child(d); d.dir_selected.connect(func(p): start.call([p])); d.popup_centered(Vector2i(760, 520))))
	if so.own(): work.append(_button(row, "Entfernen", func(): so.forget_own(); tell.text = "Entfernt. Dein Original bleibt unberührt."))
	var drop := func(files: PackedStringArray): start.call(Array(files))
	get_window().files_dropped.connect(drop)
	_button(row, "Schließen", func(): back.queue_free())
	back.tree_exiting.connect(func():
		reader.halt(); get_window().files_dropped.disconnect(drop); so.cache.clear(); so.find_classic()
		if in_city and open == "options": toggle.call_deferred("options", true)
		elif menu and menu.visible: menu.go.call_deferred("options"))
	tick.timeout.connect(func():
		for b in work: if is_instance_valid(b): b.disabled = reader.busy()
		match reader.state:
			"search": tell.text = "Ich suche ..."
			"sounds": tell.text = "Gefunden. Ich lese die Geräusche ..."
			"music": tell.text = "Geräusche fertig. Musik: %d von %d. Das dauert etwa eine Minute, bitte offen lassen." % [reader.done, reader.songs.size()]
			"nothing": tell.text = "Nichts gefunden. Wähle den Ordner selbst."
			"broken": tell.text = "Diese Fassung kann ich leider nicht lesen."
			"done": so.cache.clear(); so.find_classic(); so.set_classic(true); tell.text = "Fertig. Der Klang von früher ist an."
		if not reader.busy(): tick.stop())
	_wrap(_label(v, "SimCity ist eine Marke von Electronic Arts. Skyline 2000 hat mit Electronic Arts nichts zu tun.", 12, SOFT))

func _ask(title: String, text: String) -> VBoxContainer: # a question in the middle, the city waits
	open = ""; _side(); _old_speed = main.speed; set_speed(0)
	founding = ColorRect.new(); founding.color = Color(.02, .07, .1, .55); root.add_child(founding); founding.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mid := CenterContainer.new(); founding.add_child(mid); mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", box(DARK, 14, 22)); mid.add_child(card)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); card.add_child(v); _label(v, title, 20); _label(v, text); return v

func _broke() -> void: # deep in debt: the player decides how to go on
	var s: Sim = main.sim; var v := _ask("Deine Stadt ist pleite", "Du hast über 20.000 $ Schulden.\nDu kannst die Schulden streichen und mit 5.000 $ weiterspielen."); _old_speed = maxi(_old_speed, 1)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h)
	_button(h, "Schulden streichen", func(): s.fresh_start(); close_founding(); toast("Neuer Anfang mit 5.000 $")); _button(h, "Neue Stadt …", func(): s.broke = false; close_founding(); found())

## A street has reached the edge of the map: what shall it be good for?
func offer(d: int) -> void:
	if founding: return
	var s: Sim = main.sim; var town: String = s.towns[d]
	var v := _ask("Verbindung nach %s" % town, "Deine Strecke reicht bis zum Kartenrand. %s will mit dir\nzusammenarbeiten. Das kostet einmal %s $.\nDie Art kannst du später kostenlos wechseln." % [town, num(Sim.TREATY_PRICE)])
	_treaties(v, d, close_founding); _button(v, "Nein danke", close_founding)
func _treaties(v: Node, d: int, done: Callable) -> void:
	var s: Sim = main.sim
	for k in Sim.TREATIES:
		var b := _button(v, "%s\n%s" % Sim.TREATIES[k], func():
			if s.sign_treaty(d, k): done.call(); toast("%s: %s" % [s.towns[d], Sim.TREATIES[k][0]], true); main.top.queue_redraw()
			else: toast("Dafür brauchst du %s $" % num(Sim.TREATY_PRICE)), true)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 13); b.set_pressed_no_signal(s.treaties.get(d, "") == k)

func close_founding() -> void: # Esc and every way out of a question or the menu
	if not founding: return
	if founding == menu: menu.back(); return
	founding.queue_free(); founding = null; set_speed(_old_speed)

static func relief(map: Dictionary) -> Image: # small picture of a landscape, back to front
	var im := Image.create(1120, 640, false, Image.FORMAT_RGBA8); var n: int = map.size; var w := n + 1; var f := 128.0 / n; var big := n > 128
	for k in 2 * n - 1:
		for a in range(maxi(0, k - n + 1), mini(n, k + 1)):
			var b := k - a; var i := a * n + b; var c := a * w + b; var h: int = map.corner[c]; var ga: int = map.corner[c + w] - h; var gb: int = map.corner[c + 1] - h; var x := 560 + int((a - b) * 4.3 * f) - 4; var y := 62 + int((a + b) * 2.15 * f) - int((h - 4) * 5 * f)
			var col := Color("6f9a49").lightened((h - 4) * .035)
			if map.wet[i]: col = Color("4b8fc4")
			elif ga or gb: col = Color("a5754f").lightened(clampf(.12 * (ga - gb), 0, .3)).darkened(clampf(.12 * (gb - ga), 0, .3))
			im.fill_rect(Rect2i(x, y, 5 if big else 9, (4 if big else 6) + (9 if h > 4 else 0)), col)
			if map.tree[i] and not map.wet[i]: im.fill_rect(Rect2i(x + 1, y - 1, 2, 3) if big else Rect2i(x + 2, y - 2, 4, 5), Color("35682f") if (a + b) % 3 else Color("467d38"))
	return im

var _map_im: Image
var _map_tex: ImageTexture
var _map_cells := PackedInt32Array() ## cell below every pixel
var _map_row := 104
var _map_mark := []
func _paint_map(rows := 104) -> void:
	var s: Sim = main.sim
	if _map_cells.is_empty() or _map_im.get_meta("n") != Sim.N:
		_map_im = Image.create(208, 104, false, Image.FORMAT_RGBA8); _map_im.set_meta("n", Sim.N); _map_tex = ImageTexture.create_from_image(_map_im); mini_map.texture = _map_tex; _map_cells.resize(208 * 104); _map_row = 0; rows = 104
		for y in 104:
			for x in 208: var u := y / 104.0 * 2 * Sim.N; var v := (x / 208.0 - .5) * 2 * Sim.N; _map_cells[y * 208 + x] = Sim.at(floori((u + v) / 2), floori((u - v) / 2))
	var end := mini(104, _map_row + rows)
	for q in range(_map_row * 208, end * 208):
		var i := _map_cells[q]
		if i < 0: continue
		var c: Color; var t := s.tile[i]; var z := s.zone[i]
		if s.over(i): c = Color("ffb52e")
		elif t and Sim.way_kind[t] == 1: c = Color("dfe3e4")
		elif z: c = main.zone_color(z); c = c if s.anchor[i] >= 0 else c.darkened(.35)
		elif t and Sim.way_kind[t] == 2: c = Color("5b4636")
		elif s.anchor[i] >= 0: c = Color("f0ead8")
		elif Sim.is_tree(t): c = Color("3c7038")
		elif s.wet[i]: c = Color("1b5f95")
		else: c = Color("6f9447").lightened((s.land[i] - 4) * .07)
		_map_im.set_pixel(q % 208, q / 208, c)
	_map_row = end
	if end == 104: _map_tex.update(_map_im)

func signed(n: int) -> String: return ("+" if n > 0 else "") + num(n)
func typing() -> bool: return get_viewport().gui_get_focus_owner() is LineEdit
func set_speed(n: int) -> void:
	if n: _tempo = n
	main.speed = n; play_button.icon = load("res://grafik/zeichen/%s.svg" % ("pause" if n else "weiter")); play_button.tooltip_text = "Pause, Leertaste" if n else "Weiter, Leertaste"; tempo_button.queue_redraw(); _chip()
var _tempo := 1 ## speed before the pause
func pause() -> void: set_speed(0 if main.speed else _tempo)
func show_view(v: String) -> void:
	main.set_view(v)
	for k in view_buttons: view_buttons[k].set_pressed_no_signal(k == v)
	_chip()

func choose(t: String) -> void:
	if t == "undo" or t == "redo":
		if main.sim.call(t): main.sound.play("zurueck")
		else: toast("Nichts zum Zurücknehmen" if t == "undo" else "Nichts zum Wiederholen")
		tool_buttons[t].set_pressed_no_signal(false); return
	if Sim.UNLOCKS.has(t) and not main.sim.has(t): toast("%s: erst mit Punkten freischalten" % Sim.UNLOCKS[t][0]); toggle("stars", true); t = "look"
	current = t; cost.hide()
	var lit := "homes" if t in ZONE_KEYS else t
	for k in tool_buttons: tool_buttons[k].set_pressed_no_signal(k == lit)
	for c in sub.get_children(): sub.remove_child(c); c.queue_free()
	var v := _head(sub, "", "", let_go, "Schließen, Esc"); sub_title = v.get_meta("title"); sub.visible = t != "look"
	for q in TOOLS: if q[0] == lit: sub_title.text = q[1]; v.get_meta("pic").texture = sym(q[2]); v.get_meta("pic").show()
	if HINTS.has(t): _label(v, HINTS[t])
	match t:
		"homes", "shops", "work", "office":
			var list := []
			for z in Sim.ZONES: list.append(["zone", "%s, %d $ je Feld" % [Sim.ZONES[z][0], Sim.ZONES[z][1]], {"zone": z}, AREAS[z][0], AREAS[z][1]])
			if t != "homes" and not wanted: wanted = ["zone", {"zone": Sim.zone_for(ZONE_KEYS.find(t))}]
			if wanted and not main.sim.zone_open(wanted[1].zone): toast(_zone_lock(wanted[1].zone)); wanted = []
			_choices(v, list); wanted = []
		"district": _districts(v); show_view("district")
		_:
			if GROUPS.has(t): _choices(v, GROUPS[t])
			else: main.set_tool(t)
	if t == "transit": _line_list(v)
	if t == "marks": _button(v, "Sammelalbum: %d von %d" % [main.sim.marks.size(), Marks.ALL.size()], func(): toggle("marks", true))
	if t in ZONE_KEYS + ["tree", "green", "district"]: _label(v, "Shift + Klick füllt den ganzen Block", 12, SOFT)
	elif t in ["roads", "transit"]: _label(v, "Shift + Klick baut am letzten Ende weiter", 12, SOFT)
	sub.reset_size.call_deferred(); _chip()
	if t != "district" and main.view == "district": show_view("")

# --- going along with a car or a person -------------------------------------

var _along: PanelContainer
var _who: Label
var _where: Label
func go_along(q) -> void: # null: let them go
	main.street.follow = q
	if not _along:
		_along = PanelContainer.new(); _along.add_theme_stylebox_override("panel", glass(12, 12)); hud.add_child(_along); _along.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); _along.grow_horizontal = Control.GROW_DIRECTION_BOTH; _along.grow_vertical = Control.GROW_DIRECTION_BEGIN; _along.offset_bottom = -118; _along.offset_top = -118
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); _along.add_child(h); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); h.add_child(v)
		_who = _label(v, "", 16); _where = _label(v, "", 13, SOFT); _button(h, "Loslassen", func(): go_along(null))
	_along.visible = q != null
	if q: var t: Array = main.street.words(q); _who.text = t[0]; _where.text = t[1]; _along.offset_left = 0; _along.offset_right = 0; _along.reset_size()
func arrived() -> void:
	if _along and _along.visible: _along.hide(); toast("Angekommen", true)
	main.street.follow = null
func let_go() -> void: # tool, selection and side panel
	if main.street.follow: go_along(null); return
	choose("look"); main.select(-1)
	if open: open = ""; _side()
func tool_key(k: String) -> void:
	for t in KEYS:
		if KEYS[t] == k or k == "Period" and KEYS[t] == "." or k == "Comma" and KEYS[t] == ",": choose(t); main.sound.play("klick", .6)
func next_choice(way: int) -> void: # the next button in the list beside the toolbar
	var list := []
	for b in sub.find_children("*", "Button", true, false):
		if b.button_group and b.get_meta("ok", true): list.append(b)
	for n in list.size():
		if list[n].button_pressed: var b: Button = list[posmod(n + way, list.size())]; b.button_pressed = true; b.pressed.emit(); return

## Take the tool for whatever stands on this cell.
func pipette(i: int) -> void:
	if i < 0: return
	var s: Sim = main.sim; var o := s.anchor[i] if s.anchor[i] >= 0 else i; var t := s.tile[o]; var id := s.thing_at(o); var o_ := {}
	if s.over(i): id = "highway"
	elif s.zone[i] and not id: id = "zone"; o_ = {"zone": s.zone[i]}
	elif Sim.is_round(t): id = "round"
	elif Sim.is_ramp(t): id = "ramp"
	elif Sim.is_tunnel(t): id = "tunnel"
	elif t == Sim.AVENUE: id = "avenue"
	elif t == Sim.QUIET: id = "quiet"
	elif t == Sim.MAIN: id = "main"
	elif t == Sim.RAIL: id = "rail"
	elif Sim.is_road(t): id = "road"
	elif t == Sim.LINE: id = "line"
	elif Sim.is_tree(t): id = "tree"
	if not id: toast("Hier steht nichts zum Kopieren"); return
	if not s.has(id) or id == "zone" and not s.zone_open(s.zone[i]): toast(_zone_lock(s.zone[i]) if id == "zone" else "Noch nicht freigeschaltet"); return
	var group: String = ZONE_KEYS[s.kind(i)] if id == "zone" else ""
	for g in GROUPS:
		for q in GROUPS[g]:
			if q[0] == id and not group: group = g
	wanted = [id, o_]; choose(group); wanted = []; main.sound.play("klick", .6)
	if id == "zone": toast(Sim.ZONES[s.zone[i]][0], true)
	else: toast(Sim.THINGS[id].name if Sim.THINGS.has(id) else {"road": "Straße", "avenue": "Allee", "quiet": "Wohnstraße", "main": "Hauptstraße", "rail": "Schiene", "line": "Stromleitung", "tree": "Bäume", "highway": "Autobahn", "ramp": "Auffahrt", "round": "Kreisverkehr", "tunnel": "Tunnel"}[id], true)
var wanted := [] ## tool and options the pipette asks for

var used := {} ## what was chosen last in each group
var sub_title: Label
var _choice := [] ## name and price of the chosen thing
## Tiles with picture and name, locked ones as a dark shape. Below them price and note of the chosen one.
func _choices(v: VBoxContainer, list: Array) -> void:
	var group := ButtonGroup.new(); var picked := false; var first: int = used.get(current, 0); var tool_name := sub_title.text
	var grid := GridContainer.new(); grid.columns = [1, 1, 2, 3, 4, 5, 3, 4, 4, 5, 5][mini(list.size(), 10)]; grid.add_theme_constant_override("h_separation", 6); grid.add_theme_constant_override("v_separation", 6); v.add_child(grid)
	var row := HBoxContainer.new(); v.add_child(row)
	cover_label = _label(v, "", 13, Color("8fe0ae")); cover_label.hide(); v.move_child(cover_label, 1)
	var facts := VBoxContainer.new(); facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL; facts.size_flags_vertical = Control.SIZE_SHRINK_CENTER; row.add_child(facts)
	var price_row := HBoxContainer.new(); facts.add_child(price_row); var what := _label(price_row, "", 15); what.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var price := _label(price_row, ""); var text := _label(facts, ""); text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; text.custom_minimum_size.x = 212
	if first and not main.sim.has(list[first][0]): first = 0
	var free := func(q: Array) -> bool: return main.sim.zone_open(q[2].zone) if q[0] == "zone" else main.sim.has("metro") if q[0] == "lines" and q[2].kind == "metro" else main.sim.has(q[0])
	if first and not free.call(list[first]): first = 0
	for n in list.size():
		var q: Array = list[n]; var id: String = q[0]; var ok: bool = free.call(q); var o: Dictionary = q[2] if q.size() > 2 else {}
		var parts: PackedStringArray = (q[1] if q.size() > 1 else "%s, %s $" % [Sim.THINGS[id].name, num(Sim.THINGS[id].price)]).split(", "); var name_ := parts[0]; var cost_ := parts[1] if parts.size() > 1 else ""; var note: String = q[4] if q.size() > 4 else NOTES.get(id, "")
		if Sim.THINGS.has(id):
			var th: Dictionary = Sim.THINGS[id]; note = th.note
			if th.has("gift"):
				if not th.price: cost_ = "geschenkt"
				if not ok: note = "Ab %s Einwohnern" % num(th.gift)
				elif not th.price and main.sim.built.has(id): note = "Steht schon in der Stadt"
			if th.has("mark"):
				var q_ := Marks.score(main.sim, id)
				note = ("Steht in deiner Stadt. " if Marks.has(main.sim, id) else "") + th.note if ok else "Ziel: %s\nDu hast: %s von %s" % [Marks.ALL[id][2], num(q_[0]), num(q_[1])]
			if th.has("power"): note += "\nStrom für %s kleine Häuser" % num(th.power)
			if th.has("upkeep"): note += ", %d $ im Jahr" % th.upkeep
		if not ok and Sim.UNLOCKS.has(id): note = "Gesperrt: %d Punkt%s" % [Sim.UNLOCKS[id][1], "" if Sim.UNLOCKS[id][1] == 1 else "e"]
		if not ok and id != "zone" and not main.sim.is_open(id): note = main.sim.lock_note(id)
		elif not ok and id == "lines": note = "Erst die U-Bahn mit Punkten freischalten"
		if Sim.EXTENDABLE.has(id): note += "\nAusbau später: %s" % Sim.EXTENDABLE[id]
		var art_: String = q[3] if q.size() > 3 else ("b%d" % Sim.THINGS[id].tile if Sim.THINGS.has(id) else "")
		var show_ := func(): what.text = name_; price.text = cost_; text.text = note + ("\n%s: %s" % [_wish_word(o.zone), main.sim.wish_note(o.zone)] if id == "zone" else ""); _choice = [name_, cost_]; _chip()
		var b := _button(grid, name_, func():
			if ok: used[current] = n; main.set_tool(id, o); show_.call()
			elif Sim.UNLOCKS.has(id): toast("Erst mit Punkten freischalten"); toggle("stars", true); choose(current)
			else: toast(note); choose(current), true)
		if id == "zone": 
			if not ok: note = _zone_lock(o.zone)
			_wish_bar(b, o.zone)
		b.button_group = group; _tile(b, art_, ok); b.tooltip_text = note
		if ok and not picked and (n >= first if not wanted else id == wanted[0] and o == wanted[1]): picked = true; b.button_pressed = true; main.set_tool(id, o); used[current] = n; show_.call()
	if not picked:
		main.set_tool("look"); row.hide(); _choice = []; _chip()
		if not main.sim.is_open(list[0][0]): _label(v, main.sim.lock_note(list[0][0]), 13, Color("ffc27a")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

## The picture without its empty border, so that every building fills its tile.
var _cut := {}
var _sheet: Image
func _close_up(n: String) -> Texture2D:
	if n.begins_with("@"): return sym(n.substr(1))
	if _cut.has(n): return _cut[n]
	var t := thumb(n); var a := t as AtlasTexture; var src: Texture2D = a.atlas if a else t; var part := a.region if a else Rect2(Vector2.ZERO, t.get_size()); var im: Image
	if a and main.art[n].has("b"): # the packer has measured it
		var m: Array = main.art[n].b; var x := AtlasTexture.new(); x.atlas = src; x.region = Rect2(part.position + Vector2(m[0], m[1]), Vector2(m[2], m[3])); var w := maxf(m[2], m[3]); x.margin = Rect2((Vector2(w, w) - x.region.size) / 2, Vector2(w, w) - x.region.size); _cut[n] = x; return x
	if a:
		if not _sheet: _sheet = src.get_image()
		im = _sheet.get_region(Rect2i(part))
	else: im = src.get_image()
	if im.is_compressed(): im.decompress()
	var f := minf(1, 48 / maxf(part.size.x, part.size.y)); im.resize(maxi(1, int(part.size.x * f)), maxi(1, int(part.size.y * f)), Image.INTERPOLATE_BILINEAR); var u := Rect2()
	for y in im.get_height(): for x in im.get_width():
		if im.get_pixel(x, y).a > .75: u = Rect2(x, y, 1, 1) if not u.has_area() else u.merge(Rect2(x, y, 1, 1)) # leaves out the shadow
	var c := AtlasTexture.new(); c.atlas = src; c.region = Rect2(part.position + u.position / f, u.size / f) if u.has_area() else part
	var q := maxf(c.region.size.x, c.region.size.y); c.margin = Rect2((Vector2(q, q) - c.region.size) / 2, Vector2(q, q) - c.region.size); _cut[n] = c; return c

func _tile(b: Button, art_: String, ok: bool) -> void:
	b.custom_minimum_size = Vector2(118, 104); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.set_meta("ok", ok); b.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	b.add_theme_font_size_override("font_size", 12); b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.icon = _close_up(art_) if art_ else null; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP; b.add_theme_constant_override("icon_max_width", 68); b.add_theme_constant_override("h_separation", 2)
	var on := box(Color("2f8fd0"), 7, 6); on.border_color = Color("8fd4ff"); on.set_border_width_all(1)
	b.add_theme_stylebox_override("normal", box(Color(1, 1, 1, .06), 7, 6)); b.add_theme_stylebox_override("hover", box(Color(1, 1, 1, .15), 7, 6))
	for q in ["pressed", "hover_pressed"]: b.add_theme_stylebox_override(q, on)
	for q in ["font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(q, Color.WHITE)
	if ok: return
	for q in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]: b.add_theme_color_override(q, Color("7d8f99") if current == "marks" else Color("33454f"))
	b.add_theme_color_override("font_color", SOFT); var l := TextureRect.new(); l.texture = sym("lock"); l.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(l); l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); l.size = Vector2(22, 22); l.offset_left = 20; l.offset_right = 42; l.offset_top = 50; l.offset_bottom = 72

func _districts(v: VBoxContainer) -> void:
	var group := ButtonGroup.new()
	for n in main.sim.districts.size():
		var d: Dictionary = main.sim.districts[n]; var h := HBoxContainer.new(); v.add_child(h)
		var b := _button(h, "Malen", func(): main.set_tool("district", {"id": n + 1}), true); b.button_group = group; b.add_theme_color_override("font_color", main.DISTRICT_COLOR[n])
		var e := LineEdit.new(); e.text = d.name; e.custom_minimum_size.x = 120; e.text_changed.connect(func(t): d.name = t); e.text_submitted.connect(func(_t): e.release_focus()); h.add_child(e)
		var q := _button(h, "Niedrig bauen", func(): d.quiet = not d.quiet, true); q.set_pressed_no_signal(d.quiet); q.tooltip_text = "Keine Hochhäuser in diesem Viertel"
		var r := _button(h, "Halbe Steuern", func(): d.relief = not d.relief, true); r.set_pressed_no_signal(d.relief); r.tooltip_text = "Wächst schneller, bringt weniger Geld"
		var p := OptionButton.new(); p.focus_mode = Control.FOCUS_NONE; p.tooltip_text = "Aussehen des Viertels"; h.add_child(p); p.custom_minimum_size.x = 130
		for k in Sim.LOOKS: p.add_item(Sim.LOOKS[k][0]); p.set_item_tooltip(p.item_count - 1, Sim.LOOKS[k][1])
		p.selected = Sim.LOOKS.keys().find(d.get("look", "")); p.item_selected.connect(func(x): d.look = Sim.LOOKS.keys()[x]; toast("%s: %s" % [d.name, Sim.LOOKS[d.look][1]] if d.look else "%s sieht wieder normal aus" % d.name, true))
		if n == 0: b.button_pressed = true; main.set_tool("district", {"id": 1})
	_label(v, "Aussehen: Häuser bauen nach und nach um", 12, SOFT)
	_button(v, "Viertel löschen", func(): main.set_tool("district", {"id": 0}), true).button_group = group

func show_cost(p: Vector2, plan: Dictionary) -> void:
	cost.visible = not plan.is_empty() and not (main.drag_from >= 0 and plan.msg == "Liegt schon") # starting on a street is fine
	if not plan: return
	cost.text = plan.msg if plan.msg else ("Kostenlos bis zum ersten Bau" if plan.has("free") else plan.hint if plan.has("hint") else "%d × %d Blöcke, %s $" % [plan.grid.x, plan.grid.y, num(plan.cost)] if plan.has("grid") else "%d Stück, %s $" % [plan.cells.size(), num(plan.cost)] if plan.has("row") else "%s $" % num(plan.cost) if plan.cost else "%d Felder" % plan.cells.size()); cost.add_theme_color_override("font_color", Color("ff9d8f") if plan.msg else Color.WHITE)
	if plan.get("block") and not plan.msg: cost.text = "Ganzer Block, " + cost.text
	if plan.has("smooth") and not plan.msg: cost.text = "Hang glätten, " + cost.text
	if plan.has("raze") and not plan.msg: cost.text += "\n%d %s abgerissen" % [plan.raze.size(), "Haus wird" if plan.raze.size() == 1 else "Häuser werden"]
	if plan.get("mood"):
		var n: int = plan.mood.filter(func(q): return q[1]).size()
		cost.text += "\n%d Häuser %s" % [n, "freuen sich" if Sim.MOOD[plan.mood_of][1] > 0 else "ärgern sich"] if n else "\nHaben das hier schon"
	cost.size = Vector2.ZERO; cost.position = p + Vector2(18, 18)

func note(p: Vector2, t: String) -> void: cost.show(); cost.text = t; cost.add_theme_color_override("font_color", Color.WHITE); cost.size = Vector2.ZERO; cost.position = p + Vector2(18, 18)

## Placing a school shows who has one. Pipes, wires and lines have a view of their own.
var cover_label: Label
var _auto := false
func auto_view(t: String, _o := {}) -> void:
	var v := "cover" if More.COVER.has(t) else "lines" if t == "lines" else "water" if t in ["pump", "tower"] else "trash" if t in ["dump", "burn"] else ""
	if v:
		if main.view != v: show_view(v)
		_auto = true
	elif _auto: _auto = false; if main.view in ["cover", "lines", "water", "trash"]: show_view("")
	if v == "cover": main.more.find_cover()
	tell_cover()
func tell_cover() -> void:
	if not is_instance_valid(cover_label): return
	if main.view == "trash" and main.tool in ["dump", "burn"]:
		var s: Sim = main.sim; var room := s.waste_room(); var bad: bool = s.litter > .04 or not room and s.residents() >= Sim.MESSY
		cover_label.show(); cover_label.text = s.litter_note().replace("Klicke hier und setze", "Setze") if bad else "Noch kümmern sich die Leute selbst darum." if not room else "Müllabfuhr für %s von %s Einwohnern. Alles gut!" % [num(mini(room, s.residents())), num(s.residents())]; cover_label.add_theme_color_override("font_color", Color("ffc27a") if bad else Color("8fe0ae")); return
	cover_label.visible = main.view == "cover" and More.COVER.has(main.tool)
	if cover_label.visible: cover_label.text = main.more.cover_text(); var n: int = main.more.share; cover_label.add_theme_color_override("font_color", SOFT if n < 0 else Color("8fe0ae") if n > 80 and not main.more.full else Color("ffc27a") if n > 45 else Color("ff9d8f"))

# --- lines ----------------------------------------------------------------

var _done: Button
func _line_list(v: VBoxContainer) -> void:
	var s: Sim = main.sim; _done = _button(v, "Linie fertig (Enter)", main.more.finish); _done.visible = main.more.stops.size() > 1
	if not s.lines: return
	_label(v, "Deine Linien", 13, SOFT); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 14); v.add_child(g)
	for n in s.lines.size():
		var q: Dictionary = s.lines[n]; var h := HBoxContainer.new(); h.custom_minimum_size.x = 250; g.add_child(h); var tag := _label(h, q.name, 13, Color.WHITE); var sb := box(Color(q.color), 5, 1); sb.content_margin_left = 8; sb.content_margin_right = 8; tag.add_theme_stylebox_override("normal", sb)
		var b := _button(h, "%s, %s Fahrgäste" % [Flow.KINDS[q.kind].name, num(q.get("month", 0))] if q.get("way") else "%s: unterbrochen" % Flow.KINDS[q.kind].name, func(): main.cam.position = main.pos_i(q.stops[q.stops.size() / 2]); main.move(Vector2.ZERO)); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 13)
		_button(h, "×", func(): s.drop_line(s.lines.find(q)); main.sound.play("abriss", .5); choose("transit")).tooltip_text = "Linie auflösen"
func line_state(all := false) -> void:
	if all and current == "transit": choose.call_deferred("transit")
	elif is_instance_valid(_done): _done.visible = main.more.stops.size() > 1; sub.reset_size.call_deferred()

# --- tasks and newspaper ----------------------------------------------------

func _tasks(v: VBoxContainer) -> void:
	var s: Sim = main.sim
	for q in s.quests:
		var c := PanelContainer.new(); var sb := box(Color("2c5a48") if q.on else Color("2a4a5c"), 7, 9); c.add_theme_stylebox_override("panel", sb); v.add_child(c); var w := VBoxContainer.new(); w.add_theme_constant_override("separation", 3); c.add_child(w)
		var h := HBoxContainer.new(); w.add_child(h); _image(h, "task", 22); _label(h, q.title, 15); var t := _label(w, q.text, 13); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label(w, "%s $ und bessere Stimmung" % num(q.money), 12, Color("ffe08a")); var r := HBoxContainer.new(); w.add_child(r)
		if q.on: _label(r, "Noch %d Monate" % maxi(0, q.until - s.month()), 12, Color("8fe0ae")).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else: _button(r, "Annehmen (%d Monate)" % q.time, func(): Life.accept(s, q); main.sound.play("ausbau", .6); _side()); _button(r, "Nein", func(): s.quests.erase(q); s.quest_log[q.kind] = s.month(); _side())
		if q.cell >= 0: _button(r, "Zeigen", func(): main.cam.position = main.pos_i(q.cell); main.cam.zoom = Vector2.ONE * maxf(main.cam.zoom.x, .8 / main.ui_scale); main.more.splash(q.cell); main.move(Vector2.ZERO))
func _paper(v: VBoxContainer) -> void:
	var s: Sim = main.sim; var ink := Color("2b2620"); var c := PanelContainer.new(); var sb := box(Color("f3ead6"), 3, 12); c.add_theme_stylebox_override("panel", sb); v.add_child(c); var w := VBoxContainer.new(); w.add_theme_constant_override("separation", 2); c.add_child(w); var serif := SystemFont.new(); serif.font_names = PackedStringArray(["Georgia", "Times New Roman"]); serif.font_weight = 700; var plain := SystemFont.new(); plain.font_names = serif.font_names
	var p: Dictionary = s.papers[clampi(_issue, 0, s.papers.size() - 1)]; var t := _label(w, "Skyline Kurier", 25, ink); t.add_theme_font_override("font", serif); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.read = true; _count(); var d := _label(w, ("Nr. %d  ·  " % p.no if p.has("no") else "") + "%s %d  ·  %s  ·  2 Cent" % [MONTH_NAMES[p.month % 12], 2000 + p.month / 12, s.title], 11, Color("6b5f4d")); d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; d.clip_text = true
	for n in p.news.size():
		var q: Dictionary = p.news[n]; var line := ColorRect.new(); line.color = Color("6b5f4d", .55); line.custom_minimum_size.y = 1; w.add_child(line)
		if q.get("part", ""): var part := _label(w, q.part, 11, Color("8a4b2a")); part.add_theme_font_override("font", serif); part.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var head := _label(w, q.head, 18 if n == 0 else 14, ink); head.add_theme_font_override("font", serif); head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; var text := _label(w, q.text, 13, Color("453d31")); text.add_theme_font_override("font", plain); text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if q.head == "": head.hide()
		if n == 0 and p.has("photo"):
			if p.get("jpg", PackedByteArray()).size():
				var im := Image.new(); im.load_jpg_from_buffer(p.jpg); var pic := TextureRect.new(); pic.texture = ImageTexture.create_from_image(im); pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; pic.custom_minimum_size.y = 190; pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.tooltip_text = "Zeigen"; pic.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; w.add_child(pic); w.move_child(pic, line.get_index() + 1)
				pic.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: main.jump(p.photo[0]))
				var under := _label(w, p.photo[1], 11, Color("6b5f4d")); under.add_theme_font_override("font", plain); under.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; w.move_child(under, pic.get_index() + 1)
		if q.cell >= 0: for l in [head, text]: l.mouse_filter = Control.MOUSE_FILTER_STOP; l.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; l.tooltip_text = "Zeigen"; l.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: main.jump(q.cell))
	if s.papers.size() > 1: var h := HBoxContainer.new(); v.add_child(h); _button(h, "‹ Älter", func(): _issue = mini(_issue + 1, s.papers.size() - 1); _side()).disabled = _issue >= s.papers.size() - 1; _button(h, "Neuer ›", func(): _issue = maxi(_issue - 1, 0); _side()).disabled = _issue == 0; if Life.unread(s) > 1: _button(h, "Zur neuesten", _all_read).tooltip_text = "Alle anderen gelten dann als gelesen"
var _issue := 0
## The badge on the newspaper counts the issues nobody has read yet.
func _count() -> void:
	if badges.has("paper"): var n := Life.unread(main.sim); badges.paper.text = str(n); badges.paper.visible = n > 0
## A new issue is out. Whoever is reading keeps the page.
func printed() -> void:
	if open == "paper": _issue += int(main.sim.papers.size() > 1); _side()
	else: _count()
func _all_read() -> void:
	for p in main.sim.papers: p.read = true
	_issue = 0; _side()

# --- the city as a film -----------------------------------------------------------

func film() -> void:
	var s: Sim = main.sim
	if s.album.size() < 2: toast("Der Zeitraffer braucht noch etwas. Alle zwei Jahre kommt ein Bild dazu."); return
	if founding: return
	open = ""; _side(); _old_speed = main.speed; set_speed(0); hud.hide(); var stage := ColorRect.new(); founding = stage; stage.color = Color("0b161c"); root.add_child(stage); stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); stage.tree_exiting.connect(func(): hud.show())
	var pics := []
	for q in s.album: var im := Image.new(); im.load_jpg_from_buffer(q.jpg); pics.append(ImageTexture.create_from_image(im))
	var two := []
	for k in 2: var r := TextureRect.new(); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; stage.add_child(r); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); two.append(r)
	var bar := PanelContainer.new(); bar.add_theme_stylebox_override("panel", glass(12, 14)); stage.add_child(bar); bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); bar.grow_horizontal = Control.GROW_DIRECTION_BOTH; bar.grow_vertical = Control.GROW_DIRECTION_BEGIN; bar.offset_left = 0; bar.offset_right = 0; bar.offset_bottom = -34; bar.offset_top = -34; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); bar.add_child(h)
	var year := _label(h, "", 26); year.custom_minimum_size.x = 74; var people := _label(h, "", 15, Color("7fe3a0")); people.custom_minimum_size.x = 150; var sl := HSlider.new(); sl.max_value = pics.size() - 1; sl.step = .01; sl.custom_minimum_size = Vector2(340, 24); sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER; sl.focus_mode = Control.FOCUS_NONE; h.add_child(sl)
	var paint := func(x: float) -> void: var n := int(x); two[0].texture = pics[n]; two[1].texture = pics[mini(n + 1, pics.size() - 1)]; two[1].modulate.a = smoothstep(.45, 1, x - n); var a: Dictionary = s.album[roundi(x)]; year.text = str(2000 + a.day / 300); people.text = "%s Einwohner" % num(a.people)
	var now := {"t": null}; sl.value_changed.connect(paint); var go := func() -> void:
		if now.t: now.t.kill()
		sl.value = 0; now.t = stage.create_tween(); now.t.tween_property(sl, "value", sl.max_value, pics.size() * .75)
	sl.drag_started.connect(func(): if now.t: now.t.kill()); _button(h, "Nochmal", go); _button(h, "Schließen", close_founding); paint.call(0.0); go.call()

func toast(t: String, good := false) -> void: toast_label.add_theme_stylebox_override("normal", box(Color("24704af5") if good else Color("a8322af5"), 8, 10)); toast_label.text = t; toast_label.size = Vector2.ZERO; toast_label.position = Vector2((root.size.x - toast_label.get_minimum_size().x) / 2, 64); toast_label.show(); toast_left = 3.0
func save_city() -> void:
	if main.store(): toast("%s ist gespeichert" % main.sim.title, true)
	else: toast("Speichern hat nicht geklappt")

func toggle(what: String, force := false) -> void:
	open = "" if open == what and not force else what
	if open == "paper": _issue = 0; for n in main.sim.papers.size(): if not main.sim.papers[n].get("read", true): _issue = n # the oldest one still unread, so stories are read in their order
	_side()
	if main.picked >= 0: main.picked = -1; main.top.queue_redraw()

func show_info(i: int) -> void:
	open = "info" if i >= 0 else ("" if open == "info" else open); _side()

func _side() -> void:
	for c in side_panel.get_children(): side_panel.remove_child(c); c.queue_free()
	side_panel.visible = open != ""; _dodge(); feed_box.visible = open == ""; _place_map(); _count(); if badges.has(open) and open != "paper": badges[open].text = ""; badges[open].hide()
	if not open: return
	var v := _head(side_panel, "", "", func(): if open == "info": main.select(-1) else: toggle(open), "Schließen, Esc"); v.add_theme_constant_override("separation", 4); _roll(v); var s: Sim = main.sim
	match open:
		"options": _title(v, "Einstellungen"); options(v, true)
		"voices", "paper":
			_title(v, "Meldungen" if open == "voices" else "Zeitung"); var some := 0
			if open == "voices": _tasks(v)
			elif s.papers: _paper(v)
			for m in s.feed:
				if is_event(m) != (open == "paper") or some >= (3 if open == "paper" and s.papers else 7 - s.quests.size()): continue
				some += 1; _label(v, _when(m.day), 12, SOFT); var b := _button(v, m.text, func(): _answer(m)); b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 13)
			if not some and (open == "voices" or not s.papers): _label(v, "Noch ist es still in %s." % s.title if open == "voices" else "Die erste Ausgabe kommt bald.")
		"city":
			_title(v, "Stadt"); var called := LineEdit.new(); called.text = s.title; called.max_length = 24; called.tooltip_text = "Stadtname ändern"; v.add_child(called)
			called.text_changed.connect(func(t): s.title = t.strip_edges() if t.strip_edges() else "Meine Stadt"; refresh()); called.text_submitted.connect(func(_t): called.release_focus())
			_row(v, "Zufriedenheit", "%d %%" % s.approval)
			for q in s.city_needs(): _bar(v, q[0], q[1])
			_row(v, "Einwohner", num(s.residents())); _row(v, "Arbeitsplätze", num(s.jobs() * 10)); _row(v, "Leere Wohnungen", num(s.empty_homes * 10))
			if s.riders: _row(v, "Fahrgäste im Monat", num(s.riders))
			if s.guests > 5: _row(v, "Besucher", "%s von %s Betten" % [num(int(s.guests)), num(Life.beds(s))])
			if s.wins: _row(v, "Aufgaben geschafft", str(s.wins))
			if s.album: _button(v, "Zeitraffer der Stadt ansehen", film)
			if s.ages.size() == 18 and s.residents() > 0:
				_label(v, "Lebensläufe", 15); var py := Control.new(); py.custom_minimum_size = Vector2(270, 130); v.add_child(py); py.tooltip_text = "Wer als Kind lernt, arbeitet später besser.\nZwei Lebensjahre dauern ein Spieljahr."
				py.draw.connect(func():
					var most := 1.0
					for n in 18: most = maxf(most, s.ages[n])
					for n in 18: py.draw_rect(Rect2(44, 122 - n * 7, 222 * s.ages[n] / most, 6), Color("e08a4f").lerp(Color("5cc98a"), clampf((s.wits[n] - 60) / 60, 0, 1)))
					for n in [0, 4, 13]: py.draw_string(root.theme.default_font, Vector2(0, 129 - n * 7), ["Kinder", "", "", "", "ab 20"][n] if n < 5 else "ab 65", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, SOFT))
				_label(v, "Grün: gut gebildet. Orange: wenig Schule.", 12, SOFT)
				_row(v, "Kinder, Rentner", "%d %%, %d %%" % [roundi(s.share(0, 3) * 100), roundi(s.share(13, 17) * 100)]); _row(v, "Lebenserwartung", "%d Jahre" % s.lifespan)
			var pair := HBoxContainer.new(); v.add_child(pair); _button(pair, "Nachbarstädte", func(): toggle("towns"))
			_button(pair, "Auto-Abriss: %s" % ("an" if s.tidy else "aus"), func(): s.tidy = not s.tidy; _side()).tooltip_text = "Räumt Ruinen nach einem halben Jahr und Schutt weg, kostenlos"
			if s.wrecks and s.repair_cost(): _button(v, "Zerstörte Straßen reparieren, %s $" % num(s.repair_cost()), func():
				if s.repair(): _side(); toast("Repariert")
				else: toast("Zu teuer"))
		"keys":
			_title(v, "Tasten")
			for q in HELP: _row(v, q[1], key(q[0]))
			_label(v, "Zeig mit der Maus auf ein Werkzeug, dann siehst du seine Taste.", 12, SOFT)
		"towns":
			_title(v, "Nachbarstädte")
			var list := range(4); for d in s.doors.keys() + s.treaties.keys(): if d not in list: list.append(d)
			list.sort_custom(func(x, y): return x % 4 * 1000 + x < y % 4 * 1000 + y)
			_label(v, "Jede Straße zum Kartenrand verbindet dich mit einer eigenen Stadt. Ab der fünften bringt jede etwas weniger.", 12, SOFT).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			for d in list:
				if not s.doors.has(d) and not s.treaties.has(d) and s.joined[d % 4]: continue
				_label(v, s.towns[d], 15)
				if s.treaties.has(d):
					if not s.doors.has(d): _label(v, "Der Weg ist unterbrochen.", 13, Color("ffc27a"))
					elif s.treaties[d] == "goods": _label(v, "Bringt %s $ im Jahr" % num(int(s.goods_money() / maxf(s.treaties.keys().filter(func(q): return s.doors.has(q) and s.treaties[q] == "goods").size(), 1))), 13, Color("8fe0ae"))
				if s.doors.has(d): _treaties(v, d, _side)
				elif not s.treaties.has(d): _label(v, "Baue eine Straße zum Kartenrand.", 13, SOFT)
		"laws":
			_title(v, "Gesetze")
			for k in Sim.LAWS:
				var l: Array = Sim.LAWS[k]
				var b := _button(v, "%s, %s $ im Jahr\n%s" % [l[0], signed(s.law_money(k)), l[1]], func(): s.laws[k] = not s.law(k), true); b.set_pressed_no_signal(s.law(k)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 12); b.add_theme_stylebox_override("normal", box(Color(1, 1, 1, .08), 7, 4)); b.add_theme_stylebox_override("pressed", box(Color("d9f0e2"), 7, 4))
		"budget":
			_title(v, "Haushalt im Jahr"); var f := s.forecast(); var sums := {}
			var tell := func():
				var g := s.forecast()
				for k in 4: if sums.has(k): sums[k].text = "%d %%   %s $" % [s.tax[k], num(s.tax_money(k))]
				for k in sums: if k is String and k not in ["total", "hint"]: sums[k].text = "%s $" % num(g[k])
				sums.total.text = "%s $" % signed(g.total); sums.total.add_theme_color_override("font_color", Color("ff9d8f") if g.total < 0 else Color("8fe0ae")); sum_day = -1
				var left: int = s.money * 12 / -g.total if g.total < 0 else 0
				sums.hint.text = "Dein Geld reicht noch %d Monate." % maxi(left, 0) if g.total < 0 else "Geld kommt jeden Monat."
			_label(v, "Steuern", 13, SOFT)
			for k in 4:
				if k == 3 and not s.zone_open(10): continue
				var h := HBoxContainer.new(); v.add_child(h); _label(h, Sim.KIND_NAME[k]).custom_minimum_size.x = 80
				var sl := HSlider.new(); sl.max_value = 20; sl.value = s.tax[k]; sl.custom_minimum_size = Vector2(100, 20); h.add_child(sl); sums[k] = _label(h, "")
				sl.value_changed.connect(func(x): s.tax[k] = int(x); tell.call())
			_label(v, "7 % ist neutral. Darunter wächst die Stadt schneller.", 12, SOFT)
			_label(v, "Ausgaben", 13, SOFT)
			for k in Sim.FUNDS:
				if not f[k] and s.funds[k] == 100: continue
				var h := HBoxContainer.new(); v.add_child(h); _label(h, Sim.FUNDS[k], 13).custom_minimum_size.x = 112
				var sl := HSlider.new(); sl.max_value = 120; sl.step = 10; sl.value = s.funds[k]; sl.custom_minimum_size = Vector2(96, 20); h.add_child(sl); sums[k] = _label(h, "", 13)
				sl.value_changed.connect(func(x): s.funds[k] = int(x); tell.call())
			for q in [["Straßen, Schienen", "roads"], ["Gesetze", "laws"], ["Stromhandel", "trade"], ["Nachbarstädte", "goods"], ["Besucher", "guests"], ["Verwaltung ab 10.000 Einw.", "city"], ["Zinsen", "loans"], ["Ergebnis", "total"]]:
				if f[q[1]] or q[1] == "total": var h := HBoxContainer.new(); v.add_child(h); _label(h, q[0], 14, SOFT).size_flags_horizontal = Control.SIZE_EXPAND_FILL; sums[q[1]] = _label(h, "", 14 if q[1] != "total" else 17)
			sums["hint"] = _label(v, "", 12, SOFT); f["hint"] = ""
			tell.call()
			_label(v, "Kredit: %d %% Zinsen, das sind %s $ im Jahr" % [s.next_interest(), num(s.next_interest() * 100)], 12, SOFT)
			var hl := HBoxContainer.new(); v.add_child(hl)
			_button(hl, "10.000 $ leihen", func():
				if s.borrow(): _side()
				else: toast("Die Bank gibt dir nicht mehr"))
			if s.loans: _button(hl, "Zurückzahlen (%d)" % s.loans.size(), func():
				if s.repay(): _side()
				else: toast("Dafür brauchst du 10.000 $"))
		"stars":
			_title(v, "Meilensteine"); _label(v, "Du hast %d Punkte." % s.points)
			if s.reached < Sim.MILESTONES.size(): _label(v, "Nächster: %s ab %s, bringt %d Punkte" % [Sim.MILESTONES[s.reached][1], num(Sim.MILESTONES[s.reached][0]), Sim.POINTS[s.reached]], 13, SOFT)
			road_box = VBoxContainer.new(); road_box.add_theme_constant_override("separation", 4); v.add_child(road_box); _road_map(road_box, s)
			_label(v, "Mit Punkten freischalten", 15)
			for k in Sim.UNLOCKS:
				var u: Array = Sim.UNLOCKS[k]; var b := _button(v, "%s  %s" % [u[0], "frei" if s.has(k) else "%d Punkt%s" % [u[1], "" if u[1] == 1 else "e"]], func():
					if s.unlock(k): choose(current); toggle("stars", true); refresh()
					elif not s.has(k): toast("Noch nicht genug Punkte"))
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.modulate.a = 1.0 if s.has(k) or s.points >= u[1] else .6
		"marks": _collection(v, s)
		"info": _info(v, s)

## What the city earns by growing, one after the other, with a tick for what is done.
var road_box: VBoxContainer
var _opened := -1 ## how much was open when the tiles were drawn
func _road_map(v: VBoxContainer, s: Sim) -> void:
	for c in v.get_children(): v.remove_child(c); c.queue_free()
	if s.all_unlocked: return
	_label(v, "Kommt mit der Stadt", 15); var next := true
	for q in Sim.STEPS:
		var done: bool = q[2].all(func(k): return s.is_open(k))
		if done: _label(v, "✓ " + q[3], 14, Color("8fe0ae")); continue
		if not next: _label(v, "○ %s, ab %s" % [q[3], num(q[0])], 13, SOFT); continue
		next = false; _label(v, "Als Nächstes: " + q[3], 14).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var todo := [[s.residents() >= q[0], "%s Einwohner (jetzt %s)" % [num(q[0]), num(s.residents())]]]
		if q[1]: todo.append([s.goal_met(q[1]), s.goal_text(q[1])])
		for t in todo:
			var pad := MarginContainer.new(); pad.add_theme_constant_override("margin_left", 14); v.add_child(pad)
			_label(pad, ("✓ " if t[0] else "○ ") + t[1], 13, Color("8fe0ae") if t[0] else Color("ffc27a")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

## The album: what stands, what may be built and how far away the rest is.
func _collection(v: VBoxContainer, s: Sim) -> void:
	_title(v, "Wahrzeichen"); var next := 0
	for n in Marks.PRIZES: if not next and s.mark_prize < n: next = n
	_row(v, "Gesammelt", "%d von %d" % [s.marks.size(), Marks.ALL.size()])
	if next: _wrap(_label(v, "Bei %d gibt es %d Punkte und %s $." % [next, Marks.PRIZES[next][0], num(Marks.PRIZES[next][1])], 12, SOFT))
	var list := Marks.ALL.keys(); var place_ := func(k: String) -> float: # ready to build first, then what is close, last what stands
		if Marks.has(s, k): return 3.0
		var q := Marks.score(s, k); return 0.0 if s.has(k) else 2.0 - minf(1, float(q[0]) / q[1])
	list.sort_custom(func(a, b): return place_.call(a) < place_.call(b) or place_.call(a) == place_.call(b) and Sim.THINGS[a].price < Sim.THINGS[b].price)
	for k in list:
		var th: Dictionary = Sim.THINGS[k]; var up := Marks.has(s, k); var free: bool = s.has(k); var q := Marks.score(s, k)
		var c := PanelContainer.new(); c.add_theme_stylebox_override("panel", box(Color("2c5a48") if up else Color("2a4a5c") if free else Color(1, 1, 1, .06), 7, 8)); v.add_child(c); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 9); c.add_child(h)
		var pic := TextureRect.new(); pic.texture = _close_up("b%d" % th.tile); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; pic.custom_minimum_size = Vector2(64, 64); pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; pic.modulate = Color.WHITE if up or free else Color(.45, .5, .55, .75); h.add_child(pic)
		var w := VBoxContainer.new(); w.add_theme_constant_override("separation", 2); w.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(w)
		_label(w, th.name, 15); _wrap(_label(w, th.note, 12, Color("8fe0ae") if up else SOFT))
		if up: _button(w, "Zeigen", main.jump.bind(s.marks[k]))
		elif free: _button(w, "Bauen, %s $" % num(th.price), build_mark.bind(k))
		else: _wrap(_label(w, "Ziel: " + Marks.ALL[k][2], 12)); _bar(w, "%s / %s" % [num(q[0]), num(q[1])], int(100.0 * q[0] / q[1]))
func _wrap(l: Label) -> void: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
func build_mark(k: String) -> void: open = ""; _side(); wanted = [k, {}]; choose("marks"); wanted = []

## A goal is reached: a card with the picture, it goes away by itself.
var _card: PanelContainer
func _dodge() -> void: # the newspaper is wide: the card makes room for it
	if _card: var x := -80 if open == "paper" else 0; _card.offset_left = x; _card.offset_right = x
func praise(keys: Array) -> void:
	if _card: _card.queue_free()
	if keys.is_empty(): _card = null; return
	var k: String = keys[0]; var th: Dictionary = Sim.THINGS[k]; var sb := glass(12, 14); sb.border_color = Color("ffc531"); sb.set_border_width_all(2)
	_card = PanelContainer.new(); var c := _card; c.add_theme_stylebox_override("panel", sb); hud.add_child(c); c.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); c.grow_horizontal = Control.GROW_DIRECTION_BOTH; c.offset_top = 70; _dodge()
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); c.add_child(h); var pic := TextureRect.new(); pic.texture = _close_up("b%d" % th.tile); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; pic.custom_minimum_size = Vector2(120, 120); h.add_child(pic)
	var w := VBoxContainer.new(); w.custom_minimum_size.x = 270; w.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(w); _label(w, "Ziel geschafft!", 13, Color("ffc531")); _label(w, th.name, 21); _wrap(_label(w, th.note, 13, SOFT))
	if keys.size() > 1: _label(w, "und %d weitere%s Wahrzeichen" % [keys.size() - 1, "s" if keys.size() == 2 else ""], 13, Color("8fe0ae"))
	var r := HBoxContainer.new(); w.add_child(r); _button(r, "Bauen, %s $" % num(th.price), func(): praise([]); build_mark(k)); _button(r, "Album", func(): praise([]); toggle("marks", true)); _button(r, "Später", func(): praise([]))
	c.modulate.a = 0; var t := c.create_tween(); t.tween_property(c, "modulate:a", 1.0, .35); t.tween_interval(16); t.tween_property(c, "modulate:a", 0.0, .6); t.tween_callback(func(): if _card == c: praise([]))

func _roll(v: VBoxContainer) -> void: # long panels scroll instead of leaving the screen
	var m := v.get_parent(); m.remove_child(v); var r := ScrollContainer.new(); r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; m.add_child(r); r.add_child(v); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE; v.custom_minimum_size.x = 440 if open == "paper" else 288 # the bar must not change the line breaks: text and bar would chase each other until the engine runs out of memory
	var now := {"due": false, "frame": -1, "times": 0}; var id := r.get_instance_id() # the panel may be gone when the turn comes
	var fit_ := func():
		now.due = false; var box_: ScrollContainer = instance_from_id(id)
		if not box_ or not box_.is_inside_tree(): return
		var high := minf(box_.get_child(0).get_combined_minimum_size().y, root.size.y - 122 - 58 - 62)
		if absf(box_.custom_minimum_size.y - high) > .5 or side_panel.size.x > side_panel.get_combined_minimum_size().x + 1: box_.custom_minimum_size.y = high; side_panel.reset_size()
	var ask := func(): # at most three times per frame, the rest waits for the next one
		if now.due: return
		if now.frame != Engine.get_process_frames(): now.frame = Engine.get_process_frames(); now.times = 0
		now.due = true; now.times += 1
		if now.times < 4: fit_.call_deferred()
		else: get_tree().process_frame.connect(fit_, CONNECT_ONE_SHOT)
	v.minimum_size_changed.connect(ask); ask.call()
func _title(v: Node, t: String) -> void: v.get_meta("title").text = t
func _bar(v: Node, t: String, n: int) -> void:
	var h := HBoxContainer.new(); v.add_child(h); _label(h, t, 13, SOFT).custom_minimum_size.x = 100; var c := Control.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c)
	c.draw.connect(func(): var y := c.size.y / 2 - 4; c.draw_style_box(box(Color(1, 1, 1, .12), 4, 0), Rect2(0, y, c.size.x, 8)); c.draw_style_box(box(tone(n), 4, 0), Rect2(0, y, maxf(8, c.size.x * n / 100.0), 8)))
static func tone(n: int) -> Color: return Color("5cc98a") if n >= 60 else Color("f0b04f") if n >= 30 else Color("ef6a58")
func _row(v: Node, a: String, b: String) -> void:
	var h := HBoxContainer.new(); v.add_child(h); var l := _label(h, a, 14, SOFT); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _label(h, b)

func _info(v: VBoxContainer, s: Sim) -> void:
	var i: int = main.picked; var k := s.thing_at(i); var t := s.tile[i]; var name_ := "Freies Land"
	if s.over(i): name_ = "Autobahn"
	elif k: name_ = Sim.THINGS[k].name
	elif s.stage[i]: name_ = "%s, Stufe %d" % [Sim.KIND_NAME[s.kind(i)], s.stage[i]]
	elif s.zone[i]: name_ = "Gebiet: %s" % Sim.ZONES[s.zone[i]][0]
	elif s.wet[i]: name_ = "Brücke" if t else "Wasser"
	elif Sim.is_round(t): name_ = "Kreisverkehr"
	elif Sim.is_ramp(t): name_ = "Auffahrt"
	elif Sim.is_tunnel(t): name_ = "Tunnel"
	elif t == Sim.AVENUE: name_ = "Allee"
	elif t == Sim.QUIET: name_ = "Wohnstraße"
	elif t == Sim.MAIN: name_ = "Hauptstraße"
	elif t == Sim.ROAD: name_ = "Straße"
	elif t == Sim.RAIL: name_ = "Schiene"
	elif Sim.is_rail(t): name_ = "Bahnübergang"
	elif Sim.is_rubble(t): name_ = "Schutt"
	elif t == Sim.LINE: name_ = "Stromleitung"
	elif Sim.is_tree(t): name_ = "Bäume"
	_title(v, name_)
	if s.anchor[i] == i and main.art.has(main.home(i)):
		var r := TextureRect.new(); r.texture = thumb(main.home(i)); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size = Vector2(270, 130); v.add_child(r)
	if s.stage[i]: _row(v, "Zustand", ["Bewohnt" if s.kind(i) == 0 else "In Betrieb", "Baustelle", "Steht leer"][s.state[i]]); _row(v, "Einwohner" if s.kind(i) == 0 else "Arbeitsplätze", str(s.crowd(i) * 10 if s.state[i] == Sim.OK else 0))
	if s.stage[i]: _row(v, "Braucht Strom", "%d Einheiten" % (Sim.NEED[s.stage[i]] * s.side(i) ** 2))
	if k and Sim.THINGS[k].has("power"): _row(v, "Leistung", "%d Einheiten" % s.supply(i))
	if k: _label(v, Sim.THINGS[k].note, 13, SOFT)
	if s.water_supply(i): _row(v, "Wasser", "%d Einheiten" % s.water_supply(i))
	if k in ["station", "metro"]: _row(v, "Fahrgäste der Stadt", num(s.riders))
	if s.fires.has(i): _label(v, "Es brennt!", 14, Color("ff9d8f"))
	if s.over(i): _row(v, "Verkehr", str(s.way_traffic[Sim.block(i)])); _row(v, "Darunter", "Schiene" if t == Sim.RAIL else "Straße" if Sim.is_road(t) else "Wasser" if s.wet[i] else "Freies Land")
	elif Sim.is_road(t):
		var full := s.traffic[i]; _row(v, "Verkehr", "%d, %s" % [full, "Stau" if full > Flow.JAM else "dicht" if full > 70 else "fließt"])
		if full > 70: _label(v, s.jam_help(i) + " hilft hier", 13, Color("ffc27a"))
	if s.district[i]: _row(v, "Viertel", s.districts[s.district[i] - 1].name)
	var needs := s.needs(i)
	if needs:
		var low: Array = needs[0]; _label(v, "Das stört hier am meisten:\n%s" % low[2] if low[1] < 60 else "Den Leuten hier geht es gut", 15, tone(low[1]))
		for q in needs: _bar(v, q[0], q[1])
	for q in [["Landwert", s.value]] if needs else [["Landwert", s.value], ["Schmutz", s.dirt], ["Kriminalität", s.crime]]: _row(v, q[0], str(s.coarse(q[1], i)))
	var side_: int = s.door_of.get(i, -1)
	if side_ >= 0 and s.exit_at(i): _label(v, "Weg nach %s" % s.towns[side_], 15); _treaties(v, side_, _side)
	for w in s.why(i).filter(func(q): return not needs or not q.begins_with("Kein Strom") and not q.begins_with("Kein Wasser")): _label(v, "• " + w, 14, Color("ffc27a")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if Marks.ALL.has(k): _button(v, "Zum Sammelalbum", toggle.bind("marks", true))
	elif k or s.stage[i]: _button(v, "Nochmal bauen (P)", pipette.bind(i))
	if k in Sim.EXTENDABLE:
		if s.level[i]: _label(v, "Ausgebaut mit: %s" % Sim.EXTENDABLE[k], 13, Color("8fe0ae"))
		else: _button(v, "%s bauen: +50 %%, %s $" % [Sim.EXTENDABLE[k], num(Sim.THINGS[k].price / 2)], func():
			if s.extend(i): main.more.upgraded(i); _side()
			else: toast("Zu teuer"))

## Fresh news pop up for a while, the rest waits behind the round buttons.
static func is_event(m: Dictionary) -> bool:
	var k: String = m.get("key", "")
	for e in EVENTS: if k == e or k.begins_with(e) and (e in ["gift_"] or k.substr(e.length()).is_valid_int()): return true
	return false
func _when(d: int) -> String: return "%s %d" % [MONTHS[d / 25 % 12], 2000 + d / 300]
func _feed() -> void:
	var f: Array = main.sim.feed; var fresh_ := []
	for m in f:
		if is_same(m, heard): break
		fresh_.append(m)
	if fresh_.is_empty(): return
	heard = f[0]; fresh_.reverse()
	for m in fresh_:
		if m.has("marks") and not founding: praise(m.marks); continue
		var k := "paper" if is_event(m) else "voices"
		bubbles.push_front({"m": m, "left": 14.0})
		if open != k and k == "voices": badges[k].text = str(int(badges[k].text) + 1); badges[k].show()
	if bubbles.size() > 3: bubbles.resize(3)
	_bubbles()
func _answer(m: Dictionary) -> void: # a click on a message leads to its place, or to the tool that helps
	if m.cell >= 0: main.jump(m.cell)
	elif m.get("key", "") == "paper": toggle("paper", true)
	if m.has("marks") or m.get("key", "") == "prize": toggle("marks", true)
	elif m.get("key", "") == "dump": choose("waste")
	elif m.get("key", "") == "carts": show_view("trash")
func _bubbles() -> void:
	for c in feed_box.get_children(): feed_box.remove_child(c); c.queue_free()
	for q in bubbles:
		var m: Dictionary = q.m; var b := _button(feed_box, m.text, func(): bubbles.erase(q); _bubbles(); _answer(m)); b.custom_minimum_size.x = 300; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_stylebox_override("normal", glass(8, 10)); b.add_theme_stylebox_override("hover", box(Color("345363"), 8, 10))
	feed_box.reset_size()

func _guide() -> void:
	var s: Sim = main.sim
	if founding: guide_box.hide(); return
	if guide_off or s.residents() >= 200: guide_box.hide(); guide_off = true; return
	var list := s.guide(); var mark := str(list)
	if mark == guide_mark: guide_box.show(); return
	guide_mark = mark
	for c in guide_box.get_children(): guide_box.remove_child(c); c.queue_free()
	var v := VBoxContainer.new(); guide_box.add_child(v); var h := HBoxContainer.new(); v.add_child(h); var t := _label(h, "Erste Schritte", 16); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _button(h, "Ausblenden", func(): guide_off = true; guide_box.hide())
	var next := true
	for q in list:
		_label(v, ("✓  " if q[1] else "○  ") + q[0], 14, Color("8fe0ae") if q[1] else (Color.WHITE if next else Color("8ba0a7")))
		if not q[1]: next = false
	if next: _label(v, "Jetzt warten: Die ersten ziehen bald ein.", 14)
	guide_box.show(); guide_box.reset_size()

func refresh() -> void:
	var s: Sim = main.sim; var d := s.day; var m := s.month() % 12; var year := 2000 + s.month() / 12; var warn := Color("ffc27a"); var plain := Color("eef3f2")
	if s.broke and not founding: _broke()
	if hud.visible:
		date_label.text = "%s %d" % [MONTHS[m], year]; pop_label.text = num(s.residents()); place.text = s.title; title_label.text = "%s %d · %s · " % [MONTH_NAMES[m], year, s.title]
		var season: Array = SEASONS[(m + 1) / 3 % 4]; season_label.text = season[0]; for q in season_pics: q.texture = sym(season[1])
		power_label.text = "%d / %d" % [s.power_use, s.power_max]; power_label.add_theme_color_override("font_color", warn if s.power_max and s.power_use > s.power_max * .9 else plain)
		water_label.text = "%d / %d" % [s.water_use, s.water_max]; water_label.add_theme_color_override("font_color", warn if main.dry else plain)
		if s.day / 5 != sum_day or s.history.size() != sum_builds: sum_day = s.day / 5; sum_builds = s.history.size(); monthly = int(s.forecast().total / 12.0)
		var cash := "∞ $" if s.rich else "%s $" % num(s.money); var red := s.money < 0 or monthly < 0 and s.money < -monthly * 12
		money_label.text = cash; money_label.add_theme_color_override("font_color", Color("ff9d8f") if red else plain); title_money.text = cash; title_money.add_theme_color_override("font_color", Color("ff9d8f") if red else Color("7fe3a0"))
		month_label.text = signed(monthly); month_label.visible = not s.rich; month_label.add_theme_color_override("font_color", Color("ff9d8f") if monthly < 0 else Color("7fe3a0"))
		rank_button.text = s.rank(); rank_button.tooltip_text = "%d Punkte frei" % s.points + (". Noch %s Einwohner bis: %s" % [num(Sim.MILESTONES[s.reached][0] - s.residents()), Sim.MILESTONES[s.reached][1]] if s.reached < Sim.MILESTONES.size() else "")
	if s.month() != city_month or not s.day or not s.residents():
		city_month = s.month(); var list := s.city_needs(); var low := 100; var word := ""
		for q in list:
			if q[1] < low: low = q[1]; word = q[2]
		var bad := low < 45 and s.residents() > 0; faces.get_parent().get_parent().tooltip_text = "Stimmung %d %%%s" % [s.approval, (": " + word if bad else "") + (". Unzufriedene ziehen weg" if s.approval < 70 else ". Das spricht sich herum" if s.approval > 85 else "")] if s.residents() else "Noch wohnt hier niemand"; var tip := "Bedarf"
		for z in Sim.ZONES: if s.zone_open(z): tip += "\n%s: %s. %s" % [Sim.ZONES[z][0], _wish_word(z), s.wish_note(z)]
		city_button.tooltip_text = tip
		if open == "stars" and is_instance_valid(road_box): _road_map(road_box, s)
		if s.opened.size() != _opened and main.drag_from < 0: # the open group shows its new tiles at once
			_opened = s.opened.size()
			if sub.visible and (GROUPS.has(current) or current in ZONE_KEYS): choose(current)
		worry.text = word if bad else ""; worry.visible = bad; faces.queue_redraw()
	_guide()
	for b in bars: b.queue_redraw()
	if s.feed and not is_same(s.feed[0], heard): _feed()
	var old := bubbles.size(); bubbles = bubbles.filter(func(q): return q.left > 0); if old != bubbles.size(): _bubbles()

func _process(dt: float) -> void:
	wait -= dt; frame.queue_redraw()
	if _map_row < 104: _paint_map(4)
	if toast_left > 0: toast_left -= dt; toast_label.visible = toast_left > 0
	if main.tool == "look": cost.hide()
	if not founding: for q in bubbles: q.left -= dt
	if wait <= 0:
		wait = .4; refresh(); var mark := [main.sim.get_instance_id(), main.sim.day / 5, main.sim.history.size(), main.sim.money]
		if map_box.visible and hud.visible and _map_row >= 104 and mark != _map_mark: var other: bool = _map_mark.is_empty() or mark[0] != _map_mark[0]; _map_mark = mark; _map_row = 0; if other: _paint_map()
		if open == "info" and main.sim.month() != info_month and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): info_month = main.sim.month(); _side()
