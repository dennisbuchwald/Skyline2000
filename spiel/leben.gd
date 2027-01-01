class_name Life extends RefCounted
## What makes the city talk: visitors, tasks for the mayor, parties and the newspaper. Everything reads real numbers of the simulation.

const DRAW := {"kirche": 5, "schloss": 25, "burg": 25, "gabel": 8, "statue": 12, "lookout": 45, "hall": 15, "villa": 6, "museum": 18, "zoo": 35, "stadium": 25, "bigpark": 4, "library": 3, "arc1": 15, "arc2": 20, "arc3": 15, "arc4": 15,
	"windmuehle": 15, "pisa": 25, "brandenburg": 25, "bigben": 30, "kolosseum": 40, "atomium": 30, "neuschwanstein": 105, "fernsehturm": 20, "eye": 35, "elphi": 30, "sagrada": 40, "torso": 15, "arena": 30, "eiffel": 60, "dom": 50}
const BEDS := 220 ## guests per hotel
const PARTIES := {"markt": ["Wochenmarkt", "Auf dem Parkplatz ist Wochenmarkt. Es gibt frisches Gemüse!"], "fest": ["Stadtfest", "Die Stadt feiert ein großes Fest! Heute Abend gibt es Feuerwerk."], "schule": ["Schulbus-Parade", "Die Schule feiert mit einer Schulbus-Parade."], "schiff": ["Kreuzfahrtschiff", "Ein Kreuzfahrtschiff liegt im Hafen. Hunderte Gäste gehen an Land."]}
const FIRST := ["Erna", "Horst", "Fatma", "Klaus", "Giulia", "Bernd", "Ayse", "Uwe", "Marta", "Jupp", "Helga", "Emre", "Renate", "Lukas", "Olga", "Heinz"]
const LAST := ["Müller", "Schmidt", "Yilmaz", "Krause", "Rossi", "Becker", "Nowak", "Hoffmann", "Petersen", "Lang", "Vogel", "Kaya", "Brandt", "Fuchs"]
static func who(s: Sim) -> String: return "%s %s" % [FIRST[s.rng.randi_range(0, FIRST.size() - 1)], LAST[s.rng.randi_range(0, LAST.size() - 1)]]

## Where is this? By the name of the quarter, or seen from the middle of the city.
static func place(s: Sim, i: int) -> String:
	if s.district[i]: return "in %s" % s.districts[s.district[i] - 1].name
	var ca: float = s._w.get("ca", s.start / Sim.N); var cb: float = s._w.get("cb", s.start % Sim.N); var u := i / Sim.N - ca; var v := i % Sim.N - cb; var x := u - v; var y := u + v
	if maxf(absf(x), absf(y)) < 7: return "in der Stadtmitte"
	return ("im Süden" if y > 0 else "im Norden") if absf(y) > absf(x) else "im Osten" if x > 0 else "im Westen"

static func month(s: Sim) -> void:
	_guests(s); _quests(s); _party(s); Marks.month(s); s.joy = maxf(0, s.joy - .7)

# --- visitors ---------------------------------------------------------------

static func pull(s: Sim) -> float: # how much there is to see
	var sum := 0.0
	for k in DRAW: sum += DRAW[k] * minf(s.counts.get(k, 0), 4)
	sum += minf(s.counts.get("promenade", 0) * 3, 45); return sum + minf(s.old_town / 3.0, 40) + (25 if s.party else 0)
static func access(s: Sim) -> float: # how well one gets here
	return .15 + (.3 if s.deals("") or s.edge_road else 0.0) + (.2 if not s.rail_edge.is_empty() else 0.0) + (.3 if s.counts.get("airport", 0) else 0.0) + (.2 if s.counts.get("harbor", 0) else 0.0)
static func beds(s: Sim) -> int: return int(30 + BEDS * s.counts.get("hotel", 0) + s.units[1] * .6)
static func _guests(s: Sim) -> void:
	if s.goals_dirty: s._find_goals()
	var goal := minf(pull(s) * 9 * access(s), beds(s)); s.guests += (goal - s.guests) * .3
	if pull(s) * 9 * access(s) > beds(s) * 1.4 and s.residents() > 1000: s.say("beds", "Gäste finden kein Zimmer mehr. Ein Hotel wäre schön.", -1, 18)
