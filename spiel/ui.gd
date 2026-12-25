extends CanvasLayer
## Panels, toolbar and readouts, built in code.

const DARK := Color("12232df0")
const MONTHS := ["Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez"]
const TOOLS := [["look", "Ansehen", ""], ["doze", "Abriss", ""], ["move", "Verschieben", ""], ["pick", "Pipette", ""], ["terrain", "Gelände", "i_land"], ["tree", "Bäume", "t4_1"], ["roads", "Straßen", "r3"], ["transit", "Bahn, Bus", "b237"], ["homes", "Wohnen", "b118"], ["shops", "Gewerbe", "b125"], ["work", "Industrie", "b133"], ["energy", "Strom", "b200"], ["waters", "Wasser", "b235"], ["safety", "Sicherheit", "b211"], ["care", "Bildung, Arzt", "b214"], ["green", "Freizeit", "b213"], ["gifts", "Besonderes", "b243"], ["district", "Viertel", "b140"], ["undo", "Zurück", ""], ["redo", "Vor", ""]]
const VERSION := "0.9.0"
const KEYS := {"look": "Esc", "doze": "X", "move": "V", "pick": "P", "terrain": "T", "tree": "B", "roads": "R", "transit": "U", "homes": "H", "shops": "G", "work": "I", "energy": "K", "waters": "N", "safety": "F", "care": "C", "green": "J", "gifts": "O", "district": "Y", "undo": "⌘Z", "redo": "⇧⌘Z"}
const HELP := [["W A S D", "Karte bewegen"], ["Q  E", "Raus und rein zoomen"], ["Shift + Klick", "Ganzen Block füllen"], ["Shift bei Straßen", "Am letzten Ende weiterbauen"], ["Tab", "Nächste Auswahl im Werkzeug"], ["Esc, Rechtsklick", "Werkzeug und Auswahl loslassen"], ["Leertaste", "Pause"], ["1  2  3", "Tempo"], ["Shift + 1 bis 9", "Ansichten"], ["⌘Z  ⇧⌘Z", "Zurück und vor"], ["⌘S", "Speichern"], ["M", "Musik an und aus"], ["F1", "Diese Hilfe"]]
const GROUPS := {
	"terrain": [["raise", "Anheben", {}, "i_raise"], ["lower", "Absenken", {}, "i_lower"], ["level", "Einebnen", {}, "i_level"], ["water", "Wasser", {}, "i_water"], ["dry", "Trockenlegen", {}, "i_dry"]],
	"roads": [["road", "Straße, 10 $", {}, "r3"], ["avenue", "Allee, 40 $", {}, "a3"], ["highway", "Autobahn, 100 $", {}, "hi"], ["ramp", "Auffahrt, 25 $", {}, "hr"], ["grid", "Raster 6 × 6", {"gap": 6}, "i_raster"], ["grid", "Raster 4 × 4", {"gap": 4}, "i_raster"], ["round", "Kreisverkehr, 200 $", {}, "i_kreis"]],
	"tree": [["tree", "Fläche, 3 $", {}, "t4_1"], ["tree", "Reihe", {"row": 1}, "t2_1"], ["tree", "Reihe mit Abstand", {"row": 2}, "t1_1"]],
	"transit": [["rail", "Schiene, 25 $", {}, "s3"], ["station"], ["bus"], ["metro"], ["harbor"], ["airport"]],
	"energy": [["gas"], ["coal"], ["oil"], ["wind"], ["solar"], ["atom"], ["micro"], ["fusion"], ["line", "Leitung, 2 $", {}, "p1"]],
	"waters": [["pump"], ["tower"], ["clean"]],
	"safety": [["police"], ["fire"], ["prison"]],
	"care": [["school"], ["hospital"], ["college"], ["library"], ["museum"]],
	"green": [["park", "Kleiner Park, 20 $", {}], ["park", "Parks in Reihe", {"row": 1}], ["bigpark"], ["zoo"], ["stadium"]],
	"gifts": [["villa"], ["hall"], ["statue"], ["lookout"], ["arc1"], ["arc2"], ["arc3"], ["arc4"]],
}
const NOTES := {"road": "Bringt Strom und Wasser mit", "avenue": "Weniger Schmutz, schöner", "highway": "Schnell, Straßen laufen darunter durch", "ramp": "Zwischen Straße und Autobahn setzen", "rail": "Verbindet Bahnhöfe", "line": "Strom ohne Straße", "raise": "Fläche ziehen, eine Stufe hoch", "lower": "Fläche ziehen, eine Stufe tiefer", "level": "Auf die Höhe vom Startfeld", "water": "Legt See, Fluss oder Kanal an", "dry": "Macht Wasser zu Land", "grid": "Rechteck ziehen, Straßen entstehen", "round": "Auf Kreuzung klicken, weniger Stau"}
const DENSITY := [ ## kind -> density -> what grows there, picture
	[["Dorf: Häuser mit Garten", "b116"], ["Altstadt wie in Berlin oder München", "b321"], ["Skyline: Hochhäuser wie in London", "b339"]],
	[["Dorf: kleine Läden", "b126"], ["Altstadt: Kaufhäuser und Cafés", "b349"], ["Skyline: Bürotürme", "b361"]],
	[["Dorf: Höfe und Werkstätten", "b365"], ["Fabriken und Hallen", "b368"], ["Große Werke", "b190"]],
]
const VIEWS := [["", "Normal"], ["power", "Strom"], ["water", "Wasser"], ["traffic", "Verkehr"], ["dirt", "Schmutz"], ["value", "Landwert"], ["crime", "Kriminalität"], ["fire_cover", "Brandschutz"], ["district", "Viertel"]]
const LEVEL_NOTE := {"easy": "Leicht: hohe Steuern, das Land hilft zweimal, 8 Jahre kaum Katastrophen", "normal": "Mittel: gute Steuern, das Land hilft einmal, 5 Jahre kaum Katastrophen", "hard": "Schwer: Startgeld ist geliehen, wenig Steuern, keine Hilfe"}
var main
var root: Control
var date_label: Label
var pop_label: Label
var power_label: Label
var money_button: Button
var star_button: Button
var city_button: Button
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
var speed_buttons := []
var current := "look"
var open := "" ## what the right panel shows: info, budget, stars, menu
var wait := 0.0
var feed_mark := ""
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

