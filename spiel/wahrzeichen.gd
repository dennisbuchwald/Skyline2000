class_name Marks extends RefCounted
## Landmarks: a goal unlocks each one, money builds it, and then the whole city has something from it. All voluntary.

## key -> [country, age, goal in words, what the city gains]
const ALL := {
	"windmuehle": ["Niederlande", "alt", "12 Windräder", "Windräder liefern ein Viertel mehr Strom"],
	"pisa": ["Italien", "alt", "5 Aufgaben der Bürger geschafft", "Aufgaben bringen doppelt so viel Geld"],
	"brandenburg": ["Deutschland", "alt", "25 Jahre Stadtgeschichte", "Alle sind etwas zufriedener"],
	"bigben": ["England", "alt", "2 Jahre am Stück mindestens 80 % zufrieden", "Polizei, Schulen und Ärzte kosten ein Zehntel weniger"],
	"kolosseum": ["Italien", "alt", "Zoo und Stadion in der Stadt", "Freizeit für 20.000 Leute"],
	"atomium": ["Belgien", "modern", "Ein Atom-, Mikrowellen- oder Fusionskraftwerk", "Alle Kraftwerke liefern ein Zehntel mehr"],
	"neuschwanstein": ["Deutschland", "alt", "250 Besucher in der Stadt", "Lockt so viele Gäste an wie drei Zoos"],
	"fernsehturm": ["Deutschland", "modern", "3.000 Arbeitsplätze in Büros", "Büros wachsen schneller, Platz für 15.000 mehr Büro-Jobs"],
	"eye": ["England", "modern", "2.000 Fahrgäste im Monat", "Bus und Bahn kosten ein Drittel weniger"],
	"elphi": ["Deutschland", "modern", "Hafen und 10 Felder Promenade", "Waren an Nachbarstädte bringen die Hälfte mehr"],
	"sagrada": ["Spanien", "alt", "50.000 $ in der Kasse, keine Kredite", "Land weit herum wird wertvoller"],
	"torso": ["Schweden", "modern", "10.000 Leute in Hochhäusern", "Mehr Leute wollen bei dir wohnen"],
	"arena": ["Deutschland", "modern", "25.000 Einwohner", "Freizeit für 24.000 Leute, Läden wachsen schneller"],
	"eiffel": ["Frankreich", "alt", "50.000 Einwohner", "Besucher geben doppelt so viel aus"],
	"dom": ["Deutschland", "alt", "100 Fachwerkhäuser", "Feste machen doppelt so viel Freude"]}
const PRIZES := {5: [2, 5000], 10: [4, 20000], 14: [6, 50000]} ## landmarks standing -> [points, money]

static func has(s: Sim, k: String) -> bool: return s.marks.has(k) ## stands in the city
static func score(s: Sim, k: String) -> Array: # how far the city is: [now, needed]
	match k:
		"windmuehle": return [int(s.counts.get("wind", 0)), 12]
		"pisa": return [s.wins, 5]
		"brandenburg": return [s.day / 300, 25]
		"bigben": return [s.glad, 24]
		"kolosseum": return [mini(1, s.counts.get("zoo", 0)) + mini(1, s.counts.get("stadium", 0)), 2]
		"atomium": return [mini(1, s.counts.get("atom", 0) + s.counts.get("micro", 0) + s.counts.get("fusion", 0)), 1]
		"neuschwanstein": return [int(s.guests), 250]
		"fernsehturm": return [s.units[3] * 10, 3000]
		"eye": return [s.riders, 2000]
		"elphi": return [mini(1, s.counts.get("harbor", 0)) + mini(10, s.counts.get("promenade", 0)), 11]
		"sagrada": return [clampi(s.money, 0, 50000) if s.loans.is_empty() else 0, 50000]
		"torso": return [s.homes[2] * 10, 10000]
		"arena": return [s.residents(), 25000]
		"eiffel": return [s.residents(), 50000]
		"dom": return [s.old_town, 100]
	return [0, 1]

static func month(s: Sim) -> void:
	s.glad = s.glad + 1 if s.approval >= 80 and s.residents() >= 500 else 0
	_look(s); var new_ := []
	for k in ALL:
		if s.earned.has(k): continue
		var q := score(s, k)
		if q[0] >= q[1]:
			s.earned[k] = s.month()
			if not s.all_unlocked and not s.marks.has(k): new_.append(k)
	if new_.size() == 1: s.say("mark", "Ziel geschafft! Du darfst jetzt %s bauen. Du findest es unter Wahrzeichen." % Sim.THINGS[new_[0]].name, -1, 0)
	elif new_: s.say("mark", "Ziele geschafft! Neu unter Wahrzeichen: %s." % ", ".join(new_.map(func(k): return Sim.THINGS[k].name)), -1, 0)
	if new_: s.feed[0].marks = new_
	for n in PRIZES:
		if s.marks.size() >= n and s.mark_prize < n:
			s.mark_prize = n; s.points += PRIZES[n][0]; s.money += PRIZES[n][1]
			s.say("prize", "%d Wahrzeichen stehen! Du bekommst %d Punkte und %d $." % [n, PRIZES[n][0], PRIZES[n][1]], -1, 0)

## Which ones stand. Asked every month and after every change to the map.
static func _look(s: Sim) -> void:
	s.marks = {}
	for k in ALL:
		var i := s.tile.find(Sim.THINGS[k].tile)
		if i >= 0: s.marks[k] = s.anchor[i]