static func money(s: Sim) -> int: return int(s.guests * 2.2 * s.rule(3) * (2 if s.marks.has("eiffel") else 1))

# --- tasks for the mayor ------------------------------------------------------

const PARKS := ["park", "bigpark", "zoo", "stadium", "lookout", "museum", "schloss"]
const TASKS := { ## words, months to do it, reward, happiness
	"park": ["Park gesucht", "%s fehlt ein Park. Baue einen in der Nähe.", 6, 200, 3], "school": ["Schule gesucht", "%s ist der Weg zur Schule zu weit. Baue eine in der Nähe.", 10, 500, 4],
	"hospital": ["Ärzte gesucht", "%s ist kein Krankenhaus in der Nähe.", 10, 600, 4], "police": ["Mehr Sicherheit", "%s wünschen sich die Leute eine Wache.", 10, 500, 4], "fire": ["Brandschutz", "%s fehlt eine Feuerwehr.", 10, 500, 4],
	"jam": ["Stau auflösen", "%s steht alles. Sorge dort für freie Fahrt.", 12, 800, 5], "noise": ["Ruhe bitte", "%s ist es zu laut. Bäume oder Läden dämpfen den Lärm.", 10, 500, 4], "water": ["Wasser marsch", "%s kommt kein Wasser an.", 6, 300, 3],
	"line": ["Erste Linie", "Die Leute wollen Bus fahren. Richte eine Linie ein.", 12, 700, 5], "goods": ["Volle Regale", "%s bekommt ein Laden keine Ware. Mach den Weg frei.", 8, 400, 3], "hotel": ["Zimmer frei", "Besucher suchen ein Bett. Baue ein Hotel.", 12, 600, 3],
	"trees": ["Grüne Stadt", "Pflanze 40 neue Bäume.", 8, 300, 3]}
static func solved(s: Sim, q: Dictionary) -> bool:
	var i: int = q.cell
	match q.kind:
		"park": return s.served(i, PARKS)
		"school", "hospital", "police", "fire": return s.served(i, [q.kind])
		"jam": return s.traffic[i] < 80
		"noise": return s.coarse(s.noise, i) < 55
		"water": return s.watered[i] == 1
		"line": return not s.lines.is_empty()
		"goods": return not s.bare.has(i)
		"hotel": return s.counts.get("hotel", 0) > 0
		"trees": return s.planted >= q.get("goal", 0)
	return true
static func _wanted(s: Sim) -> Array: # a problem that is really there: [kind, cell]
	var f := s.flow
	if f.homes.is_empty(): return []
	var o := f.homes[s.rng.randi_range(0, f.homes.size() - 1)]; var p := s.residents(); var out := []
	if s.anchor[o] != o: return []
	if not s.served(o, PARKS): out.append(["park", o])
	for q in [["school", 1200], ["hospital", 2000], ["police", 1800], ["fire", 1800]]: if p > q[1] and s.has(q[0]) and not s.served(o, [q[0]]): out.append([q[0], o])
	if s.coarse(s.noise, o) > 75: out.append(["noise", o])
	if s.water_max and not s.watered[o]: out.append(["water", o])
	var jam := 0
	for i in Sim.N * Sim.N: if s.traffic[i] > s.traffic[jam]: jam = i
	if s.traffic[jam] > 130: out.append(["jam", jam])
	if s.bare: out.append(["goods", s.bare.keys()[0]])
	if s.has("lines") and s.lines.is_empty(): out.append(["line", -1])
	if p > 2500 and not s.counts.get("hotel", 0) and s.guests > 60: out.append(["hotel", -1])
	if p > 400: out.append(["trees", -1])
	var busy: Array = s.quests.map(func(q): return q.kind); out = out.filter(func(q): return q[0] not in busy and s.month() - s.quest_log.get(q[0], -99) > 14)
	return out[s.rng.randi_range(0, out.size() - 1)] if out else []