func _ready() -> void:
	var th := Theme.new(); var f := SystemFont.new(); f.font_names = PackedStringArray(["SF Pro Text", "Helvetica Neue", "Arial"]); th.default_font = f; th.default_font_size = 14
	th.set_stylebox("panel", "PanelContainer", box(DARK))
	for q in [["normal", Color(1, 1, 1, .08)], ["hover", Color(1, 1, 1, .18)], ["pressed", Color("d9f0e2")], ["hover_pressed", Color("d9f0e2")], ["disabled", Color(1, 1, 1, .03)]]: th.set_stylebox(q[0], "Button", box(q[1], 7, 7))
	var fo := box(Color.TRANSPARENT, 7, 7); fo.set_border_width_all(2); fo.border_color = Color("8fe0ae"); th.set_stylebox("focus", "Button", fo)
	th.set_color("font_pressed_color", "Button", Color("10301d")); th.set_color("font_hover_pressed_color", "Button", Color("10301d")); th.set_color("font_color", "Label", Color("eef3f2")); th.set_color("font_color", "Button", Color("eef3f2"))
	root = Control.new(); root.theme = th; root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(root)
	_top_bar(); _toolbar(); _bottom()
	side_panel = PanelContainer.new(); _dock(side_panel, Control.PRESET_TOP_RIGHT, Vector2(-14, 58)); side_panel.custom_minimum_size.x = 290; side_panel.hide()
	feed_box = VBoxContainer.new(); _dock(feed_box, Control.PRESET_TOP_RIGHT, Vector2(-14, 58)); feed_box.custom_minimum_size.x = 290
	cost = _label(root, ""); cost.add_theme_stylebox_override("normal", box(Color("0e1b22f5"), 6, 7)); cost.hide(); cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_label = _label(root, ""); toast_label.add_theme_stylebox_override("normal", box(Color("a8322af5"), 8, 10)); toast_label.hide(); toast_label.z_index = 10; toast_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); toast_label.position.y = 64
	guide_box = PanelContainer.new(); _dock(guide_box, Control.PRESET_CENTER_TOP, Vector2(0, 58)); guide_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	choose("look"); set_speed(1); refresh()
	if main.autosave:
		if FileAccess.file_exists(main.AUTO): toggle("menu")
		else: found()

func _dock(c: Control, preset: int, at: Vector2) -> void:
	root.add_child(c); c.set_anchors_preset(preset); c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if at.x < 0 else Control.GROW_DIRECTION_END; c.grow_vertical = Control.GROW_DIRECTION_BEGIN if at.y < 0 else Control.GROW_DIRECTION_END
	c.offset_left = at.x; c.offset_right = at.x; c.offset_top = at.y; c.offset_bottom = at.y

func _label(p: Node, t: String, size := 14, c := Color("eef3f2")) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", c); p.add_child(l); return l
func _button(p: Node, t: String, job: Callable, toggle := false) -> Button:
	var b := Button.new(); b.text = t; b.toggle_mode = toggle; b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(func(): main.sound.play("klick", .6); job.call()); p.add_child(b); return b
func thumb(n: String, square := false) -> Texture2D:
	if n.begins_with("i_"): return load("res://grafik/%s.png" % n)
	var t := AtlasTexture.new(); var r: Array = main.art[n].r; t.atlas = main.atlas; t.region = Rect2(r[0], r[1], r[2], r[3])
	if square: var q := maxf(r[2], r[3]); t.margin = Rect2((q - r[2]) / 2, (q - r[3]) / 2, q - r[2], q - r[3])
	return t
static func num(n: int) -> String:
	var s := str(absi(n)); var o := ""
	while s.length() > 3: o = "." + s.right(3) + o; s = s.left(-3)
	return ("-" if n < 0 else "") + s + o

func _top_bar() -> void:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(DARK, 0, 6)); root.add_child(p); p.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); p.add_child(h)
	_button(h, "Skyline 2000", func(): toggle("menu"))
	for q in [["II", 0], ["1×", 1], ["2×", 2], ["3×", 3]]: speed_buttons.append(_button(h, q[0], set_speed.bind(q[1]), true))
	date_label = _label(h, ""); date_label.custom_minimum_size.x = 76
	var s := Control.new(); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(s)
	power_label = _label(h, ""); water_label = _label(h, ""); pop_label = _label(h, ""); city_button = _button(h, "Stadt", func(): toggle("city")); _button(h, "Gesetze", func(): toggle("laws")); star_button = _button(h, "", func(): toggle("stars")); money_button = _button(h, "", func(): toggle("budget"))

func _toolbar() -> void:
	var p := PanelContainer.new(); _dock(p, Control.PRESET_TOP_LEFT, Vector2(14, 58)); var g := GridContainer.new(); g.columns = 2; p.add_child(g)
	for t in TOOLS:
		var b := _button(g, t[1], choose.bind(t[0]), true); b.custom_minimum_size = Vector2(84, 58 if t[2] else 32); b.add_theme_font_size_override("font_size", 12); b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP; b.expand_icon = true
		if t[2]: b.icon = thumb(t[2])
		tool_buttons[t[0]] = b; b.tooltip_text = "%s, Taste %s" % [t[1], KEYS[t[0]]]
		if t[2]: var l := _label(b, KEYS[t[0]], 10, Color(1, 1, 1, .5)); l.position = Vector2(6, 3); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.toggled.connect(func(on): l.modulate = Color(0, .15, .08) if on else Color.WHITE)
	sub = PanelContainer.new(); _dock(sub, Control.PRESET_TOP_LEFT, Vector2(212, 58)); sub.hide()

