class_name Neues extends Node
## Asks GitHub once per start whether there is a newer version. Sends nothing about the player, stays silent without a network.

const ASK := "https://api.github.com/repos/dennisbuchwald/Skyline2000/releases/latest"
const PAGE := "https://github.com/dennisbuchwald/Skyline2000/releases/latest" ## fixed, never taken from the answer

signal found

var version := "" ## the newer version, empty if there is none

func ask(mine: String) -> void:
	var r := HTTPRequest.new(); r.timeout = 8; r.body_size_limit = 1 << 20; add_child(r)
	r.request_completed.connect(func(result: int, code: int, _head, body: PackedByteArray):
		r.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and code == 200: read(body.get_string_from_utf8(), mine))
	if r.request(ASK, ["Accept: application/vnd.github+json"]) != OK: r.queue_free()

func read(text: String, mine: String) -> void:
	var j := JSON.new()
	if j.parse(text) != OK or not j.data is Dictionary: return
	var t := str(j.data.get("tag_name", "")).trim_prefix("v")
	if newer(t, mine): version = t; found.emit()

static func newer(a: String, b: String) -> bool: # 0.10.0 comes after 0.9.1
	var rule := RegEx.create_from_string("^\\d{1,4}\\.\\d{1,4}\\.\\d{1,4}$")
	if not rule.search(a) or not rule.search(b): return false
	var x := a.split("."); var y := b.split(".")
	for n in 3: if int(x[n]) != int(y[n]): return int(x[n]) > int(y[n])
	return false

func open() -> void: OS.shell_open(PAGE)

static func licences() -> String:
	var out := "Godot Engine\n\n" + Engine.get_license_text() + "\n\nBestandteile von Godot\n"
	for c: Dictionary in Engine.get_copyright_info():
		out += "\n%s\n" % c.name
		for p: Dictionary in c.parts: out += "  (c) %s\n  Lizenz: %s\n" % ["\n  (c) ".join(p.copyright), p.license]
	var all := Engine.get_license_info()
	for k: String in all: out += "\n\n%s\n\n%s\n" % [k, all[k]]
	return out