static func _quests(s: Sim) -> void:
	for q in s.quests.duplicate():
		if q.on and solved(s, q):
			if s.marks.has("pisa"): q.money *= 2
			s.quests.erase(q); s.money += q.money; s.joy = minf(15, s.joy + q.joy); s.wins += 1; s.quest_log[q.kind] = s.month(); s.say("quest", "Aufgabe geschafft: %s. Du bekommst %d $ und viel Applaus." % [q.title, q.money], q.cell, 0)
		elif s.month() > q.until: s.quests.erase(q); s.quest_log[q.kind] = s.month(); if q.on: s.say("quest_off", "Zeit abgelaufen: %s. Vielleicht beim nächsten Mal." % q.title, q.cell, 0)
	if s.residents() < 150 or s.quests.size() >= 3 or s.rng.randf() > .22: return
	var w := _wanted(s)
	if w.is_empty(): return
	var t: Array = TASKS[w[0]]; var there := place(s, w[1]) if w[1] >= 0 else ""; there = there.left(1).to_upper() + there.substr(1)
	var big := clampf(s.residents() / 5000.0, 1, 5); var pay := int(t[3] * big / 50) * 50
	s.quests.append({"kind": w[0], "cell": w[1], "title": t[0], "text": t[1] % there if "%s" in t[1] else t[1], "until": s.month() + 3, "time": t[2], "money": pay, "joy": t[4], "on": false}); s.say("task", "Neue Aufgabe: %s. Schau in die Meldungen." % t[0], w[1], 2)
static func accept(s: Sim, q: Dictionary) -> void:
	q.on = true; q.until = s.month() + q.time
	if q.kind == "trees": q.goal = s.planted + 40

# --- parties ------------------------------------------------------------------

static func _party(s: Sim) -> void:
	if s.party:
		s.party.left -= 1
		if s.party.left <= 0: s.party = {}
		return
	if s.residents() < 600 or s.rng.randf() > .1: return
	throw_party(s, ["markt", "fest", "schule", "schiff"][s.rng.randi_range(0, 3)])
static func throw_party(s: Sim, k: String) -> bool:
	var c := -1
	match k:
		"markt": var p := s.sites("park"); if p: c = p[s.rng.randi_range(0, p.size() - 1)]
		"fest": var p: Array = Array(s.sites("hall")) + Array(s.sites("villa")) + Array(s.sites("bigpark")); if p: c = p[0]
		"schule": var p := s.sites("school"); if p: c = p[s.rng.randi_range(0, p.size() - 1)]
		"schiff": for h in s.sites("harbor"): c = berth(s, h) if c < 0 else c
	if c < 0: return false
	s.party = {"kind": k, "cell": c, "left": 1}; s.joy = minf(15, s.joy + (6 if s.marks.has("dom") else 3)); s.say("party", PARTIES[k][1], c, 0); return true
static func berth(s: Sim, h: int) -> int: # open water beside the harbour, big enough for a ship: the back cell of 4 x 4
	var best := -1; var far := INF; var a := h / Sim.N; var b := h % Sim.N
	for x in range(-6, 7):
		for y in range(-6, 7):
			var ok := true
			for u in 4:
				for v in [1, 2]: var j := Sim.at(a + x + u, b + y + v); ok = ok and j >= 0 and s.wet[j] and not s.tile[j] and not s.over(j)
			var e := Vector2(x, y).length()
			if ok and e < far and Sim.at(a + x, b + y) >= 0 and Sim.at(a + x + 3, b + y + 3) >= 0: far = e; best = Sim.at(a + x, b + y)
	return best

# --- the newspaper ----------------------------------------------------------