func _bottom() -> void:
	var v := PanelContainer.new(); _dock(v, Control.PRESET_BOTTOM_LEFT, Vector2(14, -14)); var h := HBoxContainer.new(); v.add_child(h)
	for q in VIEWS: view_buttons[q[0]] = _button(h, q[1], show_view.bind(q[0]), true)
	view_buttons[""].button_pressed = true
	var r := HBoxContainer.new(); _dock(r, Control.PRESET_BOTTOM_RIGHT, Vector2(-14, -14)); var pr := PanelContainer.new(); r.add_child(pr); var g := HBoxContainer.new(); pr.add_child(g)
	for k in 3:
		var c := Control.new(); c.custom_minimum_size = Vector2(18, 104); c.tooltip_text = "Nachfrage " + Sim.KIND_NAME[k]; g.add_child(c); bars.append(c)
		c.draw.connect(func():
			var d: float = main.sim.demand[k] / 2000.0; c.draw_rect(Rect2(0, 44, 18, 1), Color(1, 1, 1, .4)); c.draw_rect(Rect2(2, 44 - maxf(d, 0) * 42, 14, absf(d) * 42), main.ZONE_COLOR[k]); c.draw_string(root.theme.default_font, Vector2(4, 102), ["W", "G", "I"][k], HORIZONTAL_ALIGNMENT_LEFT, -1, 13))
	var pm := PanelContainer.new(); r.add_child(pm); mini_map = TextureRect.new(); mini_map.custom_minimum_size = Vector2(208, 104); mini_map.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pm.add_child(mini_map)
	mini_map.gui_input.connect(func(e):
		if e is InputEventMouse and e.button_mask & 1: main.cam.position = Vector2((e.position.x / 208 - .5) * 128 * Sim.N, e.position.y / 104 * 64 * Sim.N - 190); main.move(Vector2.ZERO))
	frame = Control.new(); frame.mouse_filter = Control.MOUSE_FILTER_IGNORE; frame.clip_contents = true; mini_map.add_child(frame); frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.draw.connect(func(): var q: Rect2 = main.seen(); frame.draw_rect(Rect2((q.position.x / (128.0 * Sim.N) + .5) * 208, (q.position.y + 190) / (64.0 * Sim.N) * 104, q.size.x / (128.0 * Sim.N) * 208, q.size.y / (64.0 * Sim.N) * 104), Color.WHITE, false, 1.5))

# --- new city -----------------------------------------------------------

var founding: Control
var new_map := {"kind": "river", "seed": 1, "hills": .5, "water": .5, "trees": .5, "level": "easy", "size": 128}
var draft := {}
var _old_speed := 1

func found() -> void:
	if founding: return
	open = ""; _side(); _old_speed = main.speed; set_speed(0); new_map.seed = randi() % 1000000
	founding = ColorRect.new(); founding.color = Color(.02, .07, .1, .55); root.add_child(founding); founding.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT) # also keeps clicks away from the map
	var mid := CenterContainer.new(); founding.add_child(mid); mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var card := PanelContainer.new(); card.add_theme_stylebox_override("panel", box(DARK, 14, 18)); mid.add_child(card)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); card.add_child(h)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); v.custom_minimum_size.x = 270; h.add_child(v); _label(v, "Neue Stadt", 20)
	var group := ButtonGroup.new()
	for k in MapMaker.KINDS:
		var b := _button(v, "%s\n%s" % MapMaker.KINDS[k], func(): new_map.kind = k; _preview(), true); b.button_group = group; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 13); b.set_pressed_no_signal(k == new_map.kind)
	for q in [["hills", "Berge"], ["water", "Wasser"], ["trees", "Bäume"]]:
		var r := HBoxContainer.new(); v.add_child(r); _label(r, q[1]).custom_minimum_size.x = 70
		var sl := HSlider.new(); sl.max_value = 1; sl.step = .1; sl.value = new_map[q[0]]; sl.custom_minimum_size = Vector2(190, 22); r.add_child(sl); sl.value_changed.connect(func(x): new_map[q[0]] = x; _preview())
	var sizes := HBoxContainer.new(); v.add_child(sizes); _label(sizes, "Größe").custom_minimum_size.x = 70; var one := ButtonGroup.new()
	for q in [[128, "Klassisch"], [256, "Groß, 4×"]]: var b := _button(sizes, q[1], func(): new_map.size = q[0]; _preview(), true); b.button_group = one; b.set_pressed_no_signal(q[0] == new_map.size)
	var w := VBoxContainer.new(); w.add_theme_constant_override("separation", 10); h.add_child(w)
	var pic := TextureRect.new(); pic.custom_minimum_size = Vector2(560, 320); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; w.add_child(pic); founding.set_meta("pic", pic)
	var r1 := HBoxContainer.new(); w.add_child(r1); _button(r1, "Andere Karte würfeln", func(): new_map.seed = randi() % 1000000; _preview())
	var gap := Control.new(); gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r1.add_child(gap); var hard := ButtonGroup.new()
	var rules := Label.new(); rules.text = LEVEL_NOTE[new_map.level]
	for k in Sim.LEVELS: var b := _button(r1, "%s, %s $" % [Sim.LEVELS[k][0], num(Sim.LEVELS[k][1])], func(): new_map.level = k; rules.text = LEVEL_NOTE[k], true); b.button_group = hard; b.set_pressed_no_signal(k == new_map.level)
	w.add_child(rules)
	_label(w, "Das Gelände kannst du kostenlos umformen, bis du das erste Mal baust.", 13, Color("a8bcc2"))
	var r2 := HBoxContainer.new(); r2.alignment = BoxContainer.ALIGNMENT_END; w.add_child(r2)
	var played: bool = main.sim.history.size() + main.sim.residents() > 0
	_button(r2, "Abbrechen", close_founding)
	var go := _button(r2, "Neu gründen, jetzige Stadt aufgeben" if played else "Stadt gründen", func(): main.new_city(new_map.level, draft); close_founding(); guide_off = false; guide_mark = ""; choose("look"); show_view(""); set_speed(1))
	go.add_theme_stylebox_override("normal", box(Color("2f9e5b"), 7, 9)); go.add_theme_stylebox_override("hover", box(Color("38b86b"), 7, 9)); _preview()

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

func close_founding() -> void:
	if not founding: return
	founding.queue_free(); founding = null; draft = {}; set_speed(_old_speed)

func _preview() -> void:
	draft = MapMaker.make(new_map.kind, new_map.seed, new_map.hills, new_map.water, new_map.trees, new_map.size); founding.get_meta("pic").texture = ImageTexture.create_from_image(relief(draft))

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
		elif z: c = main.ZONE_COLOR[Sim.kind_of(z)]; c = c if s.anchor[i] >= 0 else c.darkened(.35)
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
	main.speed = n
	for k in 4: speed_buttons[k].set_pressed_no_signal(k == n)
func show_view(v: String) -> void:
	main.set_view(v)
	for k in view_buttons: view_buttons[k].set_pressed_no_signal(k == v)

func choose(t: String) -> void:
	if t == "undo" or t == "redo":
		if main.sim.call(t): main.sound.play("zurueck")
		else: toast("Nichts zum Zurücknehmen" if t == "undo" else "Nichts zum Wiederholen")
		tool_buttons[t].set_pressed_no_signal(false); return
	if Sim.UNLOCKS.has(t) and not main.sim.has(t): toast("%s: erst mit Punkten freischalten" % Sim.UNLOCKS[t][0]); toggle("stars", true); t = "look"
	current = t; cost.hide()
	for k in tool_buttons: tool_buttons[k].set_pressed_no_signal(k == t)
	for c in sub.get_children(): sub.remove_child(c); c.queue_free()
	var v := VBoxContainer.new(); sub.add_child(v); sub.size = Vector2.ZERO; sub.visible = t in ["homes", "shops", "work", "district"] or GROUPS.has(t)
	match t:
		"homes", "shops", "work":
			var k := ["homes", "shops", "work"].find(t); var list := []
			for g in 3: list.append(["zone", "%s, %d $ je Feld\n%s" % [Sim.GRADES[g].capitalize(), Sim.ZONE_PRICE[g], DENSITY[k][g][0]], {"zone": Sim.zone_for(k, g)}, DENSITY[k][g][1]])
			_choices(v, list)
		"district": _districts(v); show_view("district")
		_:
			if GROUPS.has(t): _choices(v, GROUPS[t])
			else: main.set_tool(t)
	if t in ["homes", "shops", "work", "tree", "green", "district"]: _label(v, "Shift + Klick füllt den ganzen Block", 12, Color("a8bcc2"))
	elif t in ["roads", "transit"]: _label(v, "Shift + Klick baut am letzten Ende weiter", 12, Color("a8bcc2"))
	sub.reset_size.call_deferred()
	if t != "district" and main.view == "district": show_view("")

func let_go() -> void: # tool, selection and side panel
	choose("look"); main.select(-1)
	if open: open = ""; _side()
func tool_key(k: String) -> void:
	for t in KEYS:
		if KEYS[t] == k: choose(t); main.sound.play("klick", .6)
func next_choice(way: int) -> void: # the next button in the list beside the toolbar
	var list := []
	for b in sub.find_children("*", "Button", true, false):
		if b.button_group and b.modulate.a == 1.0: list.append(b)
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
	elif t == Sim.AVENUE: id = "avenue"
	elif t == Sim.RAIL: id = "rail"
	elif Sim.is_road(t): id = "road"
	elif t == Sim.LINE: id = "line"
	elif Sim.is_tree(t): id = "tree"
	if not id: toast("Hier steht nichts zum Kopieren"); return
	if not s.has(id): toast("Noch nicht freigeschaltet"); return
	var group: String = ["homes", "shops", "work"][s.kind(i)] if id == "zone" else ""
	for g in GROUPS:
		for q in GROUPS[g]:
			if q[0] == id and not group: group = g
	wanted = [id, o_]; choose(group); wanted = []; main.sound.play("klick", .6)
	if id == "zone": toast("%s, %s" % [Sim.KIND_NAME[s.kind(i)], Sim.GRADES[Sim.grade_of(s.zone[i])]], true)
	else: toast(Sim.THINGS[id].name if Sim.THINGS.has(id) else {"road": "Straße", "avenue": "Allee", "rail": "Schiene", "line": "Stromleitung", "tree": "Bäume", "highway": "Autobahn", "ramp": "Auffahrt", "round": "Kreisverkehr"}[id], true)
var wanted := [] ## tool and options the pipette asks for

var used := {} ## what was chosen last in each group
func _choices(v: VBoxContainer, list: Array) -> void:
	var group := ButtonGroup.new(); var picked := false; var first: int = used.get(current, 0)
	if first and not main.sim.has(list[first][0]): first = 0
	for n in list.size():
		var q: Array = list[n]; var id: String = q[0]; var ok: bool = main.sim.has(id); var o: Dictionary = q[2] if q.size() > 2 else {}
		var text: String = q[1] if q.size() > 1 else "%s, %s $" % [Sim.THINGS[id].name, num(Sim.THINGS[id].price)]; var note: String = NOTES.get(id, "")
		if Sim.THINGS.has(id):
			var th: Dictionary = Sim.THINGS[id]; note = th.note
			if th.has("gift"):
				text = th.name if not th.price else text
				if not ok: note = "Ab %s Einwohnern" % num(th.gift)
				elif not th.price and main.sim.built.has(id): note = "Steht schon in der Stadt"
			if th.has("power"): note += "\nStrom für %s kleine Häuser" % num(th.power)
			if th.has("upkeep"): note += ", %d $ im Jahr" % th.upkeep
		var th_power: bool = Sim.THINGS.has(id) and Sim.THINGS[id].has("power")
		if not ok and Sim.UNLOCKS.has(id): note = "Gesperrt: %d Punkt%s" % [Sim.UNLOCKS[id][1], "" if Sim.UNLOCKS[id][1] == 1 else "e"]
		var pic: String = q[3] if q.size() > 3 else ("b%d" % Sim.THINGS[id].tile if Sim.THINGS.has(id) else "")
		var b := _button(v, text + ("\n" + note if note else ""), func():
			if main.sim.has(id): used[current] = n; main.set_tool(id, o)
			elif Sim.UNLOCKS.has(id): toast("Erst mit Punkten freischalten"); toggle("stars", true); choose(current)
			else: toast(note); choose(current), true)
		b.button_group = group; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 13); b.modulate.a = 1.0 if ok else .6
		if pic: b.icon = thumb(pic, true); b.expand_icon = true; b.add_theme_constant_override("icon_max_width", 46); b.custom_minimum_size = Vector2(400 if note.length() > 34 and not th_power else 270, 50)
		if ok and not picked and (n >= first if not wanted else id == wanted[0] and o == wanted[1]): picked = true; b.button_pressed = true; main.set_tool(id, o); used[current] = n
	if not picked: main.set_tool("look")