## Every line is [key, weight, headline, story, cell]. Only what really happened can be printed.
static func _stories(s: Sim) -> Array:
	var d := s.deeds; var p := s.residents(); var out := []; var jam := 0; var n := Sim.N; var loud := 0; var did := func(k: String) -> int: return d.get(k, 0)
	for i in n * n:
		if s.traffic[i] > s.traffic[jam]: jam = i
		if s.anchor[i] == i and s.stage[i] and s.kind(i) == 0 and s.coarse(s.noise, i) > s.coarse(s.noise, loud): loud = i
	var t := s.traffic[jam]; var name_ := who(s); var there := place(s, jam); var side := "links" if s.rng.randf() < .5 else "rechts"
	if did.call("highway"): out.append(["highway", 9, "Bürgermeister baut Autobahn", "Der Stau verlagert sich einfach nur nach %s, sagt %s." % [side, name_] if t > 100 else "%s fährt jetzt in vier Minuten ans andere Ende der Stadt. Und wieder zurück." % name_, -1])
	if did.call("round"): out.append(["round", 9, "Neuer Kreisverkehr begeistert", "%s fährt seit drei Tagen im Kreis." % name_, -1])
	if did.call("tunnel"): out.append(["tunnel", 10, "Licht am Ende des Tunnels", "Die Stadt fährt jetzt unten durch. %s hat schon das Radio verloren." % name_, -1])
	if did.call("bridge") > 3: out.append(["bridge", 10, "Neue Brücke steht", "Beide Ufer reden wieder miteinander. Erste Angler beschweren sich über den Schatten.", s.last_bridge])
	if did.call("oneway"): out.append(["oneway", 8, "Einbahnstraße verwirrt Anwohner", "%s kommt nur noch über drei Umwege nach Hause." % name_, -1])
	if did.call("buslane"): out.append(["buslane", 7, "Bus überholt Sportwagen", "Seit es die Busspur gibt, winken die Fahrgäste aus dem Fenster.", -1])
	if did.call("ride"): out.append(["line", 10, "Neue Linie fährt los", "Zur ersten Fahrt kamen alle. Zur zweiten kam %s." % name_, -1])
	if did.call("doze") > 25: out.append(["doze", 8, "Bagger im Dauereinsatz", "%d Felder abgeräumt. Der Bürgermeister spricht von Fortschritt, die Nachbarn von Staub." % did.call("doze"), -1])
	if did.call("raze"): out.append(["raze", 7, "Haus weg, Baustelle da", "%s war nur kurz Brötchen holen." % name_, -1])
	if did.call("park") + did.call("bigpark") > 0: out.append(["parks", 6, "Mehr Grün für alle", "Der neue Park ist offen. Die erste Ente ist schon eingezogen.", -1])
	if did.call("tree") > 20: out.append(["tree", 6, "%d Bäume gepflanzt" % did.call("tree"), "Eichhörnchen sprechen von der besten Verwaltung aller Zeiten.", -1])
	if did.call("extend"): out.append(["extend", 8, "Anbau ist fertig", "Mehr Platz, mehr Betten, mehr Parkplatzsuche.", -1])
	if did.call("solar") + did.call("wind") > 0: out.append(["wind", 6, "Strom kommt jetzt von oben", "Bei Flaute hilft nur pusten.", -1])
	if did.call("coal"): out.append(["coal", 7, "Kohlekraftwerk am Netz", "Wäsche bitte nicht mehr draußen trocknen.", -1])
	if did.call("dump"): out.append(["dump", 7, "Mülldeponie eröffnet", "Die Möwen haben zuerst zugesagt.", -1])
	if did.call("hotel"): out.append(["hotel", 8, "Hotel empfängt erste Gäste", "Frühstück bis zehn, Bademantel bis zwölf.", -1])
	if t > 160: out.append(["jam3", 8, "Nichts geht mehr %s" % there, "%s hat im Stau einen Roman fertig gelesen und einen zweiten angefangen." % name_, jam])
	elif t > 100: out.append(["jam2", 6, "Stau %s" % there, "Die Schlange ist so lang, dass der Eiswagen dort jetzt fest parkt.", jam])
	elif p > 1500: out.append(["free", 3, "Freie Fahrt in %s" % s.title, "Wo ist nur der Stau hin? Pendler sind viel zu früh im Büro.", -1])
	if s.bare.size() > 1: out.append(["bare", 8, "Leere Regale in %d Läden" % s.bare.size(), "Der Lieferwagen steht im Stau. Es gibt nur noch Senf.", s.bare.keys()[0]])
	if loud and s.coarse(s.noise, loud) > 90: out.append(["noise", 6, "Schlaflos %s" % place(s, loud), "%s zählt nachts keine Schafe mehr, sondern Lastwagen." % name_, loud])
	if s.riders > 2000: out.append(["riders", 5, "%s Fahrgäste im Monat" % _num(s.riders), "Nur der Kontrolleur wirkt unzufrieden.", -1])
	if s.guests > 250: out.append(["guests", 5, "%s Besucher in der Stadt" % _num(int(s.guests)), "Alle fotografieren dieselbe Statue." if s.counts.get("statue", 0) else "Alle suchen dieselbe Toilette.", -1])
	if s.approval > 85 and p > 500: out.append(["happy", 5, "Umfrage: %d %% sind zufrieden" % s.approval, "Der Rest war gerade nicht zu Hause.", -1])
	if s.approval < 45 and p > 300: out.append(["angry", 7, "Bürger verlieren die Geduld", "Größtes Ärgernis: %s. Vor dem Rathaus liegen erste Transparente." % (s.complaints[0] if s.complaints else "alles"), -1])
	if s.tax[0] > 10: out.append(["tax", 7, "%d %% Steuern!" % s.tax[0], "%s zahlt jetzt mit Pfandflaschen." % name_, -1])
	if s.tax[0] < 5: out.append(["low", 5, "Steuern so niedrig wie nie", "Der Kämmerer schläft trotzdem schlecht.", -1])
	if s.money > 100000 and not s.rich: out.append(["cash", 4, "Stadtkasse läuft über", "Vorschlag aus der Bevölkerung: Freibier.", -1])
	if s.money < 0: out.append(["debt", 8, "Rathaus dreht die Heizung ab", "Der Bürgermeister trägt jetzt zwei Pullover.", -1])
	if s.empty_homes * 8 > s.units[0] and p > 200: out.append(["empty", 6, "Immer mehr Häuser stehen leer", "Nur die Katzen sind geblieben.", -1])
	if s.eq > 105: out.append(["smart", 4, "Stadt der klugen Köpfe", "Im Bus wird jetzt über Quanten gestritten.", -1])
	if p > 1000 and not s.counts.get("school", 0): out.append(["dumb", 7, "Kinder rechnen mit Steinen", "Ohne Schule sind zwei plus zwei ungefähr fünf.", -1])
	if s.litter > .1: out.append(["trash", 7, "Der Müll stapelt sich", "Die Ratten sprechen von einem goldenen Jahr." if s.waste_room() else "Die Stadt hat keine Deponie. Die Ratten finden das gut.", s.litter_at])
	if did.call("burn"): out.append(["burn", 8, "Aus Müll wird Strom", "%s kocht jetzt Kaffee mit alten Socken." % name_, -1])
	if did.call("main") > 5: out.append(["main", 6, "Vier Spuren für alle", "%s hat sofort die falsche genommen." % name_, -1])
	if did.call("quiet") > 5: out.append(["quiet", 6, "Ruhe in der Wohnstraße", "Man hört jetzt wieder den Nachbarn schnarchen.", -1])
	if s.party: out.append(["party", 9, PARTIES[s.party.kind][0] + " in " + s.title, PARTIES[s.party.kind][1], s.party.cell if s.party.kind != "schiff" else -1])
	if s.fires.size(): out.append(["fire", 9, "Es brennt!", "Schaulustige bitte hinten anstellen.", s.fires.keys()[0]])
	for q in s.districts.size():
		var look: String = s.districts[q].get("look", "")
		if look and s.district.has(q + 1): out.append(["look" + look, 4, {"alt": "Fachwerk ist wieder in", "oeko": "Auf jedem Dach ein Garten", "tech": "Glas, so weit das Auge reicht", "rad": "Fahrrad schlägt Auto"}[look] + ": " + s.districts[q].name, {"alt": "Besucher fragen nach dem Mittelalter. Es ist aus.", "oeko": "%s mäht jetzt im vierten Stock." % name_, "tech": "Die Fensterputzer haben bis 2090 zu tun.", "rad": "%s sucht das Fahrrad unter 600 anderen Fahrrädern." % name_}[look], s.district.find(q + 1)])
	var m := s.month() % 12
	out.append_array([["w1", 2, ["Schnee auf allen Dächern", "Schnee auf allen Dächern", "Erste Krokusse gesichtet", "April macht, was er will", "Maibaum steht schief", "Freibad ist offen", "Hitze: Eis ausverkauft", "Sommerloch erreicht die Stadt", "Schulanfang", "Kürbis wiegt 90 Kilo", "Nebel: Bürgermeister nicht zu sehen", "Weihnachtsmarkt ist offen"][m], "%s war als Erstes da." % name_, -1],
		["cat", 1, "Katze vom Baum gerettet", "Sie wollte da gar nicht runter.", -1], ["pigeon", 1, "Taube fährt täglich Bus", "Ohne Fahrschein, aber sehr höflich.", -1], ["lost", 1, "Handschuh gefunden", "Links, rot, freundlich. Abzuholen im Rathaus.", -1], ["choir", 1, "Chor sucht Stimmen", "Es darf auch gebrummt werden.", -1], ["recipe", 1, "Rezept der Woche: Kartoffelsuppe", "Von %s. Mit Geheimzutat: mehr Kartoffeln." % name_, -1], ["chess", 1, "Schachclub schlägt %s" % s.towns[m % 4], "Nach sechs Stunden und einem Kuchen.", -1]])
	return out