func _districts(v: VBoxContainer) -> void:
	var group := ButtonGroup.new()
	for n in main.sim.districts.size():
		var d: Dictionary = main.sim.districts[n]; var h := HBoxContainer.new(); v.add_child(h)
		var b := _button(h, "Malen", func(): main.set_tool("district", {"id": n + 1}), true); b.button_group = group; b.add_theme_color_override("font_color", main.DISTRICT_COLOR[n])
		var e := LineEdit.new(); e.text = d.name; e.custom_minimum_size.x = 120; e.text_changed.connect(func(t): d.name = t); e.text_submitted.connect(func(_t): e.release_focus()); h.add_child(e)
		var q := _button(h, "Niedrig bauen", func(): d.quiet = not d.quiet, true); q.set_pressed_no_signal(d.quiet); q.tooltip_text = "Keine Hochhäuser in diesem Viertel"
		var r := _button(h, "Halbe Steuern", func(): d.relief = not d.relief, true); r.set_pressed_no_signal(d.relief); r.tooltip_text = "Wächst schneller, bringt weniger Geld"
		if n == 0: b.button_pressed = true; main.set_tool("district", {"id": 1})
	_button(v, "Viertel löschen", func(): main.set_tool("district", {"id": 0}), true).button_group = group

func show_cost(p: Vector2, plan: Dictionary) -> void:
	cost.visible = not plan.is_empty()
	if not plan: return
	cost.text = plan.msg if plan.msg else ("Kostenlos bis zum ersten Bau" if plan.has("free") else plan.hint if plan.has("hint") else "%d × %d Blöcke, %s $" % [plan.grid.x, plan.grid.y, num(plan.cost)] if plan.has("grid") else "%d Stück, %s $" % [plan.cells.size(), num(plan.cost)] if plan.has("row") else "%s $" % num(plan.cost) if plan.cost else "%d Felder" % plan.cells.size()); cost.add_theme_color_override("font_color", Color("ff9d8f") if plan.msg else Color.WHITE)
	if plan.get("block") and not plan.msg: cost.text = "Ganzer Block, " + cost.text
	if plan.has("smooth") and not plan.msg: cost.text = "Hang glätten, " + cost.text
	if plan.get("mood"):
		var n: int = plan.mood.filter(func(q): return q[1]).size()
		cost.text += "\n%d Häuser %s" % [n, "freuen sich" if Sim.MOOD[plan.mood_of][1] > 0 else "ärgern sich"] if n else "\nHaben das hier schon"
	cost.size = Vector2.ZERO; cost.position = p + Vector2(18, 18)

func toast(t: String, good := false) -> void: toast_label.add_theme_stylebox_override("normal", box(Color("24704af5") if good else Color("a8322af5"), 8, 10)); toast_label.text = t; toast_label.size = Vector2.ZERO; toast_label.position = Vector2((root.size.x - toast_label.get_minimum_size().x) / 2, 64); toast_label.show(); toast_left = 3.0
func save_city() -> void: toast("Gespeichert" if main.sim.save(main.SAVE) else "Speichern hat nicht geklappt")

func toggle(what: String, force := false) -> void:
	open = "" if open == what and not force else what; _side()
	if main.picked >= 0: main.picked = -1; main.top.queue_redraw()

func show_info(i: int) -> void:
	open = "info" if i >= 0 else ("" if open == "info" else open); _side()

func _side() -> void:
	for c in side_panel.get_children(): side_panel.remove_child(c); c.queue_free()
	side_panel.visible = open != ""; feed_box.visible = open == ""
	if not open: return
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); side_panel.add_child(v); side_panel.reset_size.call_deferred(); var s: Sim = main.sim
	match open:
		"menu":
			_title(v, "Version %s" % VERSION); _button(v, "Speichern", save_city)
			_button(v, "Laden", func():
				if FileAccess.file_exists(main.SAVE) and s.restore(main.SAVE): main.sound.forget(); main.redraw_all(); choose("look"); toggle("menu"); toast("Geladen")
				else: toast("Kein Spielstand gefunden"))
			if FileAccess.file_exists(main.AUTO): _button(v, "Weiterspielen, wo du warst", func():
				if s.restore(main.AUTO): main.sound.forget(); main.saved_year = s.month() / 12; main.redraw_all(); choose("look"); toggle("menu"); toast("Weiter geht's"))
			_button(v, "Neue Stadt …", found)
			var c := _button(v, "Zufällige Katastrophen: %s" % ("an" if s.disasters else "aus"), func(): s.disasters = not s.disasters; _side())
			c.tooltip_text = "Brände, Stürme, Erdbeben, Hochwasser"
			_label(v, "Katastrophe auslösen", 13, Color("a8bcc2")); var g := GridContainer.new(); g.columns = 3; v.add_child(g)
			for k in Sim.DISASTERS: _button(g, Sim.DISASTERS[k], func(): s.strike(k); toggle("menu"))
			_label(v, "Ton", 13, Color("a8bcc2")); var so: Sound = main.sound
			for b in Sound.NAMES:
				var r := HBoxContainer.new(); v.add_child(r); _label(r, Sound.NAMES[b]).custom_minimum_size.x = 100
				var sl := HSlider.new(); sl.max_value = 1; sl.step = .05; sl.value = so.volume[b]; sl.custom_minimum_size = Vector2(150, 20); r.add_child(sl); sl.value_changed.connect(func(x): so.set_volume(b, x))
			var hs := HBoxContainer.new(); v.add_child(hs)
			if so.has_classic(): _button(hs, "Klang: %s" % ("Nostalgie" if so.classic else "Modern"), func(): so.set_classic(not so.classic); _side()).tooltip_text = "Schaltet auf die alten Töne von deinem Mac um"
			_button(hs, "Nächstes Lied", func(): so.skip())
			_button(v, "Tasten zeigen (F1)", func(): toggle("keys")); _button(v, "Erste Schritte zeigen", func(): guide_off = false; guide_mark = "-"; toggle("menu"))
		"city":
			_title(v, "Stadt"); _row(v, "Zufriedenheit", "%d %%" % s.approval)
			for q in s.city_needs(): _bar(v, q[0], q[1])
			_row(v, "Einwohner", num(s.residents())); _row(v, "Arbeitsplätze", num((s.units[1] + s.units[2]) * 10)); _row(v, "Leere Wohnungen", num(s.empty_homes * 10))
			if s.riders: _row(v, "Fahrgäste im Monat", num(s.riders))
			if s.ages.size() == 18 and s.residents() > 0:
				_label(v, "Lebensläufe", 15); var py := Control.new(); py.custom_minimum_size = Vector2(270, 130); v.add_child(py); py.tooltip_text = "Wer als Kind lernt, arbeitet später besser.\nZwei Lebensjahre dauern ein Spieljahr."
				py.draw.connect(func():
					var most := 1.0
					for n in 18: most = maxf(most, s.ages[n])
					for n in 18: py.draw_rect(Rect2(44, 122 - n * 7, 222 * s.ages[n] / most, 6), Color("e08a4f").lerp(Color("5cc98a"), clampf((s.wits[n] - 60) / 60, 0, 1)))
					for n in [0, 4, 13]: py.draw_string(root.theme.default_font, Vector2(0, 129 - n * 7), ["Kinder", "", "", "", "ab 20"][n] if n < 5 else "ab 65", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("a8bcc2")))
				_label(v, "Grün: gut gebildet. Orange: wenig Schule.", 12, Color("a8bcc2"))
				_row(v, "Kinder, Rentner", "%d %%, %d %%" % [roundi(s.share(0, 3) * 100), roundi(s.share(13, 17) * 100)]); _row(v, "Lebenserwartung", "%d Jahre" % s.lifespan)
			var pair := HBoxContainer.new(); v.add_child(pair); _button(pair, "Nachbarstädte", func(): toggle("towns"))
			_button(pair, "Auto-Abriss: %s" % ("an" if s.tidy else "aus"), func(): s.tidy = not s.tidy; _side()).tooltip_text = "Räumt Ruinen nach einem halben Jahr und Schutt weg, kostenlos"
			if s.wrecks and s.repair_cost(): _button(v, "Zerstörte Straßen reparieren, %s $" % num(s.repair_cost()), func():
				if s.repair(): _side(); toast("Repariert")
				else: toast("Zu teuer"))
		"keys":
			_title(v, "Tasten")
			for q in HELP: _row(v, q[1], q[0])
			_label(v, "Die Taste für jedes Werkzeug steht auf seinem Knopf.", 12, Color("a8bcc2"))
		"towns":
			_title(v, "Nachbarstädte")
			for d in 4:
				_label(v, s.towns[d], 15)
				if s.treaties.has(d):
					if not s.joined[d]: _label(v, "Der Weg ist unterbrochen.", 13, Color("ffc27a"))
					elif s.treaties[d] == "goods": _label(v, "Bringt %s $ im Jahr" % num(s.goods_money() / maxi(s.deals("goods"), 1)), 13, Color("8fe0ae"))
				if s.joined[d]: _treaties(v, d, _side)
				elif not s.treaties.has(d): _label(v, "Baue eine Straße zum Kartenrand.", 13, Color("a8bcc2"))
		"laws":
			_title(v, "Gesetze")
			for k in Sim.LAWS:
				var l: Array = Sim.LAWS[k]
				var b := _button(v, "%s, %s $ im Jahr\n%s" % [l[0], signed(s.law_money(k)), l[1]], func(): s.laws[k] = not s.law(k), true); b.set_pressed_no_signal(s.law(k)); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 12); b.add_theme_stylebox_override("normal", box(Color(1, 1, 1, .08), 7, 4)); b.add_theme_stylebox_override("pressed", box(Color("d9f0e2"), 7, 4))
		"budget":
			_title(v, "Haushalt im Jahr"); var f := s.forecast(); var sums := {}
			var tell := func():
				var g := s.forecast()
				for k in 3: sums[k].text = "%d %%   %s $" % [s.tax[k], num(s.tax_money(k))]
				for k in sums: if k is String and k not in ["total", "hint"]: sums[k].text = "%s $" % num(g[k])
				sums.total.text = "%s $" % signed(g.total); sums.total.add_theme_color_override("font_color", Color("ff9d8f") if g.total < 0 else Color("8fe0ae")); sum_day = -1
				var left: int = s.money * 12 / -g.total if g.total < 0 else 0
				sums.hint.text = "Dein Geld reicht noch %d Monate." % maxi(left, 0) if g.total < 0 else "Geld kommt jeden Monat."
			_label(v, "Steuern", 13, Color("a8bcc2"))
			for k in 3:
				var h := HBoxContainer.new(); v.add_child(h); _label(h, Sim.KIND_NAME[k]).custom_minimum_size.x = 80
				var sl := HSlider.new(); sl.max_value = 20; sl.value = s.tax[k]; sl.custom_minimum_size = Vector2(100, 20); h.add_child(sl); sums[k] = _label(h, "")
				sl.value_changed.connect(func(x): s.tax[k] = int(x); tell.call())
			_label(v, "7 % ist neutral. Darunter wächst die Stadt schneller.", 12, Color("a8bcc2"))
			_label(v, "Ausgaben", 13, Color("a8bcc2"))
			for k in Sim.FUNDS:
				if not f[k] and s.funds[k] == 100: continue
				var h := HBoxContainer.new(); v.add_child(h); _label(h, Sim.FUNDS[k], 13).custom_minimum_size.x = 112
				var sl := HSlider.new(); sl.max_value = 120; sl.step = 10; sl.value = s.funds[k]; sl.custom_minimum_size = Vector2(96, 20); h.add_child(sl); sums[k] = _label(h, "", 13)
				sl.value_changed.connect(func(x): s.funds[k] = int(x); tell.call())
			for q in [["Straßen, Schienen", "roads"], ["Gesetze", "laws"], ["Stromhandel", "trade"], ["Nachbarstädte", "goods"], ["Zinsen", "loans"], ["Ergebnis", "total"]]:
				if f[q[1]] or q[1] == "total": var h := HBoxContainer.new(); v.add_child(h); _label(h, q[0], 14, Color("a8bcc2")).size_flags_horizontal = Control.SIZE_EXPAND_FILL; sums[q[1]] = _label(h, "", 14 if q[1] != "total" else 17)
			sums["hint"] = _label(v, "", 12, Color("a8bcc2")); f["hint"] = ""
			tell.call()
			_label(v, "Kredit: %d %% Zinsen, das sind %s $ im Jahr" % [s.next_interest(), num(s.next_interest() * 100)], 12, Color("a8bcc2"))
			var hl := HBoxContainer.new(); v.add_child(hl)
			_button(hl, "10.000 $ leihen", func():
				if s.borrow(): _side()
				else: toast("Die Bank gibt dir nicht mehr"))
			if s.loans: _button(hl, "Zurückzahlen (%d)" % s.loans.size(), func():
				if s.repay(): _side()
				else: toast("Dafür brauchst du 10.000 $"))
		"stars":
			_title(v, "Meilensteine"); _label(v, "Du hast %d Punkte." % s.points)
			if s.reached < Sim.MILESTONES.size(): _label(v, "Nächster: %s ab %s Einwohnern" % [Sim.MILESTONES[s.reached][1], num(Sim.MILESTONES[s.reached][0])], 13, Color("a8bcc2"))
			for k in Sim.UNLOCKS:
				var u: Array = Sim.UNLOCKS[k]; var b := _button(v, "%s  %s" % [u[0], "frei" if s.has(k) else "%d Punkt%s" % [u[1], "" if u[1] == 1 else "e"]], func():
					if s.unlock(k): choose(current); toggle("stars", true); refresh()
					elif not s.has(k): toast("Noch nicht genug Punkte"))
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.modulate.a = 1.0 if s.has(k) or s.points >= u[1] else .6
		"info": _info(v, s)