static func _num(n: int) -> String: var t := str(n); return t if n < 1000 else t.left(-3) + "." + t.right(3)

## The press runs by time played, not by the calendar: an issue every three minutes at any speed. It waits when too many lie unread, so no story is wasted.
const EVERY := 180.0
const PILE := 20
static func press(s: Sim, dt: float) -> bool:
	s.ink = minf(s.ink + dt, EVERY)
	if s.ink < EVERY or unread(s) >= PILE: return false
	if s.residents() < 40: s.ink = EVERY - 20; s.deeds = {}; return false
	s.ink = 0.0; print_paper(s); return true
static func unread(s: Sim) -> int: return s.papers.filter(func(p): return not p.get("read", true)).size()

static func print_paper(s: Sim) -> void:
	if s.residents() < 40: s.deeds = {}; return
	Gossip.note(s); var tale := Gossip.tale(s); var letter := Gossip.letter(s)
	var all := _stories(s).filter(func(q): return s.issue - s.printed.get(q[0], -99) > (5 if q[1] > 6 else 9)); var news := []
	for q in all: q.append(q[1] + Kurier._roll(s, "city%d%s" % [s.issue, q[0]], 300) / 100.0) # never the dice of the simulation: the paper follows the clock on the wall
	all.sort_custom(func(x, y): return x[5] > y[5])
	for q in all.slice(0, 2 if tale or letter else 3): news.append({"head": q[2], "text": q[3], "cell": q[4]}); s.printed[q[0]] = s.issue
	s.deeds = {}
	if all and all[0][1] > 7: s.say("paper", "Skyline Kurier: " + news[0].head, news[0].cell, 3)
	if tale: news.append(tale); if " Teil 1 " in tale.part: s.say("paper", "Skyline Kurier: " + tale.head, tale.cell, 6)
	news.append_array(Kurier.pages(s, not tale and not letter)); if letter: news.append(letter)
	for q in news: if q.get("part", "") == Kurier.NAMES.world: s.say("paper", "Skyline Kurier: " + q.head, -1, 6)
	if news: s.papers.push_front({"month": s.month(), "no": s.issue + 1, "read": false, "news": news, "photo": Gossip.picture(s, news)}); s.papers = s.papers.slice(0, 60)
	s.issue += 1
	for q in s.papers.slice(PILE): q.erase("jpg") # old pictures would only fill the save