func _title(v: Node, t: String) -> void:
	var h := HBoxContainer.new(); v.add_child(h); _label(h, t, 17).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b := _button(h, "×", func(): if open == "info": main.select(-1) else: toggle(open)); b.custom_minimum_size = Vector2(30, 0); b.tooltip_text = "Schließen, Esc"
func _bar(v: Node, t: String, n: int) -> void:
	var h := HBoxContainer.new(); v.add_child(h); _label(h, t, 13, Color("a8bcc2")).custom_minimum_size.x = 100; var c := Control.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(c)
	c.draw.connect(func(): var y := c.size.y / 2 - 4; c.draw_style_box(box(Color(1, 1, 1, .12), 4, 0), Rect2(0, y, c.size.x, 8)); c.draw_style_box(box(tone(n), 4, 0), Rect2(0, y, maxf(8, c.size.x * n / 100.0), 8)))
static func tone(n: int) -> Color: return Color("5cc98a") if n >= 60 else Color("f0b04f") if n >= 30 else Color("ef6a58")
func _row(v: Node, a: String, b: String) -> void:
	var h := HBoxContainer.new(); v.add_child(h); var l := _label(h, a, 14, Color("a8bcc2")); l.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _label(h, b)

func _info(v: VBoxContainer, s: Sim) -> void:
	var i: int = main.picked; var k := s.thing_at(i); var t := s.tile[i]; var name_ := "Freies Land"
	if s.over(i): name_ = "Autobahn"
	elif k: name_ = Sim.THINGS[k].name
	elif s.stage[i]: name_ = "%s, Stufe %d" % [Sim.KIND_NAME[s.kind(i)], s.stage[i]]
	elif s.zone[i]: name_ = "Zone %s, %s" % [Sim.KIND_NAME[s.kind(i)], Sim.GRADES[Sim.grade_of(s.zone[i])]]
	elif s.wet[i]: name_ = "Brücke" if t else "Wasser"
	elif Sim.is_round(t): name_ = "Kreisverkehr"
	elif Sim.is_ramp(t): name_ = "Auffahrt"
	elif t == Sim.AVENUE: name_ = "Allee"
	elif t == Sim.ROAD: name_ = "Straße"
	elif t == Sim.RAIL: name_ = "Schiene"
	elif Sim.is_rail(t): name_ = "Bahnübergang"
	elif Sim.is_rubble(t): name_ = "Schutt"
	elif t == Sim.LINE: name_ = "Stromleitung"
	elif Sim.is_tree(t): name_ = "Bäume"
	_title(v, name_)
	if s.anchor[i] == i and main.art.has(("u%d" if s.level[i] else "b%d") % t):
		var r := TextureRect.new(); r.texture = thumb(("u%d" if s.level[i] else "b%d") % t); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size = Vector2(270, 130); v.add_child(r)
	if s.stage[i]: _row(v, "Zustand", ["Bewohnt" if s.kind(i) == 0 else "In Betrieb", "Baustelle", "Steht leer"][s.state[i]]); _row(v, "Einwohner" if s.kind(i) == 0 else "Arbeitsplätze", str(s.crowd(i) * 10 if s.state[i] == Sim.OK else 0))
	if s.stage[i]: _row(v, "Braucht Strom", "%d Einheiten" % (Sim.NEED[s.stage[i]] * s.side(i) ** 2))
	if k and Sim.THINGS[k].has("power"): _row(v, "Leistung", "%d Einheiten" % s.supply(i))
	if k: _label(v, Sim.THINGS[k].note, 13, Color("a8bcc2"))
	if s.water_supply(i): _row(v, "Wasser", "%d Einheiten" % s.water_supply(i))
	if k in ["station", "metro"]: _row(v, "Fahrgäste der Stadt", num(s.riders))
	if s.fires.has(i): _label(v, "Es brennt!", 14, Color("ff9d8f"))
	if s.over(i): _row(v, "Verkehr", str(s.way_traffic[Sim.block(i)])); _row(v, "Darunter", "Schiene" if t == Sim.RAIL else "Straße" if Sim.is_road(t) else "Wasser" if s.wet[i] else "Freies Land")
	elif Sim.is_road(t): _row(v, "Verkehr", str(s.traffic[i]))
	if s.district[i]: _row(v, "Viertel", s.districts[s.district[i] - 1].name)
	var needs := s.needs(i)
	if needs:
		var low: Array = needs[0]; _label(v, "Das stört hier am meisten:\n%s" % low[2] if low[1] < 60 else "Den Leuten hier geht es gut", 15, tone(low[1]))
		for q in needs: _bar(v, q[0], q[1])
	for q in [["Landwert", s.value]] if needs else [["Landwert", s.value], ["Schmutz", s.dirt], ["Kriminalität", s.crime]]: _row(v, q[0], str(s.coarse(q[1], i)))
	var side_ := Sim.border(i)
	if side_ >= 0 and s.exit_at(i): _label(v, "Weg nach %s" % s.towns[side_], 15); _treaties(v, side_, _side)
	for w in s.why(i).filter(func(q): return not needs or not q.begins_with("Kein Strom") and not q.begins_with("Kein Wasser")): _label(v, "• " + w, 14, Color("ffc27a")).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if k or s.stage[i]: _button(v, "Nochmal bauen (P)", pipette.bind(i))
	if k in Sim.EXTENDABLE:
		if s.level[i]: _label(v, "Ausgebaut: 50 % mehr Leistung", 13, Color("8fe0ae"))
		else: _button(v, "Ausbauen: +50 %% für %s $" % num(Sim.THINGS[k].price / 2), func():
			if s.extend(i): _side()
			else: toast("Zu teuer"))

func _feed() -> void:
	for c in feed_box.get_children(): feed_box.remove_child(c); c.queue_free()
	for m in main.sim.feed.slice(0, 3):
		if main.sim.day - m.day > 25 * 8: continue
		var b := _button(feed_box, m.text, func(): if m.cell >= 0: main.jump(m.cell)); b.custom_minimum_size.x = 290; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_stylebox_override("normal", box(DARK, 8, 10))

func _guide() -> void:
	var s: Sim = main.sim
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
	var s: Sim = main.sim; var d := s.day
	date_label.text = "%s %d" % [MONTHS[s.month() % 12], 2000 + s.month() / 12]; pop_label.text = "%s Einwohner" % num(s.residents())
	power_label.text = "Strom %d / %d" % [s.power_use, s.power_max]; power_label.add_theme_color_override("font_color", Color("ffc27a") if s.power_max and s.power_use > s.power_max * .9 else Color("eef3f2"))
	if s.day / 5 != sum_day or s.history.size() != sum_builds: sum_day = s.day / 5; sum_builds = s.history.size(); monthly = int(s.forecast().total / 12.0)
	money_button.text = "%s $  %s im Monat" % [num(s.money), signed(monthly)]; money_button.add_theme_color_override("font_color", Color("ff9d8f") if s.money < 0 or monthly < 0 and s.money < -monthly * 12 else Color("eef3f2"))
	if s.broke and not founding: _broke()
	star_button.text = "%d Punkte" % s.points
	water_label.text = "Wasser %d / %d" % [s.water_use, s.water_max]; water_label.add_theme_color_override("font_color", Color("ffc27a") if main.dry else Color("eef3f2"))
	if s.month() != city_month or not s.day or not s.residents():
		city_month = s.month(); var list := s.city_needs(); var low := 100; var word := ""
		for q in list:
			if q[1] < low: low = q[1]; word = q[2]
		city_button.text = "Stadt" if not list or not s.residents() else "Stadt %d %%%s" % [s.approval, ": " + word if low < 45 else ""]; city_button.add_theme_color_override("font_color", tone(low).lightened(.25) if low < 45 and s.residents() else Color("eef3f2"))
	_guide()
	for b in bars: b.queue_redraw()
	var mark := "%d %s %d" % [s.feed.size(), s.feed[0].text if s.feed else "", d / 200]
	if mark != feed_mark: feed_mark = mark; _feed()

func _process(dt: float) -> void:
	wait -= dt; frame.queue_redraw()
	if _map_row < 104: _paint_map(4)
	if toast_left > 0: toast_left -= dt; toast_label.visible = toast_left > 0
	if main.tool == "look": cost.hide()
	if wait <= 0:
		wait = .4; refresh(); var mark := [main.sim.get_instance_id(), main.sim.day / 5, main.sim.history.size(), main.sim.money]
		if _map_row >= 104 and mark != _map_mark: _map_row = 104 if not _map_im or _map_mark.is_empty() or mark[0] != _map_mark[0] else 0; _map_mark = mark; if _map_row: _map_row = 0; _paint_map()
		if open == "info" and main.sim.month() != info_month and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): info_month = main.sim.month(); _side()
