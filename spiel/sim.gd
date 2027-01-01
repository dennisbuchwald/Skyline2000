class_name Sim extends RefCounted
## City simulation, independent of any drawing. Rules follow Skyline-2000-Dokumentation.md.

static var N := 128 ## cells per side, 128 or 256; belongs to the city on screen
static var M := 64 ## the same in 2 x 2 blocks
const ROAD := 29
const AVENUE := 30
const LINE := 14
const PARK := 13
enum { OK, BUILDING, ABANDONED }

## name, tile, size, price, supply (power units), base income/upkeep per year
const RAIL := 44
const CROSS_A := 45 ## road along a, rail along b
const CROSS_B := 46
const RAMP := 47 ## 47-50, climbs towards STEP[tile - RAMP]
const ROUND := 51 ## 51-59, the 3 x 3 cells of a roundabout, 55 is the island
const TUNNEL := 60 ## 60-63, the way goes underground towards STEP[tile - TUNNEL]
const QUIET := 64 ## a quiet lane between houses, drivers keep out
const MAIN := 65 ## four lanes, holds twice the cars
const STREETS := {"road": [ROAD, 10, 1], "avenue": [AVENUE, 40, 2], "quiet": [QUIET, 15, 1], "main": [MAIN, 60, 3]} ## tool -> tile, price, upkeep
const STEP := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(0, 1)]
const THINGS := {
	"coal": {"name": "Kohlekraftwerk", "tile": 207, "size": 4, "price": 4000, "power": 2000, "dirt": 50, "note": "Viel Strom, sehr schmutzig"},
	"oil": {"name": "Ölkraftwerk", "tile": 202, "size": 4, "price": 6600, "power": 2200, "dirt": 25, "note": "Viel Strom, schmutzig"},
	"gas": {"name": "Gaskraftwerk", "tile": 201, "size": 4, "price": 2000, "power": 500, "dirt": 10, "note": "Gut für den Anfang"},
	"wind": {"name": "Windrad", "tile": 200, "size": 1, "price": 100, "power": 27, "dirt": 0, "note": "Sauber, auf Hügeln stärker"},
	"solar": {"name": "Solarkraftwerk", "tile": 204, "size": 4, "price": 1300, "power": 400, "dirt": 0, "note": "Sauber und günstig"},
	"atom": {"name": "Atomkraftwerk", "tile": 203, "size": 4, "price": 15000, "power": 5300, "dirt": 2, "note": "Sehr viel Strom, kleines Risiko"},
	"micro": {"name": "Mikrowellen-Kraftwerk", "tile": 205, "size": 4, "price": 28000, "power": 17000, "dirt": 0, "note": "Strom aus dem All"},
	"fusion": {"name": "Fusionskraftwerk", "tile": 206, "size": 4, "price": 40000, "power": 26000, "dirt": 2, "note": "Strom für eine Metropole"},
	"pump": {"name": "Wasserpumpe", "tile": 220, "size": 1, "price": 100, "water": 75, "note": "Am Ufer viel stärker, braucht Strom"},
	"tower": {"name": "Wasserturm", "tile": 235, "size": 2, "price": 250, "water": 300, "note": "300 Einheiten, überall, ohne Strom"},
	"clean": {"name": "Klärwerk", "tile": 244, "size": 2, "price": 500, "dirt": 10, "note": "Senkt den Schmutz der ganzen Stadt"},
	"dump": {"name": "Mülldeponie", "tile": 305, "size": 3, "price": 400, "upkeep": 50, "fund": "health", "dirt": 16, "note": "Müllabfuhr für 12.000 Einwohner. Weit weg bauen"},
	"burn": {"name": "Müllverbrennung", "tile": 306, "size": 3, "price": 2500, "upkeep": 150, "fund": "health", "power": 400, "dirt": 10, "note": "Müllabfuhr für 25.000 Einwohner. Je mehr Müll, desto mehr Strom"},
	"police": {"name": "Polizei", "tile": 210, "size": 3, "price": 500, "upkeep": 100, "fund": "police", "note": "Senkt die Kriminalität im Umkreis"},
	"fire": {"name": "Feuerwehr", "tile": 211, "size": 3, "price": 500, "upkeep": 100, "fund": "fire", "note": "Löscht Brände im Umkreis"},
	"prison": {"name": "Gefängnis", "tile": 216, "size": 4, "price": 3000, "upkeep": 100, "fund": "police", "dirt": 10, "note": "Macht jede Wache stärker"},
	"hospital": {"name": "Krankenhaus", "tile": 209, "size": 3, "price": 500, "upkeep": 50, "fund": "health", "note": "Reicht für 10.000 Einwohner"},
	"school": {"name": "Schule", "tile": 214, "size": 3, "price": 250, "upkeep": 25, "fund": "school", "note": "Reicht für 8.000 Einwohner"},
	"college": {"name": "Hochschule", "tile": 217, "size": 4, "price": 1000, "upkeep": 100, "fund": "school", "note": "Reicht für 25.000 Einwohner"},
	"library": {"name": "Bibliothek", "tile": 245, "size": 2, "price": 500, "fund": "school", "upkeep": 10, "note": "Hebt die Bildung etwas"},
	"museum": {"name": "Museum", "tile": 212, "size": 3, "price": 1000, "fund": "school", "upkeep": 20, "cap": 200, "note": "Bildung und Freizeit"},
	"bus": {"name": "Busbahnhof", "tile": 236, "size": 2, "price": 250, "upkeep": 25, "fund": "transit", "dirt": 3, "note": "Halbiert neuen Verkehr im Umkreis"},
	"station": {"name": "Bahnhof", "tile": 237, "size": 2, "price": 500, "upkeep": 25, "fund": "transit", "dirt": 4, "note": "Zwei Bahnhöfe mit Schienen verbinden"},
	"metro": {"name": "U-Bahn-Station", "tile": 302, "size": 1, "price": 750, "upkeep": 25, "fund": "transit", "note": "Ab zwei Stationen, Tunnel sind dabei"},
	"harbor": {"name": "Hafen", "tile": 300, "size": 4, "price": 3000, "upkeep": 100, "fund": "transit", "dirt": 10, "note": "Direkt am Wasser. Mehr Platz für Industrie"},
	"airport": {"name": "Flughafen", "tile": 301, "size": 6, "price": 8000, "upkeep": 200, "fund": "transit", "dirt": 10, "note": "Mehr Platz für Gewerbe"},
	"park": {"name": "Kleiner Park", "tile": 13, "size": 1, "price": 20, "note": "Hebt den Landwert"},
	"bigpark": {"name": "Großer Park", "tile": 213, "size": 3, "price": 150, "cap": 450, "note": "Freizeit und Landwert"},
	"promenade": {"name": "Promenade", "tile": 304, "size": 1, "price": 60, "note": "Direkt am Wasser. Lockt Besucher an"},
	"hotel": {"name": "Hotel", "tile": 303, "size": 2, "price": 900, "note": "Betten für 220 Besucher"},
	"zoo": {"name": "Zoo", "tile": 218, "size": 4, "price": 3000, "cap": 2400, "note": "Viel Freizeit"},
	"stadium": {"name": "Stadion", "tile": 215, "size": 4, "price": 5000, "cap": 2400, "dirt": 4, "note": "Viel Freizeit"},
	"windmuehle": {"name": "Windmühle", "tile": 260, "size": 2, "price": 2500, "mark": true, "note": "Windräder liefern ein Viertel mehr Strom"},
	"brandenburg": {"name": "Brandenburger Tor", "tile": 261, "size": 3, "price": 8000, "mark": true, "note": "Alle sind etwas zufriedener"},
	"bigben": {"name": "Big Ben", "tile": 262, "size": 2, "price": 10000, "mark": true, "note": "Polizei, Schulen und Ärzte kosten ein Zehntel weniger"},
	"eiffel": {"name": "Eiffelturm", "tile": 263, "size": 4, "price": 100000, "mark": true, "note": "Besucher geben doppelt so viel aus"},
	"neuschwanstein": {"name": "Schloss Neuschwanstein", "tile": 264, "size": 4, "price": 20000, "mark": true, "note": "Lockt so viele Gäste an wie drei Zoos"},
	"kolosseum": {"name": "Kolosseum", "tile": 265, "size": 4, "price": 15000, "mark": true, "cap": 2000, "note": "Freizeit für 20.000 Leute"},
	"pisa": {"name": "Schiefer Turm", "tile": 266, "size": 2, "price": 4000, "mark": true, "note": "Aufgaben bringen doppelt so viel Geld"},
	"sagrada": {"name": "Sagrada Família", "tile": 267, "size": 3, "price": 35000, "mark": true, "note": "Land weit herum wird wertvoller"},
	"atomium": {"name": "Atomium", "tile": 268, "size": 3, "price": 18000, "mark": true, "note": "Alle Kraftwerke liefern ein Zehntel mehr"},
	"elphi": {"name": "Elbphilharmonie", "tile": 269, "size": 3, "price": 30000, "mark": true, "note": "Waren an Nachbarstädte bringen die Hälfte mehr"},
	"eye": {"name": "London Eye", "tile": 270, "size": 3, "price": 25000, "mark": true, "note": "Bus und Bahn kosten ein Drittel weniger"},
	"fernsehturm": {"name": "Fernsehturm", "tile": 271, "size": 2, "price": 22000, "mark": true, "note": "Büros wachsen schneller, Platz für 15.000 mehr Büro-Jobs"},
	"torso": {"name": "Turning Torso", "tile": 272, "size": 2, "price": 40000, "mark": true, "note": "Mehr Leute wollen bei dir wohnen"},
	"dom": {"name": "Kölner Dom", "tile": 274, "size": 4, "price": 60000, "mark": true, "note": "Feste machen doppelt so viel Freude"},
	"arena": {"name": "Arena München", "tile": 273, "size": 4, "price": 50000, "mark": true, "cap": 2400, "note": "Freizeit für 24.000 Leute, Läden wachsen schneller"},
	"kirche": {"name": "Kirche", "tile": 276, "size": 2, "price": 1500, "note": "Hebt den Landwert, lockt Besucher an"},
	"schloss": {"name": "Schloss", "tile": 277, "size": 3, "price": 9000, "cap": 900, "note": "Freizeit im Schlossgarten, lockt Besucher an"},
	"burg": {"name": "Burg", "tile": 278, "size": 3, "price": 7000, "note": "Lockt Besucher an"},
	"gabel": {"name": "Villa Gabel", "tile": 275, "size": 2, "price": 3000, "note": "Hier sitzt dbw media, mit Lichterkette im Garten. Ein Haus, das es nur in Heilbronn gibt"},
	"villa": {"name": "Bürgermeister-Villa", "tile": 243, "size": 2, "price": 0, "gift": 2000, "note": "Dein Zuhause"},
	"hall": {"name": "Rathaus", "tile": 208, "size": 3, "price": 0, "gift": 10000, "note": "Zeigt, dass du es ernst meinst"},
	"statue": {"name": "Statue", "tile": 219, "size": 1, "price": 0, "gift": 30000, "note": "Von dankbaren Bürgern"},
	"lookout": {"name": "Aussichtsturm", "tile": 255, "size": 4, "price": 0, "gift": 50000, "cap": 2400, "note": "Wahrzeichen und Freizeit"},
	"arc1": {"name": "Arcologie Pyramide", "tile": 251, "size": 4, "price": 100000, "gift": 60000, "people": 55000, "dirt": 25, "note": "55.000 Bewohner"},
	"arc2": {"name": "Arcologie Wald", "tile": 252, "size": 4, "price": 120000, "gift": 60000, "people": 30000, "dirt": 10, "note": "30.000 Bewohner, sauber"},
	"arc3": {"name": "Arcologie Turm", "tile": 253, "size": 4, "price": 150000, "gift": 60000, "people": 45000, "dirt": 12, "note": "45.000 Bewohner"},
	"arc4": {"name": "Arcologie Kuppel", "tile": 254, "size": 4, "price": 200000, "gift": 60000, "people": 65000, "dirt": 15, "note": "65.000 Bewohner"},
}
const FUNDS := {"police": "Polizei", "fire": "Feuerwehr", "health": "Gesundheit", "school": "Bildung", "transit": "Bus, Bahn, Häfen"}
## name, effect, yearly money in shares of 1 % tax from homes, shops, industry
const LAWS := {
	"sales": ["Umsatzsteuer", "Mehr Geld, bremst Gewerbe", [0, 1, 0]], "income": ["Einkommensteuer", "Mehr Geld, bremst Wohnen", [1, 0, 0]],
	"parking": ["Parkbußen", "Mehr Geld", [.5, 0, 0]], "gambling": ["Glücksspiel", "Viel Geld, mehr Kriminalität", [0, 2, 0]],
	"watch": ["Nachbarschaftswache", "Weniger Kriminalität überall", [-.33, 0, 0]], "volunteer": ["Freiwillige Feuerwehr", "Brandschutz überall", [-.33, 0, 0]],
	"clinic": ["Kostenlose Kliniken", "Bessere Gesundheit", [-.5, 0, 0]], "reading": ["Leseförderung", "Bessere Bildung", [-.17, 0, 0]],
	"beauty": ["Stadtverschönerung", "Wohnen wächst schneller", [-.25, 0, 0]], "carnival": ["Karneval", "Gewerbe wächst schneller", [0, -.33, 0]],
	"promo": ["Wirtschaftswerbung", "Industrie wächst schneller", [0, 0, -1]], "saving": ["Energiesparen", "Strom reicht 8 % weiter", [-.3, -.3, -.3]],
	"green": ["Umweltauflagen", "Weniger Schmutz, bremst Industrie", [0, 0, -1]],
}
## name, start money, quiet months, tax yield, wish for industry, milestone money, interest of the first loan, times the state helps out
const LEVELS := {"easy": ["Leicht", 20000, 100, 3.0, 1.2, 1000, 3, 2], "normal": ["Mittel", 10000, 60, 2.4, 1.15, 750, 4, 1], "hard": ["Schwer", 10000, 30, 2.0, 1.1, 500, 5, 0]}
const BROKE := -20000
const DISASTERS := {"fire": "Feuer", "tornado": "Tornado", "quake": "Erdbeben", "flood": "Hochwasser", "ufo": "Ufo"}
## How the neighbours feel about a building: reach in cells, change of the land value next to it.
const MOOD := {
	"police": [20, 10], "fire": [20, 8], "hospital": [20, 14], "school": [16, 12], "college": [18, 8], "library": [14, 10], "museum": [14, 10],
	"bus": [9, 6], "station": [12, 8], "metro": [6, 8], "park": [4, 4], "bigpark": [10, 10], "zoo": [14, 10], "stadium": [14, 6], "villa": [8, 8], "hall": [14, 10], "statue": [8, 8], "lookout": [16, 12],
	"coal": [16, -24], "oil": [14, -18], "gas": [10, -10], "atom": [18, -20], "micro": [12, -10], "fusion": [12, -8], "wind": [3, -4], "prison": [14, -20], "clean": [8, -10], "dump": [16, -20], "burn": [12, -10], "hotel": [8, 4], "promenade": [6, 8], "airport": [16, -14], "harbor": [8, -6],
	"kirche": [14, 10], "schloss": [18, 12], "burg": [18, 12], "gabel": [12, 10],
	"windmuehle": [18, 12], "brandenburg": [18, 12], "bigben": [18, 12], "eiffel": [18, 12], "neuschwanstein": [18, 12], "kolosseum": [18, 12], "pisa": [18, 12], "sagrada": [34, 22], "atomium": [18, 12], "elphi": [18, 12], "eye": [18, 12], "fernsehturm": [18, 12], "torso": [18, 12], "dom": [18, 12], "arena": [16, 6],
}
const FILLS := ["zone", "park", "tree", "district"] ## tools that can fill a whole block
const TREATIES := {"goods": ["Waren", "Bringt Geld, mehr mit Industrie und Gewerbe"], "people": ["Pendler", "Mehr Leute wollen bei dir wohnen"], "guests": ["Besucher", "Dein Gewerbe wächst schneller"]}
const TREATY_PRICE := 1000
const TOWNS := ["Birkenau", "Seehausen", "Falkenried", "Neubruck", "Altweiler", "Kronstedt", "Lindhafen", "Moorbach", "Rosental", "Steinfurt am See", "Weidenau", "Hohenfels", "Eichstetten", "Mühlbrunn", "Ahrensdorf", "Tannwald", "Silberbach", "Grünhaven", "Obersee", "Wiesental", "Burgstein", "Heidefeld", "Marienau", "Fuchsbrück", "Kaltenborn", "Sonnhalde", "Erlenbach", "Rabenau"]
const EXTENDABLE := { ## what the extension is called
	"school": "Sporthalle", "hospital": "Notaufnahme", "fire": "Leitstelle mit Hubschrauber", "police": "Funkzentrale mit Hubschrauber", "college": "Hörsaal", "library": "Lesesaal", "museum": "Neuer Flügel", "prison": "Neuer Zellenblock",
	"clean": "Faultürme", "dump": "Sortierhalle", "burn": "Zweiter Ofen", "bus": "Zweites Stockwerk", "station": "Uhrturm mit Wartehalle", "coal": "Dritter Block", "gas": "Dritter Block", "oil": "Dritter Block"}
const LOOKS := {"": ["Normal", ""], "alt": ["Altstadt", "Fachwerk, keine Hochhäuser, lockt Besucher an"], "oeko": ["Öko-Viertel", "Grüne Dächer und Solar, weniger Schmutz"], "tech": ["High-Tech", "Viel Glas, Büros wachsen schneller"], "rad": ["Fahrradstadt", "Jeder zweite Weg mit dem Rad, weniger Autos"]}
const STYLED := {"alt": [[370, 371, 372], [373, 374], [373, 374]], "oeko": [[380, 381], [382, 383], [382, 383], [384]], "tech": [[390, 391], [392, 393], [392, 393], [394]]} ## per stage
const LOUD := {"airport": 34, "stadium": 16, "coal": 20, "oil": 18, "gas": 10, "atom": 8, "station": 14, "bus": 10, "harbor": 16, "dump": 14, "burn": 12, "wind": 10}
const FILTH := {"coal": 40, "oil": 45, "gas": 14, "dump": 50, "burn": 10, "airport": 12, "harbor": 12, "clean": 16}
static var by_tile := {}
static var way_kind := PackedByteArray() ## per tile: 1 road, 2 rail
static var way_cost := PackedByteArray() ## per tile: upkeep on land
const UNLOCKS := {
	"avenue": ["Allee", 1], "highway": ["Autobahn", 2], "bigpark": ["Großer Park", 1], "district": ["Stadtviertel", 1], "trade": ["Stromhandel", 1],
	"solar": ["Solarkraftwerk", 1], "zoo": ["Zoo", 2], "stadium": ["Stadion", 2], "atom": ["Atomkraftwerk", 3],
	"harbor": ["Hafen", 1], "metro": ["U-Bahn", 1], "airport": ["Flughafen", 2], "micro": ["Mikrowellen-Kraftwerk", 3], "fusion": ["Fusionskraftwerk", 3],
}
const MILESTONES := [[100, "Siedlung"], [500, "Dorf"], [1500, "Kleinstadt"], [4000, "Stadt"], [10000, "Große Stadt"], [25000, "Großstadt"], [60000, "Metropole"], [120000, "Weltstadt"]]
const POINTS := [2, 2, 2, 2, 3, 4, 4, 5] ## per milestone: together exactly enough for all of UNLOCKS, but late
## What a new city has to earn, one after the other: people, goal, what opens, how it is called. Areas go by their number.
const STEPS := [
	[200, "", ["school", "hospital", "dump", "burn"], "Schule, Krankenhaus und Müllabfuhr"],
	[500, "school", ["police", "fire", "prison"], "Polizei und Feuerwehr"],
	[1000, "supply", [7], "Stadthäuser"],
	[2000, "", ["lines", "bus", "college"], "Bus, Straßenbahn und Hochschule"],
	[4000, "college", [10], "Büros"],
	[8000, "happy", [2], "Hochhäuser"]]
const GOALS := {"school": "Baue eine Schule", "supply": "Strom und Wasser für 9 von 10 Häusern", "college": "Baue eine Hochschule", "happy": "Ein Jahr lang mindestens %d %% Zufriedenheit"}
const HAPPY := 60
static var step_of := {} ## area or building -> its step
const UNITS := [0, 1, 8, 12, 36] ## people or jobs per stage, in tens
const SIDE := [0, 1, 2, 2, 3]
const NEED := [1, 1, 1, 2, 3] ## power per cell and stage, tall houses want more
const GRADES := ["leicht", "mittel", "dicht"]
## The six areas as they stand on screen: name, price per cell
const ZONES := {1: ["Einfamilienhäuser", 5], 7: ["Stadthäuser", 7], 2: ["Hochhäuser", 10], 3: ["Gewerbe", 5], 5: ["Industrie", 5], 10: ["Büro", 10]}
const OLD_ZONES := {4: 10, 6: 5, 8: 3, 9: 5} ## three densities of shops and industry before 0.12
const TILES := [ ## kind -> density (homes only) -> stage -> tiles
	[[[], [112, 113, 114, 115, 116, 117, 118, 119, 122, 123]],
	[[], [320, 321, 322, 323, 324, 120], [325, 326, 327, 328, 141, 143], [329, 330, 331, 325, 326]],
	[[], [332, 333, 334, 335], [336, 337, 338, 145, 146, 147], [339, 340, 341, 337], [342, 343, 344, 175, 177]]],
	[[[], [124, 125, 126, 127, 130, 345, 346, 347, 348, 131], [349, 350, 351, 150, 152], [352, 349, 351, 153]]],
	[[[], [365, 366, 367, 134, 135, 132, 133, 368, 369], [158, 159, 160, 161], [162, 163, 164, 165], [188, 189, 190, 191, 192, 193]]],
	[[[], [353, 354, 355, 356, 129], [154, 155, 156, 157], [357, 358, 359, 395, 396, 397, 157], [360, 361, 362, 363, 364, 179, 183, 184, 187]]],
]
const TAX_EFFECT := [200, 160, 120, 100, 75, 50, 25, 0, -25, -50, -100, -150, -200, -250, -300, -350, -400, -450, -500, -550, -600]
const LV_GATE := [0, 0, 32, 96, 192]
const KIND_NAME := ["Wohnen", "Gewerbe", "Industrie", "Büro"]

var rng := RandomNumberGenerator.new()
var tile := PackedInt32Array()
var zone := PackedInt32Array() ## 0 none, 1 7 2 homes light, medium, dense, 3 shops, 5 industry, 10 offices
var anchor := PackedInt32Array() ## top left cell of the building here, -1 = none
var stage := PackedInt32Array()
var state := PackedInt32Array()
var level := PackedInt32Array()
var district := PackedInt32Array()
var powered := PackedByteArray()
var traffic := PackedInt32Array()
var land := PackedInt32Array()
var wet := PackedByteArray()
var slope := PackedByteArray()
var links := PackedByteArray() ## per road cell: open directions, plus 16 << d where a ramp begins
var goals := PackedByteArray() ## per road cell: bits of zone kinds within reach
var dirt := PackedInt32Array()
var value := PackedInt32Array()
var crime := PackedInt32Array()
var dense := PackedInt32Array()

var day := 0
var money := 20000
var title := "Meine Stadt"
var slot := "" ## file name of this city, empty until it is saved for the first time
var rich := false ## unlimited money
const RICH := 999999999
var tax := [7, 7, 7, 7]
var demand := [1200.0, 300.0, 1000.0, 0.0] ## the first settlers want a home and work
var wish := [1200.0, 1200.0, 1200.0] ## the same for light, medium and dense homes
var homes := [0, 0, 0] ## tens of residents per density
var opened := {} ## areas and buildings the city has earned, see STEPS. They stay open
var steps := true ## false in a save from before 0.28
var content := 0 ## months in a row with contented people
var units := [0, 0, 0, 0] ## tens of residents, jobs in shops, industry, offices
var units_relief := [0, 0, 0, 0]
var caps := [1500, 1500, 1500, 1000]
var power_use := 0
var power_max := 0
var power_trade := 0 ## bought (+) or sold (-) units
var edge_road := false
var points := 0
var reached := 0
var unlocked := {}
var all_unlocked := false
var districts := [] ## {name, quiet, relief}
var feed := [] ## {text, cell, day}
var said := {}
var changed := {} ## cells to draw again: true when the player or a disaster did it, false when only a house came, went or lost power
var goals_dirty := true
var watered := PackedByteArray()
var fire_cover := PackedInt32Array()
var police_cover := PackedInt32Array()
var fires := {} ## cell -> day it started
var wrecks := {} ## destroyed ways: cell -> tile, for one click repair
var storm := {} ## {kind, x, y, dx, dy, left}
var disasters := true
var game_level := "easy"
var start_year := 2000
var water_use := 0
var water_max := 0
var laws := {}
var funds := {"police": 100, "fire": 100, "health": 100, "school": 100, "transit": 100}
var purse := 0.0 ## cents that did not make a full dollar yet
var year_sum := 0
var aid := 0 ## how often the state has helped
var broke := false
var loans := [] ## interest of every open 10,000 loan
var eq := 60.0
var health := 60.0
var counts := {}
var built := {} ## gifts already placed
var names := {} ## first cell of a building -> [what it is, what people call it]
var arc_people := 0
var empty_homes := 0
var complaints := []
var approval := 60
var riders := 0
var corner := PackedByteArray() ## terrain height at the (N + 1)² cell corners
var terrain_dirty := true ## the view has to rebuild the ground
var founded := false ## shaping the land is free until the first building
var start := at(84, 88) ## a good place for the first street
var hub := PackedInt32Array() ## per road cell: transit net within reach, 0 none
var nets := {} ## net -> road cells next to its stops
var bus_near := PackedByteArray()
var calm := PackedByteArray() ## close to a roundabout, traffic flows better
var tidy := true ## clear ruins and rubble by itself
var mend := true ## a crew rebuilds destroyed streets once a month
var lots := {} ## cell cleared by _tidy() -> Vector2i(origin, stage), the old building may come back there
var vacant := {} ## abandoned building -> month it was first seen
var ages := PackedFloat32Array() ## residents per five years of age, from 0-4 to 85+
var wits := PackedFloat32Array() ## education of these groups, 0 to 150
var lifespan := 76.0
var workers := 1.0 ## share of people in working age, 1 = usual
var rail_edge := {}
var high := PackedByteArray() ## motorway above the ground, one byte per 2 x 2 block
var way_traffic := PackedInt32Array() ## the same for its traffic
var ramps := {} ## block -> ramp cells
var way_links := 0 ## map sides the motorway reaches
var towns := [] ## names of the neighbours, one per map side in the order of STEP
var treaties := {} ## number of a connection -> key of TREATIES; its map side is number % 4
var doors := {} ## number of a connection -> its first cell, for all that are open now
var door_of := {} ## cell on the edge -> number of its connection
var spots := {} ## number -> where it was last seen, so that it keeps its name
var joined := [false, false, false, false] ## a road, rail or motorway leaves the map on this side
var mood := PackedInt32Array() ## what the buildings around do to the land value, per 2 x 2 block
var history := []
var redo_stack := []
var fresh := {} ## anchors with a new building, the view lets them rise
var flow := Flow.new() ## ways through the streets
var trash := PackedByteArray() ## per building: rubbish on the pavement, 0 to 100
var litter := 0.0 ## share of the homes that sit in it
var litter_at := -1
var haul := PackedInt32Array() ## per road cell: how far a dustcart drives to get here plus one, 0 = never
var haul_max := HAUL ## houses beyond this wait, the carts are full
var lane := PackedByteArray() ## 1-4 one way towards STEP[n - 1], 8 bus lane
var tunnels := {} ## portal -> the other portal
var lines := [] ## {kind, name, color, stops, load}
var bare := {} ## shops without goods -> month it began
var noise := PackedInt32Array() ## per block
var soil := PackedInt32Array()
var guests := 0.0
var old_town := 0 ## houses with timber frames
var joy := 0.0 ## parties and finished tasks
var quests := []
var quest_log := {}
var wins := 0
var earned := {} ## landmark -> month its goal was reached
var marks := {} ## landmarks that stand now -> cell
var mark_prize := 0 ## the last reward for the collection
var glad := 0 ## months in a row with a happy town
var planted := 0
var party := {} ## {kind, cell, left}
var deeds := {} ## what the mayor did this month, for the newspaper
var printed := {}
var papers := []
var issue := 0 ## the newspaper counts its own time, see Life.press
var ink := 0.0 ## seconds played since the last issue
var tale := {} ## the story that is running in the newspaper
var lately := {} ## the month of the last deed of each kind, for the letters
var press := 0 ## what makes the newspaper of this city its own
var last_bridge := -1
var album := [] ## {day, people, jpg}, pictures for the time lapse

func _init(map := {}, seed_ := 0) -> void:
	if seed_: rng.seed = seed_
	else: rng.randomize()
	press = absi(rng.seed) % 1000000007 + 1
	_fit(map.get("size", 128))
	for arr in [tile, zone, stage, state, level, district, traffic, land]: arr.resize(N * N)
	anchor.resize(N * N); anchor.fill(-1); start = at(84, 88)
	for arr in [powered, wet, slope, watered, lane, trash]: arr.resize(N * N)
	for arr in [high, way_traffic, dirt, value, crime, dense, fire_cover, police_cover, mood, noise, soil]: arr.resize(M * M)
	if by_tile.is_empty():
		for k in THINGS: by_tile[THINGS[k].tile] = k
		way_kind.resize(400); way_cost.resize(400)
		for t in 400:
			way_kind[t] = 1 if is_road(t) else 2 if is_rail(t) else 0
			way_cost[t] = 4 if t == RAIL else 2 if t == AVENUE else 3 if t == MAIN else 1 if way_kind[t] else 0
	if map.has("corner"):
		corner = map.corner.duplicate(); wet = map.wet.duplicate()
		for i in N * N: tile[i] = map.tree[i] + 5 if map.tree[i] else 0
	elif map:
		for a in N:
			for b in N:
				var i := a * N + b
				land[i] = int(map.LAND[a][b]); wet[i] = 1 if int(map.WATER[a][b]) > 0 else 0
				slope[i] = 1 if int(map.XTER[a][b]) == 1 else 0
				var t := int(map.BAUM[a][b]); tile[i] = t + 5 if t else 0
	for n in ["Altstadt", "Nordviertel", "Südviertel", "Hafenviertel", "Neustadt"]: districts.append({"name": n, "quiet": false, "relief": false})
	_name_towns()
	if map.has("corner"): _shape(range(N * N)); _find_start()
	else: _corners()
	_environment()

func _name_towns() -> void:
	var all := TOWNS.duplicate(); towns = []
	for k in 4: towns.append(all.pop_at(rng.randi_range(0, all.size() - 1)))

func _fit(n: int) -> void: # helpers that are worked out again after loading
	N = n; M = n / 2
	for arr in [hub, goals, links, bus_near, calm, haul]: arr.resize(N * N)

## Best flat spot near the middle, with water not far away.
func _find_start() -> void:
	var best := -INF; var f := N / 128.0; var step := maxi(1, int(4 * f))
	for a in range(int(20 * f), int(108 * f) + 1, step):
		for b in range(int(20 * f), int(108 * f) + 1, step):
			var good := 0.0; var h := land[at(a, b)]; var shore := 0
			for x in range(-10, 11, 2):
				for y in range(-10, 11, 2):
					var j := at(a + x, b + y); good += 1 if not wet[j] and not slope[j] and land[j] == h else 0; shore = 1 if wet[j] else shore
			good += shore * 8 - (absi(a - 70 * f) + absi(b - 70 * f)) * .12 / f
			if good > best: best = good; start = at(a, b)

func _shape(cells: Array) -> void: # flat or sloped, from the corner heights
	for i in cells:
		var c: int = i / N * (N + 1) + i % N; var lo := mini(mini(corner[c], corner[c + 1]), mini(corner[c + N + 1], corner[c + N + 2])); var hi := maxi(maxi(corner[c], corner[c + 1]), maxi(corner[c + N + 1], corner[c + N + 2]))
		land[i] = lo; slope[i] = 1 if hi > lo else 0

func _corners() -> void: # for maps and old saves that only know heights per cell
	corner.resize((N + 1) * (N + 1))
	for a in N + 1:
		for b in N + 1:
			var flat := -1; var any := 0
			for j in [at(a - 1, b - 1), at(a - 1, b), at(a, b - 1), at(a, b)]:
				if j < 0: continue
				any = maxi(any, land[j])
				if not slope[j]: flat = maxi(flat, land[j])
			corner[a * (N + 1) + b] = flat if flat >= 0 else any
	for i in N * N:
		if wet[i]:
			for c in _corner_ids(i): corner[c] = land[i]
	_shape(range(N * N))
func _corner_ids(i: int) -> Array: var c := i / N * (N + 1) + i % N; return [c, c + 1, c + N + 1, c + N + 2]
func corners_of(i: int) -> Array: # order: back, right, front, left
	if not slope[i]: return [land[i], land[i], land[i], land[i]]
	var c := i / N * (N + 1) + i % N; return [corner[c], corner[c + N + 1], corner[c + N + 2], corner[c + 1]]
## Lowest and highest ground below a footprint; a building stands on the highest point.
func ground(o: int, s: int) -> Vector2i:
	if s == 1 and not slope[o]: return Vector2i(land[o], land[o])
	var lo := 99; var hi := 0
	for x in s:
		for y in s:
			var j := o + x * N + y
			if slope[j]:
				for h in corners_of(j): lo = mini(lo, h); hi = maxi(hi, h)
			else: lo = mini(lo, land[j]); hi = maxi(hi, land[j])
	return Vector2i(lo, hi)

static func at(a: int, b: int) -> int: return a * N + b if a >= 0 and b >= 0 and a < N and b < N else -1
static func is_road(t: int) -> bool: return t == ROAD or t == AVENUE or t == CROSS_A or t == CROSS_B or t >= RAMP and t <= MAIN and t != ROUND + 4
static func is_street(t: int) -> bool: return t == ROAD or t == AVENUE or t == QUIET or t == MAIN ## a plain piece that can be turned into another kind
static func is_round(t: int) -> bool: return t >= ROUND and t < ROUND + 9
static func is_ramp(t: int) -> bool: return t >= RAMP and t < RAMP + 4
static func is_tunnel(t: int) -> bool: return t >= TUNNEL and t < TUNNEL + 4
static func is_gate(t: int) -> bool: return is_ramp(t) or is_tunnel(t) ## only open on one side
func heading(i: int) -> int: return tile[i] - (TUNNEL if tile[i] >= TUNNEL else RAMP)
func look(i: int) -> String: return districts[district[i] - 1].get("look", "") if district[i] else ""
static func block(i: int) -> int: return (i / N >> 1) * M + (i % N >> 1)
static func block_cells(k: int) -> Array: var o := k / M * 2 * N + k % M * 2; return [o, o + 1, o + N, o + N + 1]
static func step(i: int, d: int) -> int: return at(i / N + STEP[d].x, i % N + STEP[d].y)
static func step_block(k: int, d: int) -> int: var x: int = k / M + STEP[d].x; var y: int = k % M + STEP[d].y; return x * M + y if x >= 0 and y >= 0 and x < M and y < M else -1
func over(i: int) -> bool: return high[block(i)] > 0
func foot(i: int) -> int: return step(i, heading(i) ^ 1) ## the road cell a ramp or tunnel starts from
## Does the way on cell i lead on in direction d? Ramps only open at their foot.
func linked(i: int, d: int) -> bool:
	var j := step(i, d)
	return j >= 0 and is_road(tile[j]) and (not is_gate(tile[i]) or foot(i) == j) and (not is_gate(tile[j]) or foot(j) == i) and _ring_opens(i, d) and _ring_opens(j, d ^ 1)
## A roundabout only opens in the middle of its four sides.
func _ring_opens(i: int, d: int) -> bool:
	if not is_round(tile[i]): return true
	var t := tile[i] - ROUND; var x := t / 3 - 1; var y := t % 3 - 1; var p: int = x + STEP[d].x; var q: int = y + STEP[d].y
	return (p != 0 or q != 0) if absi(p) < 2 and absi(q) < 2 else x == 0 or y == 0
func ring(i: int) -> Array: var t := tile[i] - ROUND; var o := i - t / 3 * N - t % 3; return range(9).map(func(k): return o + k / 3 * N + k % 3)
## Height of the motorway above cell corner (x, y): always well above the land around it.
func deck(x: int, y: int) -> float:
	var h := 0
	for a in range(maxi(0, x - 1), mini(N, x + 1) + 1):
		for b in range(maxi(0, y - 1), mini(N, y + 1) + 1): h = maxi(h, corner[a * (N + 1) + b])
	return h + .9
static func is_rail(t: int) -> bool: return t >= RAIL and t <= CROSS_B
static func is_rubble(t: int) -> bool: return t >= 1 and t <= 4
static func is_tree(t: int) -> bool: return t >= 6 and t <= 12
static func kind_of(z: int) -> int: return z - 7 if z > 6 else (z - 1) >> 1 if z else -1
static func grade_of(z: int) -> int: return 1 if z > 6 else 0 if z % 2 else 2
static func zone_for(k: int, grade := 0) -> int: return [1, 7, 2][grade] if k == 0 else [0, 3, 5, 10][k]
func zone_open(z: int) -> bool: return is_open(z)
func is_open(k) -> bool: return all_unlocked or opened.has(k) or not _steps().has(k)
static func _steps() -> Dictionary:
	if step_of.is_empty():
		for n in STEPS.size(): for k in STEPS[n][2]: step_of[k] = n
	return step_of
func goal_met(g: String) -> bool:
	match g:
		"school", "college": return counts.get(g, 0) > 0
		"supply": return stat.get("all", 0) > 0 and minf(stat.lit, stat.wet) >= stat.all * .9
		"happy": return content >= 12
	return true
func goal_text(g: String) -> String:
	if g == "happy": return GOALS.happy % HAPPY + (" (%d von 12 Monaten)" % mini(content, 12))
	if g == "supply" and stat.get("all", 0): return GOALS.supply + " (jetzt %d %%)" % int(100.0 * minf(stat.lit, stat.wet) / stat.all)
	return GOALS.get(g, "")
## Why something is still closed: how many people it needs and what else.
func lock_note(k) -> String:
	var s: Array = STEPS[_steps()[k]]; var short: bool = residents() < s[0]
	var out := "Ab %s Einwohnern" % _dots(s[0]) if short else ""
	if s[1] and not goal_met(s[1]): out += (". " if out else "") + "Ziel: " + goal_text(s[1])
	return out if out else "Kommt im nächsten Monat"
static func _dots(n: int) -> String: return "%d.%03d" % [n / 1000, n % 1000] if n >= 1000 else str(n)
func _open_steps() -> void:
	content = content + 1 if approval >= HAPPY and residents() >= 500 else 0
	for s in STEPS:
		if residents() < s[0] or s[2].all(func(k): return opened.has(k)): continue
		if not goal_met(s[1]):
			if not all_unlocked: say("goal_" + s[1], "%s: Dafür fehlt noch ein Ziel. %s." % [s[3], goal_text(s[1])], -1, 12)
			continue
		for k in s[2]: opened[k] = true
		if not all_unlocked: say("open_%d" % s[0], "Neu freigeschaltet: %s." % s[3], -1, 1)
func want(z: int) -> float: return wish[grade_of(z)] if kind_of(z) == 0 else demand[kind_of(z)] ## demand for this area, -2000 to 2000
func jobs() -> int: return units[1] + units[2] + units[3]
func kind(i: int) -> int: var z := zone[i]; return z - 7 if z > 6 else (z - 1) >> 1 if z else -1
func grade(i: int) -> int: return mini(grade_of(zone[i]), 1) if district[i] and districts[district[i] - 1].quiet else grade_of(zone[i])
func crowd(o: int) -> int: return 2 if stage[o] == 1 and grade_of(zone[o]) else UNITS[stage[o]] ## people or jobs in the building on o, in tens
func has_building(i: int) -> bool: return anchor[i] >= 0
func side(i: int) -> int:
	if stage[i] > 0: return SIDE[stage[i]]
	var k := thing_at(i)
	return THINGS[k].size if k else 1
## What people call this building: real places in the ready-made cities have their own name.
func name_at(i: int) -> String:
	var k := thing_at(i); var q = names.get(anchor[i]) if k else null
	return q[1] if q and q[0] == k else THINGS[k].name if k else ""
func thing_at(i: int) -> String:
	return by_tile.get(tile[i], "")
func month() -> int: return day / 25
func rank() -> String: return MILESTONES[mini(reached, MILESTONES.size()) - 1][1] if reached else "Gründung"
func residents() -> int: return units[0] * 10 + arc_people
func fund(k: String) -> float: return funds[k] / 100.0
func law(k: String) -> bool: return laws.get(k, false)
func has(k: String) -> bool:
	if THINGS.has(k) and THINGS[k].has("gift"): return all_unlocked or units[0] * 10 >= THINGS[k].gift
	if Marks.ALL.has(k): return all_unlocked or earned.has(k)
	return all_unlocked or is_open(k) and (not UNLOCKS.has(k) or unlocked.has(k))
func roll() -> int: return rng.randi_range(0, 32767)
func say(key: String, text: String, cell := -1, pause := 12) -> void:
	if said.has(key) and month() - said[key] < pause: return
	said[key] = month(); feed.push_front({"key": key, "text": text, "cell": cell, "day": day})
	if feed.size() > 40: feed.pop_back()

# --- time ---------------------------------------------------------------

func tick() -> void:
	while not tick_some(): pass

const LONG := {0: ["_month_start", "_weigh"], 20: ["_freight", "_people"], 23: ["_mend", "_chance", "_tidy"], 24: ["_hints", "_talk"]}
func _weigh() -> void: flow.weigh(self)
## A whole day on small maps. On the biggest one growing takes long, so such a day comes in five parts. True when it is over.
var _part := 0
func tick_some() -> bool:
	var d := day % 25; var grows := d >= 3 and d <= 18; var cut := grows and N > 128
	if cut and _part:
		_grow(d - 3, _part - 1, 4); _part += 1
		if _part < 5: return false
		_part = 0; _evening(d); return true
	if N > 128 and LONG.has(d) and not grows: # other long days of the biggest map
		call(LONG[d][_part]); _part += 1
		if _part < LONG[d].size(): return false
		_part = 0; _evening(d); return true
	match d:
		0: _month_start(); flow.weigh(self)
		1: _power()
		2: _scan(0)
		3: _scan(1)
		4: _smooth()
		5: _water()
		19:
			for i in N * N:
				if traffic[i]: traffic[i] = traffic[i] * 3 / 4
			for k in M * M:
				if way_traffic[k]: way_traffic[k] = way_traffic[k] * 3 / 4
		20: _freight(); _people()
		21: _census()
		22: _milestones(); _open_steps(); _echo(); Life.month(self)
		23: _mend(); _chance(); _tidy()
		24: _voices()
	if cut: _part = 1; return false
	if grows: _grow(d - 3)
	_evening(d); return true
func _evening(d: int) -> void:
	if d >= 3 and d <= 18: flow.commute(self); flow.deliver(self, d); flow.collect(self)
	if d == 19: _haul_start()
	if _buckets: _haul_on()
	if fires: _burn()
	if storm: _storm_step()
	day += 1

func rule(n: int) -> float: return LEVELS[game_level][n]
func begin(l: String) -> void:
	game_level = l; money = RICH if rich else LEVELS[l][1]; loans = [3] if l == "hard" and not rich else [] # hard starts with borrowed money

## The town is paid every month, a twelfth of the yearly sum.
func _month_start() -> void:
	if day == 0: return
	if rich: money = RICH; purse = 0.0; year_sum = 0; return
	purse += forecast().total / 12.0; var whole := int(purse); purse -= whole; money += whole; year_sum += whole
	if month() % 12 == 0: say("year", "Jahresabschluss: %+d $." % year_sum, -1, 1); year_sum = 0
	var stuck := money < 0 or power_max == 0 and money < 2000 and residents() > 0
	if stuck and month() > 6 and aid < rule(7): aid += 1; money = maxi(money, 0) + 6000; say("aid", "Das Land hilft dir mit 6.000 $.%s" % (" Mehr Hilfe gibt es nicht." if aid >= rule(7) else ""), -1, 0)
	elif money < 0: say("debt", "Die Stadtkasse ist leer. Erhöhe Steuern, spare oder leihe Geld.", -1, 6)
	broke = broke or money < BROKE

func fresh_start() -> void: money = 5000; loans.clear(); broke = false; purse = 0.0
func law_money(k: String) -> int:
	var sum := 0.0
	for n in 4: sum += units[n] * 10.0 / 75.0 * LAWS[k][2][n if n < 3 else 1]
	return int(sum * rule(3))
func tax_money(k: int) -> int: return int((units[k] - units_relief[k] * .5 + (arc_people / 30.0 if k == 0 else 0.0)) * 10.0 / 75.0 * tax[k] * rule(3))

func forecast() -> Dictionary:
	var income := 0; var laws_sum := 0
	for k in 4: income += tax_money(k)
	for l in laws:
		if laws[l]: laws_sum += law_money(l)
	var roads := 0; var services := {}
	for f in FUNDS: services[f] = 0
	for i in N * N:
		var t := tile[i]
		if not t: continue
		if way_cost[t]: roads += 5 if wet[i] else way_cost[t]
		elif not stage[i] and anchor[i] == i:
			var th: Dictionary = THINGS.get(thing_at(i), {})
			if th.has("upkeep"): services[th.fund] += th.upkeep * (1 + .5 * level[i])
	for k in M * M:
		if high[k]: roads += 8
	for l in lines: services.transit += l.stops.size() * Flow.KINDS[l.kind].upkeep
	var town := int(maxf(0, residents() - 10000) / 1000.0 * CITY_COST); var trade := int(-1.0 * power_trade if power_trade > 0 else -.25 * power_trade); var interest := 0
	for l in loans: interest += 100 * l
	var out := {"tax": income, "laws": laws_sum, "roads": -roads / 10, "trade": trade, "goods": goods_money(), "guests": Life.money(self), "city": -town, "loans": -interest}
	for f in FUNDS: out[f] = -int(services[f] * fund(f) * (.67 if f == "transit" and marks.has("eye") else .9 if f != "transit" and marks.has("bigben") else 1.0))
	var total := 0
	for k in out: total += out[k]
	out.total = total
	return out

const CITY_COST := 200 ## a big town costs this much per year for every 1,000 people above 10,000
func can_borrow() -> bool: return loans.size() < mini(20, 2 + residents() / 2000)
func next_interest() -> int: return int(rule(6)) + loans.size() / 2
func borrow() -> bool:
	if not can_borrow(): return false
	loans.append(next_interest()); money += 10000; return true
func repay() -> bool:
	if loans.is_empty() or money < 10000: return false
	loans.pop_front(); money -= 10000; return true

# --- power --------------------------------------------------------------

func _gate(i: int) -> bool: return _on_edge(i) and (is_road(tile[i]) or over(i))

func supply(i: int) -> int:
	var k := thing_at(i)
	if not k or not THINGS[k].has("power"): return 0
	var p: int = THINGS[k].power
	if k == "burn": p = int(p * clampf(units[0] * 10 / 25000.0 / maxf(counts.get("burn", 1), 1), .1, 1)) # it burns what the town throws away
	if k == "wind": p = clampi((rng.randi_range(0, 12) + land[i] * 2) * 3 / 2, 0, 54)
	p = (p + p / 2 * level[i]) * (13 if law("saving") else 12) / 12
	if k == "wind" and marks.has("windmuehle"): p = p * 5 / 4
	return p * 11 / 10 if marks.has("atomium") else p

func _power() -> void:
	var before := powered.duplicate()
	powered.fill(0); power_use = 0; power_max = 0; power_trade = 0; edge_road = false
	if goals_dirty: _find_goals()
	var n := N; var size := n * n; var open := _wires(false); var starts := []; var through := not tunnels.is_empty()
	for i in size:
		if anchor[i] == i and stage[i] == 0 and supply(i) > 0: starts.append(i)
	var gates := []
	for e in n:
		for i in [e, size - n + e, e * n, e * n + n - 1]:
			if _gate(i): gates.append(i)
	edge_road = gates.size() > 0
	if has("trade"): starts.append_array(gates) # an outside road can feed a net without any plant
	for s in starts:
		if not open[s]: continue
		var queue := PackedInt32Array([s]); open[s] = 0; var head := 0; var cap := 0; var outside := false; var need := 0
		while head < queue.size():
			var i := queue[head]; head += 1; var b := i % n; var o := anchor[i]
			if o >= 0:
				need += NEED[stage[i]]
				if o == i and stage[i] == 0: cap += supply(i)
			if b == 0 or b == n - 1 or i < n or i >= size - n: outside = outside or _gate(i)
			if i < size - n and open[i + n]: open[i + n] = 0; queue.append(i + n)
			if i >= n and open[i - n]: open[i - n] = 0; queue.append(i - n)
			if b < n - 1 and open[i + 1]: open[i + 1] = 0; queue.append(i + 1)
			if b and open[i - 1]: open[i - 1] = 0; queue.append(i - 1)
			if through and tunnels.has(i) and open[tunnels[i]]: open[tunnels[i]] = 0; queue.append(tunnels[i])
		var limit := cap; outside = outside and has("trade")
		if outside:
			if need > cap: var buy := mini(need - cap, 1200); power_trade += buy; limit += buy
			else: power_trade -= mini(cap - need, 400)
		power_max += cap; var used := 0; var alone := true
		for i in queue:
			if stage[i]: alone = false
			if anchor[i] >= 0:
				if used + NEED[stage[i]] > limit: continue
				used += NEED[stage[i]]
			if used < limit or anchor[i] >= 0 or outside: powered[i] = 1
		power_use += used
		if alone and cap > 0 and reached > 1: say("lonely", "Dieses Kraftwerk versorgt niemanden. Verbinde es über eine Straße mit der Stadt.", s, 12)
		if need > limit: say("short", "Der Strom reicht nicht. Baue ein Kraftwerk oder baue eins aus.", s, 6)
		elif cap > 0 and need > cap * .9 and not outside: say("tight", "Kraftwerke zu 90 % ausgelastet.", s, 12)
	for i in N * N:
		if before[i] != powered[i] and anchor[i] >= 0: changed.get_or_add(i, false)

## Cells that carry power, or water.
func _wires(water: bool) -> PackedByteArray:
	var out := PackedByteArray(); out.resize(N * N)
	for i in out.size():
		if anchor[i] >= 0 or zone[i]: out[i] = 1; continue
		var t := tile[i]
		if t and (way_kind[t] == 1 or t == LINE and not water): out[i] = 1
	for k in M * M:
		if high[k]:
			for i in block_cells(k):
				if tile[i] != LINE: out[i] = 1
	return out

var idle_water := -1 ## a pump or tower that reaches no house
## Water runs below roads and buildings, so it needs no pipes of its own.
func water_supply(i: int) -> int:
	match tile[i]:
		235: return 300
		220:
			if not powered[i]: return 0
			var near := 0
			for x in range(-1, 2):
				for y in range(-1, 2):
					var j := at(i / N + x, i % N + y)
					if j >= 0 and wet[j]: near += 1
			return 75 + 30 * mini(near, 8)
	return 0

func _water() -> void:
	watered.fill(0); water_use = 0; water_max = 0; idle_water = -1
	var n := N; var size := n * n; var starts := []
	for i in size:
		if anchor[i] == i and stage[i] == 0 and water_supply(i) > 0: starts.append(i)
	if starts.is_empty(): return
	var open := _wires(true); var through := not tunnels.is_empty()
	for s in starts:
		if not open[s]: continue
		var queue := PackedInt32Array([s]); open[s] = 0; var head := 0; var cap := 0
		while head < queue.size():
			var i := queue[head]; head += 1; var b := i % n
			if anchor[i] == i and stage[i] == 0: cap += water_supply(i)
			if i < size - n and open[i + n]: open[i + n] = 0; queue.append(i + n)
			if i >= n and open[i - n]: open[i - n] = 0; queue.append(i - n)
			if b < n - 1 and open[i + 1]: open[i + 1] = 0; queue.append(i + 1)
			if b and open[i - 1]: open[i - 1] = 0; queue.append(i - 1)
			if through and tunnels.has(i) and open[tunnels[i]]: open[tunnels[i]] = 0; queue.append(tunnels[i])
		water_max += cap; var used := 0; var alone := true
		for i in queue:
			if stage[i]: alone = false
			if anchor[i] >= 0:
				if used >= cap: continue
				used += 1
			watered[i] = 1
		water_use += used
		if alone: idle_water = s

## Map side a cell lies on, in the order of STEP, -1 inside the map.
static func border(i: int) -> int: return 0 if i / N == N - 1 else 1 if i / N == 0 else 2 if i % N == 0 else 3 if i % N == N - 1 else -1
func exit_at(i: int) -> bool: return is_road(tile[i]) or is_rail(tile[i]) or over(i)
func deal_at(i: int) -> bool: return treaties.has(door_of.get(i, -1))
## First cell of a plan that opens a new way to a neighbour without a treaty, or -1.
func new_exit(p: Dictionary) -> int:
	if not STREETS.has(p.tool) and p.tool not in ["rail", "highway", "grid"]: return -1
	for i in p.cells:
		if border(i) < 0 or not exit_at(i): continue
		if not door_of.has(i): find_exits()
		if not treaties.has(door_of[i]): return i
	return -1
## Every road, rail or motorway that leaves the map is a connection of its own, as many per side as you like.
func find_exits() -> void:
	joined = [false, false, false, false]; doors = {}; door_of = {}
	for d in 4:
		var groups := []; var end := -9
		for e in N:
			var i: int = [(N - 1) * N + e, e, e * N, e * N + N - 1][d]
			if not exit_at(i): continue
			if e - end > 1: groups.append(PackedInt32Array())
			groups[-1].append(i); end = e
		if groups.is_empty(): continue
		joined[d] = true; var known := treaties.keys().filter(func(q): return q % 4 == d)
		for q in spots: if q % 4 == d and q not in known: known.append(q)
		var left := []
		for g in groups: # the ones we know stay what they are
			var found := -1
			for q in known: if not doors.has(q) and spots.get(q, -1) in g: found = q; break
			if found >= 0: _open_door(found, g)
			else: left.append(g)
		for g in left: # a treaty whose road is gone moves to the next new road, else a new neighbour
			var q := d
			for k in known: if treaties.has(k) and not doors.has(k): q = k; break
			while doors.has(q): q += 4
			_open_door(q, g)
func _open_door(q: int, g: PackedInt32Array) -> void:
	doors[q] = spots[q] if spots.get(q, -1) in g else g[0]; spots[q] = doors[q]
	for i in g: door_of[i] = q
	while towns.size() <= q: # names for further neighbours
		var free := TOWNS.filter(func(n): return n not in towns); towns.append(free[(towns.size() * 7) % free.size()] if free else "Neu-" + TOWNS[towns.size() % TOWNS.size()])
func sign_treaty(d: int, k: String) -> bool:
	if not treaties.has(d):
		if money < TREATY_PRICE: return false
		money -= TREATY_PRICE; say("deal%d" % d, "%s ist jetzt dein Partner: %s." % [towns[d], TREATIES[k][0]], -1, 0)
	treaties[d] = k; find_exits(); return true
func deals(k: String) -> float: # treaties of this kind with an open road; from the fifth on each one brings a little less
	var n := 0; var all := 0
	for d in treaties: if doors.has(d): all += 1; n += 1 if not k or treaties[d] == k else 0
	return n if all < 5 else n * (4 + 4 * (1 - pow(.85, all - 4))) / all
func goods_money() -> int: return int(deals("goods") * (1.5 if marks.has("elphi") else 1.0) * (100 + mini((units[1] + units[2]) * 3 / 10, 2000)))

func _on_edge(i: int) -> bool: return i / N == 0 or i / N == N - 1 or i % N == 0 or i % N == N - 1

# --- environment --------------------------------------------------------

var _w := {}
func _environment() -> void: _scan(0); _scan(1); _smooth()

## Collects what the coarse maps need, half of the city at a time.
func _scan(half: int) -> void:
	if half == 0 or _w.is_empty(): _scan_start()
	var raw: PackedInt32Array = _w.raw; var base: PackedInt32Array = _w.base; var dn: PackedInt32Array = _w.dn; var kinds: PackedInt32Array = _w.kinds; var ruin_: PackedInt32Array = _w.ruin; var police: PackedInt32Array = _w.police; var guard: PackedInt32Array = _w.guard; var feel: PackedInt32Array = _w.mood; var loud: PackedInt32Array = _w.loud; var soft: PackedInt32Array = _w.soft; var mute: PackedInt32Array = _w.mute; var filth: PackedInt32Array = _w.filth
	var sx: float = _w.sx; var sy: float = _w.sy; var cnt: int = _w.cnt; var jail := 1.0 + .25 * mini(counts.get("prison", 0), 4); var n := N; var m := M; var rel := eq > 100
	for i in range(half * n * n / 2, (half + 1) * n * n / 2):
		var a := i / n; var b := i % n; var c := (a >> 1) * m + (b >> 1); var t := tile[i]; var s := anchor[i]
		if s >= 0:
			sx += a; sy += b; cnt += 1; base[c] += 6 if watered[i] else 0
			var st := stage[s]
			if st:
				if state[s] == OK:
					dn[c] += crowd(s) * 8 / (SIDE[st] * SIDE[st])
					var kd := kind(i)
					if kd == 2: raw[c] += int(st * 6 * (.75 if rel else 1.0) * (.6 if look(i) == "oeko" else 1.0)); loud[c] += 4 + st * 4; filth[c] += 8 + st * 8
					elif kd: mute[c] += 1
					if trash[s] >= 50: base[c] -= 5; raw[c] += 2
				elif state[s] == ABANDONED: ruin_[c] = 1
			else:
				if by_tile.has(t): var id: String = by_tile[t]; raw[c] += THINGS[id].get("dirt", 0); loud[c] += LOUD.get(id, 0); filth[c] += FILTH.get(id, 0)
				if s == i and by_tile.has(t) and MOOD.has(by_tile[t]): _feel(feel, a, b, by_tile[t])
				if t == 213 or t == 218: base[c] += 40
				if s == i and t == 210: _spread(police, a, b, int((250 + 125 * level[i]) / (1 if powered[i] else 2) * fund("police") * jail))
				if s == i and t == 211: _spread(guard, a, b, int((250 + 125 * level[i]) / (1 if powered[i] else 2) * fund("fire")))
			if wet[i] or slope[i]: base[c] += 12
		else:
			if traffic[i]: raw[c] += traffic[i] / (3 if t == MAIN else 10 if t == AVENUE or t == QUIET or is_round(t) else 5); loud[c] += traffic[i] / (2 if t == MAIN else 10 if t == QUIET else 4)
			if wet[i]: base[c] += 12
			elif t == AVENUE: base[c] += 12
			elif t == QUIET: base[c] += 16
			elif t >= ROAD and is_road(t): base[c] += 12 if slope[i] else 0
			elif is_tree(t) or t == PARK: base[c] += 20; soft[c] += 1
			elif t == RAIL: base[c] += 4; loud[c] += 7
			elif is_rubble(t): base[c] -= 20
			else: base[c] += 12 if slope[i] else 4
		if zone[i]: kinds[c] = kind(i) + 1
	_w.sx = sx; _w.sy = sy; _w.cnt = cnt
	if half == 0: return
	if law("watch"):
		for c in m * m: police[c] += 24
	if law("volunteer"):
		for c in m * m: guard[c] += 40
	fire_cover = guard; police_cover = police; mood = feel; _w.ca = sx / maxi(cnt, 1); _w.cb = sy / maxi(cnt, 1); _w.done = true

func _scan_start() -> void:
	_w = {"sx": 0.0, "sy": 0.0, "cnt": 0}
	for k in ["raw", "base", "dn", "kinds", "ruin", "police", "guard", "mood", "loud", "soft", "mute", "filth"]: var arr := PackedInt32Array(); arr.resize(M * M); _w[k] = arr
	for c in M * M:
		if high[c]: _w.raw[c] += way_traffic[c] / 8; _w.base[c] -= 10; _w.loud[c] += 20 + way_traffic[c] / 3

func _smooth() -> void:
	if not _w.has("done"): _scan(0); _scan(1)
	var raw: PackedInt32Array = _w.raw; var base: PackedInt32Array = _w.base; var dn: PackedInt32Array = _w.dn; var kinds: PackedInt32Array = _w.kinds; var ruin: PackedInt32Array = _w.ruin; var police: PackedInt32Array = _w.police
	var cnt: int = _w.cnt; var ca: float = _w.ca; var cb: float = _w.cb; var nd := PackedInt32Array(); nd.resize(M * M); var nv := nd.duplicate(); var nc := nd.duplicate()
	var less := (1 if law("green") else 0) + (1 if water_use and counts.get("clean", 0) * 2000 >= water_use else 0) + (1 if litter < .05 and residents() > 0 and (counts.has("dump") or counts.has("burn")) else 0); var soft: PackedInt32Array = _w.soft
	for c in M * M: raw[c] += dirt[c]
	var m := M; var old := dirt; var was := crime
	for x in m:
		for y in m:
			var c := x * m + y; var around := 0; var ab := 0; var n := 0
			if x < m - 1: around += old[c + m]; ab += base[c + m]; n += 1
			if x > 0: around += old[c - m]; ab += base[c - m]; n += 1
			if y < m - 1: around += old[c + 1]; ab += base[c + 1]; n += 1
			if y > 0: around += old[c - 1]; ab += base[c - 1]; n += 1
			nd[c] = mini(255, (2 * raw[c] + around) / (4 + n + less + (1 if soft[c] > 1 else 0)))
			var near := maxf(0, 90 - 1.5 * Vector2(x * 2 - ca, y * 2 - cb).length()) if cnt else 0.0
			var v := (base[c] + ab) / (1.0 + n) * 1.4
			match kinds[c]:
				1: v += near / 2 - nd[c] / 5.0 - was[c] / 3.0 + (21 if dn[c] < 40 else 0)
				2, 4: v += near - nd[c] / 4.0 - was[c] / 3.0 + dn[c] / 3.0
				3: v += near / 4 - nd[c] / 16.0 - was[c] / 4.0 + (21 if dn[c] > 60 else 0)
				_: v += near / 2 - nd[c] / 5.0
			if kinds[c] != 3: v += clampi(mood[c], -40, 30)
			if kinds[c] == 1: v -= maxi(0, noise[c] - 45) / 6.0 + soil[c] / 8.0
			if ruin[c]: v /= 2
			nv[c] = clampi(int(v), 0, 255); nc[c] = clampi(dn[c] - police[c] / 2 - nv[c] / 4 + (16 if law("gambling") and dn[c] else 0), 0, 255)
	dirt = nd; value = nv; dense = dn
	var row := nc.duplicate() # 3 x 3 mean, one axis after the other
	for c in m * m: var y := c % m; row[c] = nc[c] + (nc[c - 1] if y else 0) + (nc[c + 1] if y < m - 1 else 0)
	for c in m * m:
		var x := c / m; var y := c % m
		was[c] = (row[c] + (row[c - m] if x else 0) + (row[c + m] if x < m - 1 else 0)) / ((3 if x and x < m - 1 else 2) * (3 if y and y < m - 1 else 2))
	crime = was

## Noise rolls away from its source and is swallowed by trees and thick walls. Dirt creeps into the soil and leaves it slowly.
func _echo() -> void:
	if not _w.has("done"): return
	var loud: PackedInt32Array = _w.loud; var soft: PackedInt32Array = _w.soft; var mute: PackedInt32Array = _w.mute; var filth: PackedInt32Array = _w.filth; var m := M; var out := PackedInt32Array(); out.resize(m * m); var hush := PackedFloat32Array(); hush.resize(m * m)
	for c in m * m: hush[c] = .76 - .1 * soft[c] - .07 * mute[c]; out[c] = mini(255, int(loud[c] * (1 - .07 * soft[c])))
	for way in 2:
		for e in m * m:
			var c := e if way == 0 else m * m - 1 - e; var y := c % m; var j := c - m if way == 0 else c + m; var k := c - 1 if way == 0 else c + 1; var most := 0
			if j >= 0 and j < m * m: most = out[j]
			if y > 0 if way == 0 else y < m - 1: most = maxi(most, out[k])
			if most * hush[c] > out[c]: out[c] = int(most * hush[c])
	noise = out
	for c in m * m:
		if not filth[c] and not soil[c]: continue
		var goal := mini(filth[c], 220); var gap := goal - soil[c]
		soil[c] += ceili(gap * .06) if gap > 0 else floori(gap * (.02 + .015 * soft[c]))

func _spread(map: PackedInt32Array, a: int, b: int, power: int) -> void:
	for x in range(maxi(0, a / 2 - 10), mini(M, a / 2 + 11)):
		for y in range(maxi(0, b / 2 - 10), mini(M, b / 2 + 11)):
			map[x * M + y] += int(power * maxf(0, 1 - Vector2(x - a / 2, y - b / 2).length() / 10))

func _feel(map: PackedInt32Array, a: int, b: int, k: String) -> void:
	var s: int = THINGS[k].size; var far: float = MOOD[k][0]; var much: int = MOOD[k][1]; var mid := Vector2(a + s / 2.0, b + s / 2.0); var r := int(far) / 2 + 1
	for x in range(maxi(0, int(mid.x) / 2 - r), mini(M, int(mid.x) / 2 + r + 1)):
		for y in range(maxi(0, int(mid.y) / 2 - r), mini(M, int(mid.y) / 2 + r + 1)):
			map[x * M + y] += int(much * maxf(0, 1.2 - Vector2(x * 2 + 1, y * 2 + 1).distance_to(mid) / far))

## Houses and shops around a (planned) building and what they think: [origin, 1 glad, 0 has it already, -1 angry].
func opinions(k: String, o: int, own := -1) -> Array:
	var out := []
	if not MOOD.has(k): return out
	var s: int = THINGS[k].size; var far: float = MOOD[k][0]; var mid := Vector2(o / N + s / 2.0, o % N + s / 2.0); var same := sites(k); same.erase(o); same.erase(own)
	for a in range(maxi(0, int(mid.x - far) - 1), mini(N, int(mid.x + far) + 2)):
		for b in range(maxi(0, int(mid.y - far) - 1), mini(N, int(mid.y + far) + 2)):
			var i := a * N + b
			if anchor[i] != i or not stage[i] or state[i] != OK or kind(i) == 2: continue
			var p := _middle(i)
			if p.distance_to(mid) > far: continue
			out.append([i, -1 if MOOD[k][1] < 0 else 0 if k != "park" and same.any(func(q): return _middle(q).distance_to(p) <= far) else 1])
	return out
func _middle(i: int) -> Vector2: var s := side(i) / 2.0; return Vector2(i / N + s, i % N + s)
var _sites := {}
var _sites_mark := ""
func sites(k: String) -> Array: # where buildings of this kind stand
	var mark := "%d %d %d" % [day / 25, history.size(), redo_stack.size()]
	if mark != _sites_mark:
		_sites_mark = mark; _sites = {}
		for i in N * N:
			if tile[i] and not stage[i] and (anchor[i] == i or tile[i] == PARK) and by_tile.has(tile[i]): _sites.get_or_add(by_tile[tile[i]], []).append(i)
	return _sites.get(k, []).duplicate()
func served(i: int, kinds: Array) -> bool:
	var p := _middle(i)
	for k in kinds:
		for q in sites(k):
			if _middle(q).distance_to(p) <= MOOD[k][0]: return true
	return false

## What people in this building need, as [name, 0 to 100, words], the worst first.
func needs(i: int) -> Array:
	var out := []; var o := anchor[i] if anchor[i] >= 0 else i; var k := kind(o); var jam := 0; var p := residents()
	if not stage[o] or state[o] != OK: return out
	for x in range(-2, side(o) + 2):
		for y in range(-2, side(o) + 2): var j := at(o / N + x, o % N + y); jam = maxi(jam, traffic[j] if j >= 0 else 0)
	out.append(["Strom", 100 if powered[o] else 0, "Kein Strom"]); out.append(["Wasser", 100 if watered[o] else 10, "Kein Wasser"])
	if p >= MESSY: out.append(["Müllabfuhr", 100 - trash[o], "Der Müll bleibt liegen"])
	out.append(["Sicherheit", _mark(100 - coarse(crime, o) * 1.2), "Zu viel Kriminalität"]); out.append(["Straßen", _mark(115 - jam * .7), "Zu viel Verkehr"])
	match k:
		0:
			out.append(["Arbeit", _mark(100.0 * (jobs() + 40 * deals("people")) / maxf(units[0] * .8, 1)), "Zu wenig Arbeit"]); out.append(["Saubere Luft", _mark(100 - coarse(dirt, o) * 1.2), "Schlechte Luft"]); out.append(["Ruhe", _mark(130 - coarse(noise, o)), "Zu viel Lärm"])
			if coarse(soil, o) > 25: out.append(["Boden", _mark(115 - coarse(soil, o)), "Der Boden ist verseucht"])
			if p > 500: out.append(["Schule", _mark((100 if served(o, ["school"]) else 35 if sites("school") else 5) * minf(1, .4 + .6 * counts.get("school", 0) * 8000.0 / p)), "Keine gute Schule in der Nähe"])
			if p > 1000: out.append(["Arzt", _mark((100 if served(o, ["hospital"]) else 35 if sites("hospital") else 5) * minf(1, .4 + .6 * counts.get("hospital", 0) * 10000.0 / p)), "Kein Arzt in der Nähe"])
			if p > 300: out.append(["Freizeit", 100 if served(o, ["park", "bigpark", "zoo", "stadium", "lookout", "museum", "schloss"]) else 25, "Kein Park in der Nähe"])
		1:
			out.append(["Kunden", _mark(65 + demand[1] / 25.0), "Zu wenig Kunden"])
			if p >= 500: out.append(["Waren", 15 if bare.has(o) else 100, "Keine Waren"])
		3: out.append(["Bildung", _mark(eq * .8), "Zu wenig Leute mit guter Bildung"])
		2: out.append(["Aufträge", _mark(65 + demand[2] / 25.0), "Zu wenig Aufträge"])
	out.sort_custom(func(x, y): return x[1] < y[1]); return out
func _mark(v: float) -> int: return clampi(int(v), 0, 100)

## The same for the whole city, in a fixed order.
func city_needs() -> Array:
	if stat.is_empty(): _measure()
	if not stat.all: return []
	var p := maxi(residents(), 1); var all: int = stat.all
	var out := [["Strom", 100 * int(stat.lit) / all, "Strom fehlt"], ["Wasser", 100 * int(stat.wet) / all, "Wasser fehlt"], ["Arbeit", _mark(100.0 * (jobs() + 40 * deals("people")) / maxf(units[0] * .8, 1)), "Arbeit fehlt"], ["Sicherheit", _mark(100 - stat.bad * 1.2), "zu viel Kriminalität"], ["Saubere Luft", _mark(100 - stat.smog * 1.2), "schlechte Luft"], ["Straßen", _mark(115 - stat.jam * .9), "zu viel Verkehr"]]
	if p > 500: out.append(["Bildung", _mark(eq * .7 + 45 * minf(1, counts.get("school", 0) * 8000.0 / p)), "Schulen fehlen"])
	if p >= MESSY: out.append(["Müllabfuhr", _mark(100 - litter * 150), "Müll bleibt liegen"])
	if p > 1000: out.append(["Gesundheit", _mark(health * .8 + 30 * minf(1, counts.get("hospital", 0) * 10000.0 / p)), "Ärzte fehlen"])
	if p > 300: out.append(["Freizeit", 100 if units[0] < caps[0] * .6 else _mark(250 - 250.0 * units[0] / caps[0]), "Freizeit fehlt"])
	return out
func _measure() -> void: # after loading, later _people() and _census() keep it up
	var bad := 0.0; var smog := 0.0; var n := 0; var jam := 0.0; var roads := 0; stat = {"all": 0, "lit": 0, "wet": 0}
	for c in M * M:
		if dense[c]: smog += dirt[c]; bad += crime[c]; n += 1
	for i in N * N:
		if traffic[i]: jam += traffic[i]; roads += 1
		if anchor[i] == i: _count(i)
	stat.smog = smog / maxi(n, 1); stat.bad = bad / maxi(n, 1); stat.jam = jam / maxi(roads, 1)
func _count(i: int) -> void:
	if state[i] != BUILDING and tile[i] not in DRY: stat.all += 1; stat.lit += powered[i]; stat.wet += watered[i]
var stat := {}
const DRY := [13, 200, 213, 218, 219, 220, 235, 304] ## things that do without a connection

func coarse(map: PackedInt32Array, i: int) -> int: return map[(i / N >> 1) * M + (i % N >> 1)]

# --- trips --------------------------------------------------------------

func _find_goals() -> void:
	goals.fill(0); goals_dirty = false; var n := N; var size := n * n; var reach := PackedByteArray(); reach.resize(size)
	for i in size:
		if not zone[i]: continue
		var bit := 1 << kind(i); var b := i % n; var j := i - b
		for y in range(j + maxi(0, b - 3), j + mini(n, b + 4)): reach[y] |= bit
	for i in size:
		var bits := reach[i]
		if bits:
			for j in range(i - 3 * n, i + 3 * n + 1, n):
				if j >= 0 and j < size: goals[j] |= bits

	ramps = {}; tunnels = {}; links.fill(0); var plain := PackedByteArray(); plain.resize(size); var next_to := [n, -n, -1, 1]; var ways := PackedInt32Array()
	for i in size:
		if tile[i] >= TUNNEL and tile[i] < TUNNEL + 4: # the next portal that looks back
			var d := tile[i] - TUNNEL; var j := i
			for k in 42:
				j = step(j, d)
				if j < 0: break
				if tile[j] == TUNNEL + (d ^ 1): tunnels[i] = j; break
	for i in size:
		var t := tile[i]
		if t >= ROAD and is_road(t): ways.append(i); plain[i] = 0 if is_gate(t) or is_round(t) else 1
	for i in ways:
		var a := i / n; var b := i % n
		for d in 4:
			if d == 0 and a == n - 1 or d == 1 and a == 0 or d == 2 and b == 0 or d == 3 and b == n - 1: continue
			var j: int = i + next_to[d]
			if tile[j] < ROAD: continue
			if plain[i] and plain[j]: # nearly all of them
				if lane[i] != (d ^ 1) + 1 and lane[j] != (d ^ 1) + 1: links[i] |= 1 << d
			elif is_road(tile[j]) and (not is_gate(tile[j]) or foot(j) == i) and lane[i] != (d ^ 1) + 1 and lane[j] != (d ^ 1) + 1 and _ring_opens(i, d) and _ring_opens(j, d ^ 1): links[i] |= (17 if is_ramp(tile[j]) else 1) << d
		if is_ramp(tile[i]) and over(step(i, tile[i] - RAMP)): ramps.get_or_add(block(step(i, tile[i] - RAMP)), []).append(i)
	flow.look_again(hash([ways, links, lane, high, ramps, tunnels, lines.map(func(l): return [l.kind, l.stops])]))
	hub.fill(0); nets = {}; bus_near.fill(0); calm.fill(0); rail_edge = {}
	var net_of := {}; var next_net := 2 # net 1 is the metro
	for i in N * N:
		if tile[i] == ROUND + 4:
			for x in range(maxi(0, i / N - 5), mini(N, i / N + 6)):
				for y in range(maxi(0, i % N - 5), mini(N, i % N + 6)): calm[x * N + y] = 1
		if anchor[i] != i: continue
		match tile[i]:
			302: _stop(i, 1, 1)
			236:
				var far := 9 + 4 * level[i]
				for x in range(maxi(0, i / N - far), mini(N, i / N + far + 2)):
					for y in range(maxi(0, i % N - far), mini(N, i % N + far + 2)): bus_near[x * N + y] = 1
			237:
				var net := 0; var rim := []
				for d in 2: rim.append_array([at(i / N - 1, i % N + d), at(i / N + 2, i % N + d), at(i / N + d, i % N - 1), at(i / N + d, i % N + 2)])
				for j in rim:
					if j < 0 or not is_rail(tile[j]): continue
					if not net_of.has(j):
						var queue := [j]; net_of[j] = next_net; next_net += 1
						while queue:
							var q: int = queue.pop_back()
							if _on_edge(q): rail_edge[net_of[q]] = true
							for e in [at(q / N + 1, q % N), at(q / N - 1, q % N), at(q / N, q % N + 1), at(q / N, q % N - 1)]:
								if e >= 0 and is_rail(tile[e]) and not net_of.has(e): net_of[e] = net_of[q]; queue.append(e)
					net = net_of[j]
				if net: _stop(i, net, 2)
	for l in lines.size(): # lines are nets of their own, unless rail or metro is there already
		for i in lines[l].stops: _stop(i, 1000 + l, 1, false)

func _stop(i: int, net: int, s: int, first := true) -> void:
	var cells := []
	for x in range(maxi(0, i / N - 3), mini(N, i / N + s + 3)):
		for y in range(maxi(0, i % N - 3), mini(N, i % N + s + 3)):
			if is_road(tile[x * N + y]) and (first or not hub[x * N + y]): hub[x * N + y] = net; cells.append(x * N + y)
	if cells: nets.get_or_add(net, []).append(cells)

func road_near(i: int, reach := 3) -> int:
	var a := i / N; var b := i % N
	for r in range(1, reach + 1):
		for d in range(-r, r + 1):
			for j in [at(a + r, b + d), at(a - r, b + d), at(a + d, b + r), at(a + d, b - r)]:
				if j >= 0 and is_road(tile[j]): return j
	return -1

## One random test drive, exactly like the original: no real path search.
func trip(i: int, k: int, st: int) -> bool:
	if goals_dirty: _find_goals()
	var s: int = SIDE[maxi(st, 1)]; var road := road_near(at(i / N + s / 2, i % N + s / 2), 3 if s < 3 else 4)
	if road < 0: return false
	var n := N
	if k == 0 and jobs() == 0: return true # the first settlers live off the land
	var aim: int = [14, 5, 3, 3][k]; var from := -1; var path := PackedInt32Array(); var lane := PackedInt32Array(); var rode := false; var rides := 0
	for step_ in 75 if st <= 1 else 100:
		path.append(road); var h := hub[road]
		if goals[road] & aim or (_on_edge(road) and (has("trade") or deal_at(road))) or (h and rail_edge.has(h) and has("trade")): _arrive(path, lane, st); return true
		if h and not rode and nets[h].size() > 1 and rng.randf() < .6 * fund("transit"): # change to rail or metro
			var stop: Array = nets[h].pick_random(); road = stop.pick_random(); from = -1; rode = true; riders += st * 10; continue
		if is_tunnel(tile[road]): # in on one side, out on the other
			var mouth := foot(road)
			if from == mouth and tunnels.has(road): road = tunnels[road]; from = road
			else: from = road; road = mouth
			if road < 0 or not is_road(tile[road]): return false
			continue
		if is_ramp(tile[road]):
			var low := foot(road)
			if from == low and rides < 3 and over(step(road, tile[road] - RAMP)):
				rides += 1; var out := _cruise(road, lane)
				if out == -2: _arrive(path, lane, st); return true
				if out < 0: return false
				path.append(out); road = foot(out); from = out
			else: from = road; road = low
			if road < 0 or not is_road(tile[road]): return false
			continue
		var next := PackedInt32Array(); var up := -1
		var ways := links[road]
		if ways & 1 and road + n != from: next.append(road + n)
		if ways & 2 and road - n != from: next.append(road - n)
		if ways & 8 and road + 1 != from: next.append(road + 1)
		if ways & 4 and road - 1 != from: next.append(road - 1)
		if ways > 15:
			for j in next:
				if is_ramp(tile[j]): up = j
		var last := road
		if next.is_empty():
			if from < 0: return false
			road = from
		elif up >= 0 and rides < 3 and rng.randf() < .6: road = up # drivers like the motorway
		else: road = next[rng.randi_range(0, next.size() - 1)]
		from = last
	return false

func _arrive(path: PackedInt32Array, way: PackedInt32Array, st: int) -> void:
	var at_ := {}; var way_ := PackedInt32Array() # whoever looks for the way drives in circles, only the direct part counts
	for p in path:
		if at_.has(p):
			for k in range(at_[p] + 1, way_.size()): at_.erase(way_[k])
			way_.resize(at_[p] + 1)
		else: at_[p] = way_.size(); way_.append(p)
	for p in way_:
		if rng.randf() < (.82 if calm[p] or lane[p] in [1, 2, 3, 4] else .68): continue # the rest are the commuters of Flow
		if (tile[p] == MAIN or is_round(tile[p])) and rng.randf() < .5: continue
		if not bus_near[p] or rng.randf() > .5 * fund("transit"): traffic[p] = mini(traffic[p] + maxi(st, 1), 255)
	for b in way: way_traffic[b] = mini(way_traffic[b] + maxi(st, 1), 255)

## Along the motorway from one ramp to another. Gives the ramp to leave by, -2 for the neighbours, -1 for none.
func _cruise(ramp: int, way: PackedInt32Array, leave := false) -> int:
	var b := block(step(ramp, tile[ramp] - RAMP)); var from := -1
	for n in 60:
		way.append(b)
		if (leave or has("trade") or deals("")) and (b / M in [0, M - 1] or b % M in [0, M - 1]): return -2
		var exits: Array = ramps.get(b, []).filter(func(q): return q != ramp); var next := PackedInt32Array()
		for d in 4:
			var j := step_block(b, d)
			if j >= 0 and j != from and high[j]: next.append(j)
		if exits and (next.is_empty() or rng.randf() < .4): return exits[rng.randi_range(0, exits.size() - 1)]
		if next.is_empty():
			if from < 0: return -1
			next.append(from)
		from = b; b = next[rng.randi_range(0, next.size() - 1)]
	return -1

## Goods and visitors: they drive from ramp to ramp or out of the city, more of them in a big city.
func _freight() -> void:
	if goals_dirty: _find_goals()
	var gates := []
	for b in ramps: gates.append_array(ramps[b])
	if gates.is_empty(): return
	for n in clampi((units[0] + units[1] + 2 * units[2]) / 40, 0, 60):
		var ramp: int = gates[rng.randi_range(0, gates.size() - 1)]; var lane := PackedInt32Array(); var out := _cruise(ramp, lane, true)
		if out != -1: _arrive(PackedInt32Array([ramp, foot(ramp)] if out < 0 or foot(out) < 0 else [ramp, foot(ramp), out, foot(out)]), lane, 2)

## Counts the map sides that a motorway with at least one ramp leads to.
func _count_links() -> void:
	if goals_dirty: _find_goals()
	var seen := {}; var queue := ramps.keys(); var sides := {}
	for b in queue: seen[b] = true
	while queue:
		var b: int = queue.pop_back(); var x := b / M; var y := b % M
		for e in [[x == 0, 0], [x == M - 1, 1], [y == 0, 2], [y == M - 1, 3]]:
			if e[0]: sides[e[1]] = true
		for d in 4:
			var j := step_block(b, d)
			if j >= 0 and high[j] and not seen.has(j): seen[j] = true; queue.append(j)
	way_links = sides.size()

# --- growth -------------------------------------------------------------

func _grow(phase: int, part := 0, parts := 1) -> void:
	for a in range(part * N / parts + phase / 4, (part + 1) * N / parts, 4):
		for b in range(phase % 4, N, 4):
			var i := a * N + b
			if zone[i]:
				if anchor[i] == i: _throw(i); _develop(i)
				elif anchor[i] < 0 and not wet[i] and not fires.has(i): _settle(i)

func _push(i: int) -> float: # local wish to grow, 0..4000
	var k := kind(i); var d := want(zone[i])
	if units[k] >= caps[k]: d = minf(d, 0)
	if district[i] and districts[district[i] - 1].relief: d += 400
	if k == 3 and look(i) == "tech": d += 400
	if bare and bare.has(i): d -= 700
	if trash[i] >= 85: d -= 300
	return clampf(2000 + d, 0, 4000)

## A cleared lot fills as fast as a ruin would, so tidying never costs growth. True while the lot is kept free.
func _refill(i: int) -> bool:
	var o: int = lots[i].x; var st: int = lots[i].y; var s: int = SIDE[st]; var ok: bool = lots.has(o) and zone[o] > 0 and st <= max_stage(o)
	if ok:
		for x in s:
			for y in s: var j := o + x * N + y; ok = ok and anchor[j] < 0 and lots.get(j, Vector2i.ZERO) == lots[i] and zone[j] == zone[o] and (tile[j] < 5 or is_tree(tile[j]))
	if not ok: lots.erase(i); return false
	if i == o and powered[i] and road_near(i) >= 0 and roll() < _push(i) * 15 / st and trip(i, kind(i), st):
		for x in s:
			for y in s: lots.erase(o + x * N + y)
		_put(o, st, BUILDING if st > 2 else OK)
	return true

func _settle(i: int) -> void:
	if lots.has(i) and _refill(i): return
	if not powered[i] or road_near(i) < 0 or want(zone[i]) <= 0 and units[kind(i)] > 0: return
	if roll() < _push(i) * 3 and trip(i, kind(i), 1): _put(i, 1, OK)

func _develop(i: int) -> void:
	if fires.has(i): return
	var st := stage[i]; var k := kind(i); var push := _push(i)
	var fine := powered[i] and trip(i, k, st); var decay := (4000 - push) / 2 # half the original rate, else a third of the town stands empty
	if not fine: push = 0; decay = 4000
	match state[i]:
		BUILDING:
			if roll() < 16384 / st: _put(i, st, OK)
		ABANDONED:
			if roll() < push * 15 / st: _put(i, st, OK)
		OK:
			if roll() < decay / st:
				_put(i, st, ABANDONED); say("empty", "Hier zieht jemand aus. Klicke, um den Grund zu sehen.", i, 24)
			elif st < 4 and fine and not bare.has(i) and want(zone[i]) > 0 and units[k] < caps[k] and roll() < push * 3 / (st + 1): _upgrade(i) # no overbuilding without demand
			elif st == 1 and fine and roll() < 5000 and tile[i] not in _pool(i, 1): _put(i, 1, OK) # the zone has a new density
			elif st > 1 and roll() < 5000 and (tile[i] >= 370 or look(i)) and tile[i] not in _pool(i, st): _put(i, st, OK) # the quarter has a new look

func max_stage(i: int) -> int: # homes by their density, everything else grows with the city
	var g := grade_of(zone[i]); var k := kind(i); var top: int = 1 if k == 0 and not g else 3 if k == 1 or k == 0 and g == 1 else 4
	if k: top = mini(top, 4 if all_unlocked else [1, 1, 2, 3, 4 if zone_open(2) else 3][mini(reached, 4)])
	if k != 2 and look(i) == "alt": top = mini(top, 3)
	return mini(top, 2) if district[i] and districts[district[i] - 1].quiet else top
func _pool(o: int, st: int) -> Array: # what may stand here
	if district[o] and kind(o) != 2:
		var l := look(o)
		if STYLED.has(l) and STYLED[l].size() >= st: return [376, 371] if l == "alt" and st == 1 and kind(o) else STYLED[l][st - 1]
	if kind(o): return TILES[kind(o)][0][st]
	return TILES[0][grade(o)][1] if st == 1 else TILES[0][clampi(grade(o), 1, 2) if st == 2 else 1 if st == 3 and grade_of(zone[o]) == 1 else 2][st]

func _upgrade(i: int) -> void:
	var st := stage[i] + 1
	if st > max_stage(i) or kind(i) != 2 and coarse(value, i) < LV_GATE[st]: return
	if st == 3: _put(i, 3, BUILDING); return
	var s: int = SIDE[st]; var own: int = SIDE[st - 1]; var spots := []
	for da in s - own + 1:
		for db in s - own + 1: spots.append(at(i / N - da, i % N - db) if i / N >= da and i % N >= db else -1)
	spots.shuffle()
	for o in spots:
		if o >= 0 and _fits(o, s, i, st): _put(o, st, BUILDING); return

func _fits(o: int, s: int, i: int, st: int) -> bool:
	var a := o / N; var b := o % N
	if a + s > N or b + s > N: return false
	for x in s:
		for y in s:
			var j := o + x * N + y
			if zone[j] != zone[i] or wet[j]: return false
			var q := anchor[j]
			if q < 0: continue
			if stage[q] >= st: return false
			var e: int = SIDE[stage[q]]
			if q / N < a or q % N < b or q / N + e > a + s or q % N + e > b + s: return false
	var g := ground(o, s); return g.y - g.x <= 1

func _put(o: int, st: int, sta: int) -> void:
	var s: int = SIDE[st]; var t := tile[o]; fresh[o] = true
	if sta == BUILDING: t = rng.randi_range(166, 169) if s == 2 else rng.randi_range(194, 195)
	elif sta == ABANDONED: t = t if s == 1 else (rng.randi_range(170, 173) if s == 2 else rng.randi_range(196, 197))
	else:
		var r := _pool(o, st)
		if not (s == 1 and stage[o] == 1 and anchor[o] == o and t in r): t = r[rng.randi_range(0, r.size() - 1)]
	var mess := 0
	for x in s:
		for y in s:
			var j := o + x * N + y; mess = maxi(mess, trash[j]); trash[j] = 0; tile[j] = t; anchor[j] = o; stage[j] = st; state[j] = sta; powered[j] = 1 if sta == BUILDING else powered[j]; changed.get_or_add(j, false)
	trash[o] = mess

# --- rubbish ------------------------------------------------------------

const MESSY := 1500 ## a village looks after its rubbish itself
const HAUL := 300 ## dustcarts turn back here: a street counts 2, a main street 1, a quiet lane 3, a jam up to 3 more
const CARTS := {"dump": 12000, "burn": 25000} ## people a place can work for
var _buckets := [] ## the search under way: road cells by distance
var _bucket := 0
var _haul_new := PackedInt32Array()
var _loads := PackedInt32Array() ## tens of residents per distance, for this month
var haul_known := false
var _served := false ## is there any place with a street?
var cut_off := false ## its street leads to nobody
func waste_room() -> int:
	var sum := 0.0
	for k in CARTS: for o in sites(k): sum += CARTS[k] * (1 + .5 * level[o])
	return int(sum * minf(1, fund("health")))

## Once a month the carts look for their ways through the streets, near ones first, around what is jammed.
func _haul_start() -> void:
	if goals_dirty: _find_goals()
	var room := waste_room() / 10; var some := 0; for c in _loads: some += c
	cut_off = haul_known and _served and not some; haul_max = HAUL
	if _loads.size() == HAUL + 1:
		for c in HAUL + 1:
			room -= _loads[c]
			if room < 0: haul_max = c - 1; break
	_loads.resize(HAUL + 1); _loads.fill(0); _haul_new.resize(N * N + M * M); _haul_new.fill(0); _bucket = 0; _buckets = []
	for c in HAUL + 1: _buckets.append(PackedInt32Array())
	_served = false
	for k in CARTS:
		for o in sites(k): _served = true; var r := Flow.front(self, o); if r >= 0: _buckets[0].append(r)
func _haul_on() -> void:
	var left := 6000; var size := N * N
	while _bucket <= HAUL and left > 0:
		for i in _buckets[_bucket]:
			if _haul_new[i]: continue
			_haul_new[i] = _bucket + 1; left -= 1
			if i >= size: # on the motorway
				var k: int = i - size
				for d in 4: var j := step_block(k, d); if j >= 0 and high[j]: _haul_to(size + j, 1)
				for r in ramps.get(k, []): _haul_to(r, 1)
			elif is_gate(tile[i]):
				var low := foot(i); if low >= 0: _haul_to(low, 2)
				if tunnels.has(i): var e: int = tunnels[i]; _haul_to(e, absi(e / N - i / N) + absi(e % N - i % N))
				elif is_ramp(tile[i]) and over(step(i, heading(i))): _haul_to(size + block(step(i, heading(i))), 1)
			else:
				var ways := links[i]
				for d in 4:
					if ways >> d & 1: var j: int = i + [N, -N, -1, 1][d]; var t := tile[j]; _haul_to(j, (1 if t == MAIN else 3 if t == QUIET else 2) + (3 if traffic[j] > Flow.JAM else 1 if traffic[j] > 60 else 0))
		_bucket += 1
	if _bucket > HAUL: haul = _haul_new.slice(0, size); _buckets = []; haul_known = true
func _haul_to(j: int, cost: int) -> void:
	if not _haul_new[j] and _bucket + cost <= HAUL: _buckets[_bucket + cost].append(j)

## A house puts its rubbish out every other month. Who is not reached soon has bags on the pavement.
func _throw(i: int) -> void:
	if state[i] != OK or not haul_known or (i + month()) % 2: return
	var few: bool = units[0] * 10 + arc_people < MESSY; var old := trash[i]
	if few and not old: return
	if not _served: # no place at all, nothing to look up
		if old < 100: _heap(i, old, mini(old + 16, 100) if not few else maxi(old - 80, 0))
		return
	var r := Flow.front(self, i); var c := haul[r] - 1 if r >= 0 else -1
	if c >= 0 and kind(i) == 0: _loads[c] += crowd(i) * 2
	_heap(i, old, clampi(old - 80 if few or c >= 0 and c <= haul_max else old + 16, 0, 100))
func _heap(i: int, old: int, now: int) -> void:
	trash[i] = now
	if (now >= 50) != (old >= 50) or (now >= 85) != (old >= 85): changed.get_or_add(i, false)
## For the map: 1 red, 2 yellow, 3 green, and 4 more on a building.
func trash_mark(i: int) -> int:
	var o := anchor[i]
	if o < 0: return 0 if not is_street(tile[i]) or not haul_known else 3 if haul[i] and haul[i] - 1 <= haul_max else 1
	if not stage[o]: return 0
	if trash[o] >= 50: return 5
	if residents() < MESSY and not waste_room(): return 7
	var r := Flow.front(self, o); return 7 if r >= 0 and haul[r] and haul[r] - 1 <= haul_max else 6
## Why nobody comes: no place, too little room, or no way.
func litter_note() -> String:
	var room := waste_room()
	if not room: return "Der Stadt fehlt eine Mülldeponie. Klicke hier und setze sie an den Stadtrand."
	if haul_max < HAUL: return "Die Müllabfuhr schafft nicht alles. Baue die Deponie aus oder setze eine Müllverbrennung."
	if cut_off: return "Von der Deponie führt keine Straße in die Stadt. Verbinde sie."
	return "Die Müllautos kommen hier nicht hin: zu weit weg oder zu viel Stau."

# --- demand -------------------------------------------------------------

func _census() -> void:
	var old: int = units[0]; units = [0, 0, 0, 0]; units_relief = [0, 0, 0, 0]; homes = [0, 0, 0]; var extra := 0; counts = {}; arc_people = 0; empty_homes = 0; var dirty_ := 0; litter_at = -1; riders = riders / 2; old_town = 0; var where := [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
	for l in lines: l.month = l.get("load", 0); l.load = 0
	if stat.is_empty(): _measure()
	stat.all = 0; stat.lit = 0; stat.wet = 0
	var all := 0; var lit := 0; var wet_ := 0
	for i in N * N:
		if anchor[i] != i: continue
		var t := tile[i]; var st := stage[i]
		if state[i] != BUILDING and t not in DRY: all += 1; lit += powered[i]; wet_ += watered[i]
		if st:
			var k := kind(i); var some := crowd(i)
			if state[i] == OK:
				units[k] += some; where[k].append(i)
				if t >= 370 and t < 377: old_town += 1
				if k == 0:
					homes[grade_of(zone[i])] += some
					if trash[i] >= 50:
						dirty_ += some
						if litter_at < 0 or trash[i] > trash[litter_at]: litter_at = i
				if district[i] and districts[district[i] - 1].relief: units_relief[k] += some
			elif state[i] == ABANDONED and k == 0: empty_homes += some
		elif by_tile.has(t):
			var k: String = by_tile[t]
			extra += THINGS[k].get("cap", 0) * (1.5 if level[i] else 1.0); counts[k] = counts.get(k, 0) + (1.5 if level[i] else 1)
			if THINGS[k].has("people"): arc_people += THINGS[k].people / (1 if powered[i] and watered[i] else 2)
	stat.all = all; stat.lit = lit; stat.wet = wet_
	litter = dirty_ / maxf(units[0], 1); flow.homes = where[0]; flow.shops = where[1]; flow.plants = where[2]; flow.works = where[1] + where[2] + where[3]
	var r: int = units[0]; var c: int = units[1]; var ind: int = units[2]; var off: int = units[3]
	var work := old * workers / (1.0 + jobs()); var size := (old * 10 + 50000) / 150000.0
	var goal := [(old / 50.0 + (jobs() + 40 * deals("people")) / workers) * (.94 + health / 1000.0) + (20 if old < 40 else 0), maxf((ind + off * .7) * work * size, old * .15) * (1.1 if eq > 100 else 1.0) * (1 + .15 * deals("guests")) * (1 + minf(.15, guests / (c * 20.0 + 200))), maxf(15, ind * work * rule(4)), maxf(12, old * office_share() * minf(1.2, work))]
	var bias := [(1 if law("income") else 0) - (1 if law("beauty") else 0), (1 if law("sales") else 0) - (1 if law("carnival") else 0), (1 if law("green") else 0) - (1 if law("promo") else 0), 0]
	for k in 4: demand[k] = clampf(demand[k] * .9 + 600 * (goal[k] / (1.0 + units[k]) - 1) + TAX_EFFECT[clampi(tax[k] + bias[k], 0, 20)] + mood_pull() * [1, .5, 0, .5][k] + (60 if marks.has(["torso", "arena", "", "fernsehturm"][k]) else 0), -2000, 2000)
	leisure = 1500 + extra
	if not off and not zone_open(10): demand[3] = 0.0
	_wishes()
	_count_links(); find_exits(); var near := int(500 * deals(""))
	for d in treaties:
		if not doors.has(d): say("cut%d" % d, "Der Weg nach %s ist unterbrochen. Der Vertrag ruht." % towns[d], -1, 12)
	caps = [mini(1500 + extra, 4 * c + 500), 1500 + 1500 * counts.get("airport", 0) + near + int(1000 * deals("guests")), 1500 + 1500 * counts.get("harbor", 0) + 1500 * way_links + near, 1000 + 1500 * counts.get("college", 0) + near + (1500 if marks.has("fernsehturm") else 0)]
	if r >= 1500 + extra: say("cap", "Die Leute wollen Freizeit. Baue Park, Zoo oder Stadion.", -1, 12)

## Word gets around: a happy city draws people, an unhappy one loses them. Counts like taxes, 30 % is as bad as a tax of 13 %.
var leisure := 0.0 ## people, in tens, who find enough to do here
func mood_pull() -> float: return (clampf((approval - 70) * 5.0, -200, 0) + maxf(0, approval - 85) * 3) * clampf((residents() - MESSY) / 2500.0, 0, 1) # villages forgive, from 4,000 people on it counts in full

## Offices need people who learned something.
func office_share() -> float: return clampf((eq - 50) / 180.0, .05, .4)
## Splits the wish for homes: families want a garden, the young and big cities want to live tall. Never more than a nudge, so nobody stays away for good.
func home_shares() -> Array:
	var big := clampf(residents() / 40000.0, 0, 1); var kids := share(0, 2); var young := share(4, 6); var old := share(12, 17)
	var out := [.62 - .37 * big + (kids - .2), .33 + .05 * big + (old - .2) * .8, .08 + .35 * big + (young - .22) * .8]; var all := 0.0
	for g in 3: out[g] = maxf(out[g], .06) if zone_open(zone_for(0, g)) or homes[g] else 0.0; all += out[g]
	for g in 3: out[g] /= maxf(all, .01)
	return out
func _wishes() -> void:
	var part := home_shares(); var all := maxf(homes[0] + homes[1] + homes[2], 1)
	for g in 3:
		var pull := clampf((part[g] - homes[g] / all) * 2600, -350, 900) if units[0] and part[g] else 0.0
		if pull > 0: pull *= clampf(1 + demand[0] / 800, 0, 1) # without work nobody comes, whatever the house
		wish[g] = clampf(demand[0] + pull, -2000, 2000)
## Why people want this area, or why not.
func wish_note(z: int) -> String:
	var k := kind_of(z); var d := want(z)
	if not units[0] and k != 3: return "Die ersten Siedler warten"
	if units[k] >= caps[k]: return ["Erst mehr Läden und Freizeit bauen", "Braucht einen Flughafen", "Braucht Hafen oder Autobahn", "Braucht eine Hochschule"][k]
	if d > 200: return [["Familien suchen ein Haus mit Garten", "Viele suchen eine Wohnung in der Stadt", "Junge Leute wollen hoch hinaus"][grade_of(z)], "Es gibt zu wenig Läden", "Viele suchen Arbeit", "Firmen suchen kluge Köpfe"][k]
	if k == 0 and approval < 60 and residents() >= MESSY and complaints: return "Die Leute sind unzufrieden: %s" % complaints[0]
	if k == 0: return "Es fehlt Arbeit" if demand[0] < -100 else "Davon gibt es genug"
	if k == 1: return "Es gibt genug Läden"
	return "Zu wenig Leute mit guter Bildung" if k == 3 and eq < 85 else "Es fehlen Arbeiter" if jobs() > units[0] * workers else "Davon gibt es genug"

func _milestones() -> void:
	while reached < MILESTONES.size() and residents() >= MILESTONES[reached][0]:
		var got: int = POINTS[reached]; reached += 1; points += got; money += int(rule(5)) * reached
		say("m%d" % reached, "Meilenstein: %s. %d Punkte und %d $." % [MILESTONES[reached - 1][1], got, int(rule(5)) * reached], -1, 1)

## Who comes to a new city, in percent per age group: mostly young families.
const ARRIVE := [7, 6, 4, 6, 18, 19, 14, 9, 6, 4, 3, 2, 1, 1, 0, 0, 0, 0]
func share(from: int, to: int) -> float: # part of the residents in these age groups
	var all := 0.0; var some := 0.0
	for n in ages.size(): all += ages[n]; some += ages[n] if n >= from and n <= to else 0.0
	return some / all if all else 0.0
func _new_ages() -> void: # for a new city and for old saves
	ages.resize(18); wits.resize(18); wits.fill(eq); lifespan = 62 + health * .28
	for n in 18: ages[n] = residents() * (1.0 if n < 12 else maxf(0, 1 - (n - 11) / 7.0)) / 15.0

## One month of growing up, learning, having children and dying. People age two years per game year.
func _life() -> void:
	if ages.size() != 18: _new_ages()
	var s := fund("school"); var more := 5 * mini(2, counts.get("library", 0) + counts.get("museum", 0)) + (10 if law("reading") else 0); lifespan += (62 + health * .28 - lifespan) / 40.0
	var pupils := 60 + more + 45 * minf(1, counts.get("school", 0) * 1600 * s / maxf(ages[1] + ages[2] + ages[3], 1)); var students := 30 * minf(1, counts.get("college", 0) * 1600 * s / maxf(ages[4], 1))
	for n in [1, 2, 3]: wits[n] += (pupils - wits[n]) / 10.0
	wits[4] += (maxf(wits[3], wits[4] - students * .5) + students - wits[4]) / 14.0 if students else 0.0
	var born := (ages[4] + ages[5] + ages[6] + ages[7]) / 120.0 * (.7 + health / 200.0)
	for n in range(17, 0, -1):
		var up := ages[n - 1] / 30.0; var all := ages[n] + up
		if all > 0: wits[n] = (wits[n] * ages[n] + wits[n - 1] * up) / all
		ages[n] = all; ages[n - 1] -= up
	wits[0] = 60.0; ages[0] += born; var sum := 0.0
	for n in 18: ages[n] *= 1 - .07 * clampf((n * 5 + 2.5 - lifespan + 14) / 28.0, 0, 1); sum += ages[n]
	var gap := residents() - sum # the houses decide how many people live here
	if gap > 0:
		for n in 18: var come: float = gap * ARRIVE[n] / 100.0; wits[n] = (wits[n] * ages[n] + 60 * come) / maxf(ages[n] + come, .001); ages[n] += come
	elif sum > 0:
		for n in 18: ages[n] *= residents() / sum
	var work := 0.0; var know := 0.0
	for n in range(4, 13): work += ages[n]; know += ages[n] * wits[n]
	if work: eq = know / work
	workers = clampf(share(4, 12) / .62, .9, 1.1) if work else 1.0

## Health drifts slowly towards what the services can carry.
func _people() -> void:
	_life(); var p := maxf(residents(), 1.0) * (.6 + 2.0 * share(13, 17)) # old people need more doctors
	var smog := 0.0; var n := 0; var bad := 0.0; var jam := 0.0; var roads := 0; var din := 0.0; var full := 0.0
	for c in M * M:
		if dense[c]: smog += dirt[c]; bad += crime[c]; din += noise[c]; n += 1
	for i in N * N:
		if traffic[i]: jam += traffic[i]; roads += 1; full += int(traffic[i] > 110)
	din /= maxi(n, 1); smog /= maxi(n, 1); bad /= maxi(n, 1); jam /= maxi(roads, 1)
	if stat: stat.smog = smog; stat.bad = bad; stat.jam = jam
	health += (50 + 40 * minf(1, counts.get("hospital", 0) * 10000 * fund("health") * (1.5 if law("clinic") else 1.0) / p) - minf(smog / 4, 20) - litter * 10 + (5 if watered.has(1) else 0) - health) / 40.0
	var list := [["Verkehr", minf(jam / 4 + 60 * full / maxi(roads, 1), 30)], ["Schmutz", smog / 4], ["Lärm", maxf(0, din - 45) / 5], ["Kriminalität", bad / 3], ["Hohe Steuern", maxf(0, tax[0] - 7) * 4], ["Müll", litter * 25], ["Leerstand", 50.0 * empty_homes / maxf(units[0] + empty_homes, 1)], ["Zu wenig Bildung", maxf(0, 80 - eq) / 3], ["Zu wenig Ärzte", maxf(0, 70 - health) / 2],
		["Kein Wasser", 14 * (1 - stat.get("wet", 0) / maxf(stat.get("all", 0), 1)) if residents() >= MESSY and stat else 0.0], ["Zu wenig Freizeit", clampf((units[0] / leisure - .7) * 30, 0, 15) if leisure else 0.0]]
	list.sort_custom(func(x, y): return x[1] > y[1]); var sum := 0.0
	for l in list: sum += l[1]
	complaints = list.filter(func(l): return l[1] >= 4).slice(0, 3).map(func(l): return l[0]); approval = clampi(int(100 - sum + joy + (3 if marks.has("brandenburg") else 0)), 0, 100)

# --- trouble --------------------------------------------------------------

func _chance() -> void:
	if not disasters or residents() < 300: return
	if rng.randf() < .012 + .0015 * units[2] / 100.0 and has("fire"): ignite(_random_building())
	var lv: Array = LEVELS[game_level]
	if month() > lv[2] and rng.randi_range(1, lv[2] * 2) == 1: strike(["tornado", "quake", "flood", "ufo"][rng.randi_range(0, 3 if residents() > 20000 else 2)])

func _random_building() -> int:
	var all := PackedInt32Array()
	for i in N * N:
		if anchor[i] == i and stage[i]: all.append(i)
	return all[rng.randi_range(0, all.size() - 1)] if all.size() else -1

func ignite(i: int, tell := true) -> void:
	if i < 0 or wet[i] or fires.has(i) or anchor[i] < 0 and not is_tree(tile[i]): return
	fires[i] = day
	if tell: say("fire", "Feuer! %s" % ("Die Feuerwehr ist unterwegs." if coarse(fire_cover, i) > 40 else "Hier ist keine Feuerwehr in der Nähe."), i, 1)

func _burn() -> void:
	for i in fires.keys():
		var cover := coarse(fire_cover, i); var a: int = i / N; var b: int = i % N
		if anchor[i] < 0 and not is_tree(tile[i]) or rng.randf() < .02 + cover / 900.0: fires.erase(i); continue
		if fires.size() < 60 and rng.randf() < .05 * maxf(0, 1 - cover / 160.0): ignite([at(a + 1, b), at(a - 1, b), at(a, b + 1), at(a, b - 1)].pick_random(), false)
		if day - fires[i] > 25: fires.erase(i); ruin(i)

## Turns whatever stands here into rubble. The zone stays, so the city can rebuild.
func ruin(i: int) -> void:
	if i < 0 or wet[i] and not is_road(tile[i]) and not is_rail(tile[i]): return
	var o := anchor[i] if anchor[i] >= 0 else i; var s := side(o) if anchor[i] >= 0 else 1
	if not tile[o]: return
	if is_round(tile[o]):
		for j in ring(o): wrecks[j] = tile[j]
		for j in ring(o): _clear(j, false); tile[j] = rng.randi_range(1, 4); changed[j] = true
		say("wreck", "Straßen sind zerstört. Der Bautrupp kommt noch diesen Monat." if mend else "Straßen sind zerstört. Unter Stadt kannst du sie reparieren.", o, 2); goals_dirty = true; return
	if is_road(tile[o]) or is_rail(tile[o]) or tile[o] == LINE: wrecks[o] = tile[o]; say("wreck", "Straßen sind zerstört. Der Bautrupp kommt noch diesen Monat." if mend else "Straßen sind zerstört. Unter Stadt kannst du sie reparieren.", o, 2)
	var tree := is_tree(tile[o]) or wet[o]
	for x in s:
		for y in s: var j := o + x * N + y; _clear(j, true); tile[j] = 0 if tree else rng.randi_range(1, 4); changed[j] = true; fires.erase(j)
	goals_dirty = true

func _ring_free(i: int) -> bool: # all nine cells can come back
	var t: int = wrecks[i] - ROUND; var o := i - t / 3 * N - t % 3
	return range(9).all(func(k): var j: int = o + k / 3 * N + k % 3; return anchor[j] < 0 and (is_rubble(tile[j]) or not tile[j] or tile[j] == wrecks.get(j)))
func repair_cost() -> int:
	var sum := 0
	for i in wrecks:
		if anchor[i] < 0 and (is_rubble(tile[i]) or not tile[i]): sum += 50 if wet[i] else 25 if wrecks[i] == RAIL else street_price(wrecks[i])
	return sum
static func street_price(t: int) -> int:
	for k in STREETS: if STREETS[k][0] == t: return STREETS[k][1]
	return 10
func repair() -> bool:
	var cost := repair_cost()
	if cost > money: return false
	for i in wrecks:
		if is_round(wrecks[i]) and not _ring_free(i): continue
		if anchor[i] < 0 and (is_rubble(tile[i]) or not tile[i] or is_round(wrecks[i])): _clear(i, false); tile[i] = wrecks[i]; changed[i] = true
	money -= cost; wrecks = {}; goals_dirty = true; return true

func _mend() -> void:
	if not mend or not wrecks or not storm.is_empty(): return
	var cost := repair_cost(); var n := wrecks.size()
	if cost > money: say("mend", "Zerstörte Straßen bleiben liegen: Die Reparatur kostet %d $." % cost, wrecks.keys()[0], 6)
	elif repair() and cost: say("mended", "Der Bautrupp hat die zerstörten Straßen repariert, %d Felder für %d $." % [n, cost], -1, 0)

func strike(what: String) -> void:
	var c := _random_building()
	if c < 0: c = at(N / 2, N / 2)
	var a := c / N; var b := c % N
	match what:
		"fire":
			for k in 3: ignite(_random_building())
		"tornado", "ufo":
			var ang := rng.randf() * TAU; storm = {"kind": what, "x": a - cos(ang) * 14.0, "y": b - sin(ang) * 14.0, "dx": cos(ang) * .7, "dy": sin(ang) * .7, "left": 45}
			say("storm", "Ein Tornado zieht auf!" if what == "tornado" else "Ein Ufo ist über der Stadt!", c, 0)
		"quake":
			say("quake", "Erdbeben!", c, 0)
			for x in range(a - 16, a + 17):
				for y in range(b - 16, b + 17):
					var j := at(x, y)
					if j < 0 or rng.randi_range(1, 40) > 1: continue
					if rng.randf() < .75: ruin(j)
					else: ignite(j, false)
		"flood":
			var hit := 0
			for i in N * N:
				if wet[i] or not tile[i] or is_tree(tile[i]) or rng.randf() > .3: continue
				for d in [at(i / N + 2, i % N), at(i / N - 2, i % N), at(i / N, i % N + 2), at(i / N, i % N - 2)]:
					if d >= 0 and wet[d]: ruin(i); hit += 1; c = i; break
			say("flood", "Hochwasser! %d Felder am Ufer sind zerstört." % hit, c, 0)

func _storm_step() -> void:
	storm.x += storm.dx + rng.randf_range(-.4, .4); storm.y += storm.dy + rng.randf_range(-.4, .4); storm.left -= 1
	var i := at(int(storm.x), int(storm.y))
	if i >= 0 and rng.randf() < .45:
		if storm.kind == "tornado": ruin(i)
		else: ignite(anchor[i] if anchor[i] >= 0 else i, false)
	if storm.left <= 0: storm = {}

## Pulls down what stood empty for half a year and sweeps up rubble.
func _tidy() -> void:
	var now := {} # free of charge: it is comfort, not a tax on poor towns
	for i in N * N:
		if state[i] == ABANDONED and anchor[i] == i:
			now[i] = vacant.get(i, month())
			if tidy and month() - now[i] >= 6 and not fires.has(i):
				var s := side(i); now.erase(i)
				var was := Vector2i(i, stage[i])
				for x in s:
					for y in s: var j := i + x * N + y; _clear(j, true); lots[j] = was; changed.get_or_add(j, false)
		elif tidy and tile[i] and tile[i] < 5 and not wrecks.has(i): tile[i] = 0; changed.get_or_add(i, false)
	vacant = now

func unlock(k: String) -> bool:
	if has(k) or points < UNLOCKS[k][1]: return false
	points -= UNLOCKS[k][1]; unlocked[k] = true; return true

## First steps for a new mayor: [text, done].
func guide() -> Array:
	var road := false; var plant := -1; var homes := false; var work := false; var linked := false
	for i in N * N:
		if is_road(tile[i]): road = true
		if anchor[i] == i and not stage[i] and THINGS.get(thing_at(i), {}).has("power"): plant = i
		if zone[i]:
			if kind(i) == 0: homes = true
			else: work = true
			if powered[i]: linked = true
	return [["Ziehe eine Straße", road], ["Setze ein Kraftwerk direkt an die Straße", plant >= 0], ["Ziehe Wohngebiet neben die Straße", homes], ["Ziehe Industrie daneben, das bringt Arbeit", work], ["Strom kommt in den Gebieten an", linked]]

func _hints() -> void:
	var dark := -1; var far := -1; var n := [0, 0, 0, 0]
	for i in N * N:
		if not zone[i]: continue
		n[kind(i)] += 1
		if anchor[i] >= 0: continue
		if not powered[i]: dark = i
		elif road_near(i) < 0: far = i
	if dark >= 0: say("dark", "Hier fehlt Strom. Verbinde das Gebiet über eine Straße mit einem Kraftwerk." if power_max else "Ohne Kraftwerk zieht niemand ein.", dark, 6)
	if far >= 0: say("far", "Hier ist die Straße zu weit weg. Höchstens 3 Felder.", far, 12)
	if n[0] and not n[1] and not n[2] and not n[3] and units[0] > 5: say("jobs", "Uns fehlt Arbeit. Lege Industrie oder Gewerbe an.", -1, 6)
	var p := residents()
	for q in [["fire", 1500, 20000, "Wir wollen eine Feuerwehr."], ["school", 1000, 8000, "Unsere Kinder brauchen eine Schule."], ["hospital", 2000, 10000, "Uns fehlt ein Krankenhaus."], ["police", 1500, 20000, "Wir fühlen uns nicht sicher. Baue eine Polizei."]]:
		if p > q[1] and has(q[0]) and counts.get(q[0], 0) * q[2] < p: say("want_" + q[0], q[3], -1, 12)
	if p >= MESSY and approval < 50 and complaints: say("mood", "Viele sind unzufrieden und ziehen weg. Größter Ärger: %s." % complaints[0], -1, 12)
	if p > 2000 and share(13, 17) > .24: say("old", "Viele von uns sind in Rente. Wir brauchen mehr Ärzte.", -1, 48)
	if reached > 1 and idle_water >= 0: say("dry", "Von hier fließt kein Wasser in die Stadt. Verbinde Pumpe oder Turm über eine Straße.", idle_water, 12)
	elif p > 800 and water_use < power_use * .9: say("water", "Viele Häuser haben kein Wasser. Baue Pumpen am Ufer oder Wassertürme.", -1, 12)
	if p >= MESSY and (litter > .04 or not waste_room()): say("dump" if not waste_room() else "carts", litter_note(), litter_at, 12)
	if units[2] >= caps[2]: say("harbor", "Die Industrie braucht einen Hafen oder eine Autobahn zum Kartenrand.", -1, 12)
	if units[1] >= caps[1]: say("airport", "Das Gewerbe braucht einen Flughafen, um zu wachsen.", -1, 12)
	if units[3] >= caps[3]: say("campus", "Die Büros brauchen eine Hochschule, um zu wachsen.", -1, 12)
	for k in THINGS:
		if THINGS[k].has("gift") and not THINGS[k].price and not built.has(k) and units[0] * 10 >= THINGS[k].gift: say("gift_" + k, "Geschenk für dich: %s. Du findest es unter Besonderes." % THINGS[k].name, -1, 24)

func _voices() -> void: _hints(); _talk()
func _talk() -> void:
	var worst := 0; var smog := 0; var jam := 0; var bad := crime[0]; var foul := dirt[0]; var most := traffic[0]
	for i in N * N:
		if traffic[i] > most: most = traffic[i]; jam = i
		if anchor[i] < 0 or not (zone[i] == 1 or zone[i] == 2 or zone[i] == 7): continue
		var c := (i / N >> 1) * M + (i % N >> 1)
		if crime[c] > bad: bad = crime[c]; worst = i
		if dirt[c] > foul: foul = dirt[c]; smog = i
	if coarse(crime, worst) > 60 and has("police"): say("crime", "Hier wird viel eingebrochen. Wir brauchen Polizei.", worst)
	if coarse(dirt, smog) > 70: say("smog", "Die Luft ist schlecht. Pflanzt Bäume oder zieht die Industrie weg.", smog)
	if traffic[jam] > 120: say("jam", "Hier ist ständig Stau. %s würde helfen." % jam_help(jam), jam)
	if units[0] > 20 and demand[0] > 1500: say("homes", "Viele wollen herziehen. Es fehlen Wohnungen.", -1, 24)

## What helps most against a jam on this street.
func jam_help(i: int) -> String:
	if is_street(tile[i]) and tile[i] != MAIN and not is_round(tile[i]): return "Eine Hauptstraße"
	if not bus_near[i] and has("lines"): return "Eine Buslinie"
	return "Eine Autobahn" if has("highway") and residents() > 3000 else "Eine zweite Straße"

## Plain reasons why a cell does not grow.
func why(i: int) -> Array:
	var out := []
	if not zone[i]: return out
	var o := anchor[i] if anchor[i] >= 0 else i; var k := kind(i)
	if not powered[o]: out.append("Kein Strom")
	if road_near(o) < 0: out.append("Keine Straße in der Nähe")
	if bare.has(o): out.append("Keine Waren: Keine Straße führt vom Lieferanten hierher" if flow.cut_off.has(o) else "Keine Waren: Der Lieferwagen steht im Stau. Eine Hauptstraße hilft")
	if not watered[o] and stage[o]: out.append("Kein Wasser: senkt den Landwert")
	if units[k] >= caps[k]: out.append("Deckel erreicht: mehr Gewerbe oder Freizeit bauen" if k == 0 else "Deckel erreicht")
	elif want(zone[i]) < 0: out.append("Zu wenig Nachfrage: %s" % wish_note(zone[i]))
	if stage[o] and stage[o] < max_stage(o) and k != 2 and coarse(value, o) < LV_GATE[stage[o] + 1]: out.append("Für größere Häuser: Landwert %d, hier %d" % [LV_GATE[stage[o] + 1], coarse(value, o)])
	if stage[o] and stage[o] == max_stage(o) and want(zone[i]) > 0:
		if k == 0 and grade_of(zone[i]) < 2: var z := zone_for(0, grade_of(zone[i]) + 1); out.append("Voll ausgebaut: %s darüberziehen" % ZONES[z][0] if zone_open(z) else "Voll ausgebaut. Als Nächstes: %s. %s" % [ZONES[z][0], lock_note(z)])
		elif k and k != 1 and reached >= 4 and not zone_open(2) and stage[o] < 4: out.append("Wird größer, sobald es Hochhäuser gibt. %s" % lock_note(2))
		elif k and not all_unlocked and reached in [0, 1, 2, 3] and stage[o] < (3 if k == 1 else 4): out.append("Wird größer, wenn die Stadt wächst: ab %d Einwohnern" % MILESTONES[maxi(reached, 1)][0])
	return out

# --- building -----------------------------------------------------------

const ROWS := ["wind", "pump", "promenade"] ## dragging sets a whole row
const SHAPING := ["raise", "lower", "level", "water", "dry"]
func plan(tool: String, from: int, to: int, opt := {}) -> Dictionary:
	var p := {"tool": tool, "cells": PackedInt32Array(), "cost": 0, "msg": "", "opt": opt}
	if from < 0 or to < 0: return p
	var a := from / N; var b := from % N; var c := to / N; var d := to % N
	if not has(tool): p.msg = "Noch nicht freigeschaltet"; return p
	if THINGS.has(tool) and THINGS[tool].has("gift") and not THINGS[tool].price and built.has(tool): p.msg = "Steht schon in der Stadt"; return p
	if Marks.ALL.has(tool) and tile.has(THINGS[tool].tile): p.msg = "Steht schon in der Stadt"; return p
	if opt.get("fill") and tool in FILLS: return _plan_fill(p, to)
	if THINGS.has(tool) and tool != "park":
		var s: int = THINGS[tool].size; var o := at(c - s / 2, d - s / 2)
		if o < 0 or c - s / 2 + s > N or d - s / 2 + s > N: p.msg = "Kein Platz"; return p
		if tool in ROWS and from != to: opt = {"row": opt.get("row", 1)}; _plan_row(p, a, b, c, d, opt.row)
		else: p.cost = THINGS[tool].price; _plan_thing(p, tool, o, -1)
	elif tool == "move": _plan_move(p, from, to)
	elif tool == "grid": _plan_grid(p, a, b, c, d)
	elif tool == "round": _plan_round(p, to)
	elif tool == "tunnel": _plan_tunnel(p, from, to)
	elif tool in ["oneway", "buslane"]: _plan_lane(p, a, b, c, d)
	elif opt.has("row"): _plan_row(p, a, b, c, d, opt.row)
	elif tool == "highway": _plan_highway(p, a / 2, b / 2, c / 2, d / 2)
	elif tool == "ramp": _plan_ramp(p, to)
	elif tool in SHAPING: _plan_shape(p, mini(a, c), mini(b, d), maxi(a, c), maxi(b, d), from)
	elif STREETS.has(tool) or tool in ["line", "rail"]:
		p.over = {}
		var path := []; var along := absi(c - a) >= absi(d - b)
		if along:
			for x in range(a, c, signi(c - a)) if c != a else []: path.append(at(x, b))
			for y in range(b, d + (1 if d >= b else -1), 1 if d >= b else -1): path.append(at(c, y))
		else:
			for y in range(b, d, signi(d - b)): path.append(at(a, y))
			for x in range(a, c + (1 if c >= a else -1), 1 if c >= a else -1): path.append(at(x, d))
		for n in path.size(): _plan_way(p, path, n)
		if not p.msg and tool != "line": _grade(p, path)
		if p.cells.is_empty() and not p.msg: p.msg = "Liegt schon"
	else:
		for x in range(mini(a, c), maxi(a, c) + 1):
			for y in range(mini(b, d), maxi(b, d) + 1): _plan_area(p, at(x, y))
		if p.cells.is_empty() and not p.msg: p.msg = "Hier nicht möglich"
	if not founded and (tool in SHAPING or tool == "tree"): p.cost = 0; p.free = true
	if not p.msg and p.cost > money: p.msg = "Zu teuer"
	return p

## Everything up to the surrounding streets, rails and shores.
func _plan_fill(p: Dictionary, i: int) -> Dictionary:
	var shut := func(j: int) -> bool: return exit_at(j) or is_round(tile[j]) or wet[j] > 0
	if shut.call(i): p.msg = "Zeige auf ein Feld zwischen den Straßen"; return p
	var queue := PackedInt32Array([i]); var been := {i: true}; var head := 0
	while head < queue.size():
		var j := queue[head]; head += 1
		if head > 900 or border(j) >= 0: p.msg = "Hier ist kein Block. Ziehe zuerst Straßen rundherum"; return p
		for d in 4:
			var e := step(j, d)
			if e >= 0 and not been.has(e) and not shut.call(e): been[e] = true; queue.append(e)
	for j in queue: _plan_area(p, j)
	p.block = true
	if p.cells.is_empty(): p.msg = "Schon erledigt"
	if not founded and p.tool == "tree": p.cost = 0; p.free = true
	if not p.msg and p.cost > money: p.msg = "Zu teuer"
	return p

## Can building k stand with its first cell on o? Cells of the building own do not count as taken.
func _plan_thing(p: Dictionary, k: String, o: int, own: int) -> void:
	var s: int = THINGS[k].size; p.origin = o
	for x in s:
		for y in s:
			var j := o + x * N + y; p.cells.append(j)
			if wet[j]: p.msg = "Geht nicht im Wasser"
			elif over(j): p.msg = "Autobahn im Weg"
			elif j == own or anchor[j] >= 0 and anchor[j] == own: pass
			elif anchor[j] >= 0 and stage[anchor[j]]: p.get_or_add("raze", {})[anchor[j]] = true # houses make room
			elif anchor[j] >= 0 or is_road(tile[j]) or is_rail(tile[j]) or is_round(tile[j]) or own >= 0 and tile[j] in [PARK, LINE]: p.msg = "Schon bebaut"
	var g := ground(o, s)
	if g.y - g.x > 2 and not p.msg: p.msg = "Zu steil: höchstens 2 Stufen Unterschied"
	p.cost += (g.y - g.x) * s * s * 10 # the plinth
	for q in p.get("raze", {}): p.cost += side(q) ** 2 # as much as the bulldozer
	if k in ["harbor", "promenade"] and not p.msg:
		var shore := false
		for e in s:
			for j in [at(o / N - 1, o % N + e), at(o / N + s, o % N + e), at(o / N + e, o % N - 1), at(o / N + e, o % N + s)]:
				if j >= 0 and wet[j]: shore = true
		if not shore: p.msg = "Muss direkt am Wasser stehen"

## Grab a building at one cell and carry it to another. Houses belong to their owners and stay.
func _plan_move(p: Dictionary, from: int, to: int) -> void:
	var o := anchor[from] if anchor[from] >= 0 else from; var k := thing_at(o)
	if not k or stage[o] or over(from): p.cells.append(to); p.msg = "Nimm ein Gebäude, das du selbst gesetzt hast"; return
	var s: int = THINGS[k].size; p.thing = k; p.old = o
	if from == to:
		for x in s:
			for y in s: p.cells.append(o + x * N + y)
		p.hint = "%s: festhalten und wegziehen" % THINGS[k].name; return
	var a := o / N + to / N - from / N; var b := o % N + to % N - from % N
	if at(a, b) < 0 or at(a + s - 1, b + s - 1) < 0: p.msg = "Kein Platz"; return
	p.cost = maxi(10, THINGS[k].price / 10); _plan_thing(p, k, at(a, b), o)

## Trees, parks, windmills or pumps in a straight line, every gap cells.
func _plan_row(p: Dictionary, a: int, b: int, c: int, d: int, gap: int) -> void:
	var n := maxi(absi(c - a), absi(d - b)); p.row = true
	for k in range(0, n + 1, gap):
		var i := at(a + roundi((c - a) * k / float(maxi(n, 1))), b + roundi((d - b) * k / float(maxi(n, 1))))
		if not THINGS.has(p.tool) or p.tool == "park": _plan_area(p, i); continue
		var one := {"cells": PackedInt32Array(), "cost": THINGS[p.tool].price, "msg": ""}; _plan_thing(one, p.tool, i, -1)
		if not one.msg and not one.has("raze"): p.cells.append(i); p.cost += one.cost
	if p.cells.is_empty(): p.msg = "Hier nicht möglich"

## Streets around square blocks. The drag snaps to whole blocks; water, rails and buildings are left alone.
func _plan_grid(p: Dictionary, a: int, b: int, c: int, d: int) -> void:
	var g: int = p.opt.get("gap", 6) + 1; var nx := maxi(1, roundi(absi(c - a) / float(g))); var ny := maxi(1, roundi(absi(d - b) / float(g))); var sx := 1 if c >= a else -1; var sy := 1 if d >= b else -1
	if nx * ny > 64: p.msg = "Höchstens 64 Blöcke auf einmal"; return
	p.grid = Vector2i(nx, ny)
	for x in nx * g + 1:
		for y in ny * g + 1:
			if x % g and y % g: continue
			var i := at(a + sx * x, b + sy * y)
			if i < 0 or wet[i] or anchor[i] >= 0 or is_road(tile[i]) or is_rail(tile[i]) or is_round(tile[i]): continue
			p.cost += 35 if slope[i] else 10; p.cells.append(i)
	if p.cells.is_empty(): p.msg = "Hier nicht möglich"
	else: _grade(p, [])

## A roundabout covers 3 x 3 cells. Houses in the way are pulled down, their zone stays.
func _plan_round(p: Dictionary, i: int) -> void:
	var a := i / N; var b := i % N; p.cost = 200
	if at(a - 1, b - 1) < 0 or at(a + 1, b + 1) < 0: p.msg = "Kein Platz"; return
	var o := at(a - 1, b - 1); var arms := 0; p.ring = o
	for k in 9: p.cells.append(o + k / 3 * N + k % 3)
	for j in p.cells.duplicate():
		var t := tile[j]
		if is_round(t): p.msg = "Hier ist schon ein Kreisverkehr"
		elif wet[j]: p.msg = "Geht nicht im Wasser"
		elif over(j) or is_gate(t): p.msg = "Autobahn im Weg" if not is_tunnel(t) else "Tunnel im Weg"
		elif is_rail(t): p.msg = "Schiene im Weg"
		elif slope[j] or land[j] != land[i]: p.msg = "Braucht ebenes Land"
		elif anchor[j] >= 0:
			var q := anchor[j]
			if not stage[q]: p.msg = "Gebäude im Weg"; continue
			for x in side(q):
				for y in side(q):
					if q + x * N + y not in p.cells: p.cells.append(q + x * N + y)
			p.cost += 5
	for d in 4:
		var j := at(a + STEP[d].x * 2, b + STEP[d].y * 2)
		if j >= 0 and is_road(tile[j]) and not is_ramp(tile[j]): arms += 1
	if arms < 2 and not p.msg: p.msg = "Setze ihn auf eine Kreuzung"

## Raise, lower, level, flood or drain an area. Slopes around it adjust, no step is higher than one.
func _plan_shape(p: Dictionary, x0: int, y0: int, x1: int, y1: int, from: int) -> void:
	var w := N + 1; p.corners = {}; p.touched = {}
	if (x1 - x0 + 1) * (y1 - y0 + 1) > 1600: p.msg = "Höchstens 40 × 40 Felder auf einmal"; return
	if p.tool == "water" or p.tool == "dry":
		for x in range(x0, x1 + 1):
			for y in range(y0, y1 + 1):
				var i := at(x, y); var t := tile[i]
				if p.tool == "dry" and wet[i]: p.cells.append(i); p.cost += 50
				elif p.tool == "water" and not wet[i] and not slope[i] and anchor[i] < 0 and not is_road(t) and not is_round(t) and not is_rail(t) and t != LINE: p.cells.append(i); p.cost += 100
		for i in p.cells: p.touched[i] = true
		if p.cells.is_empty(): p.msg = "Hier ist kein Wasser" if p.tool == "dry" else "Wasser braucht ebenes, freies Land"
		return
	var h := corner.duplicate(); var queue := PackedInt32Array(); var goal: int = 0; var lock := {}
	for v in corners_of(from): goal = maxi(goal, v)
	for x in range(x0, x1 + 1):
		for y in range(y0, y1 + 1): p.cells.append(at(x, y))
	for x in range(x0, x1 + 2):
		for y in range(y0, y1 + 2):
			var c := x * w + y; h[c] = clampi(goal if p.tool == "level" else h[c] + (1 if p.tool == "raise" else -1), 1, 15); queue.append(c)
	var edge := queue.duplicate()
	if p.tool != "lower": _slide(h, edge, 1)
	if p.tool != "raise": _slide(h, queue, -1)
	if p.tool != "raise": # a shore keeps its height
		var back := PackedInt32Array()
		for x in range(maxi(0, x0 - 16), mini(N, x1 + 17)):
			for y in range(maxi(0, y0 - 16), mini(N, y1 + 17)):
				if wet[at(x, y)]:
					for c in _corner_ids(at(x, y)):
						if h[c] < corner[c]: h[c] = corner[c]; back.append(c)
		_slide(h, back, 1)
	for x in range(maxi(0, x0 - 16), mini(w, x1 + 18)):
		for y in range(maxi(0, y0 - 16), mini(w, y1 + 18)):
			var c := x * w + y
			if h[c] == corner[c]: continue
			p.corners[c] = h[c]; p.cost += absi(h[c] - corner[c]) * 10
			for j in [at(x - 1, y - 1), at(x - 1, y), at(x, y - 1), at(x, y)]:
				if j < 0 or p.touched.has(j): continue
				p.touched[j] = true
				if wet[j]: p.cost += 50
				if anchor[j] >= 0: p.msg = "Gebäude im Weg"
				elif is_gate(tile[j]): p.msg = "Auffahrt im Weg" if is_ramp(tile[j]) else "Tunnel im Weg"
				elif is_round(tile[j]): p.msg = "Kreisverkehr im Weg"
	p.shape = h
	if p.corners.is_empty(): p.msg = {"raise": "Höher geht es nicht", "lower": "Tiefer geht es hier nicht", "level": "Ist schon eben"}[p.tool]

func _slide(h: PackedByteArray, queue: PackedInt32Array, up: int) -> void: # pull neighbours along until every step is one or less
	var w := N + 1; var head := 0
	while head < queue.size():
		var c := queue[head]; head += 1; var v := h[c] - up; var a := c / w; var b := c % w
		for x in range(maxi(0, a - 1), mini(w, a + 2)):
			for y in range(maxi(0, b - 1), mini(w, b + 2)):
				var n := x * w + y
				if (v - h[n]) * up > 0: h[n] = v; queue.append(n)

## Levels the ground below new streets, so they never tilt sideways: straight pieces climb evenly, bends and crossings lie flat.
## Tries to fill first and to cut, takes what moves less earth. Buildings, shores and ramps stay as they are.
func _grade(p: Dictionary, path: Array) -> void:
	if p.tool == "grid": path = Array(p.cells)
	var bumpy := false
	for i in path: bumpy = bumpy or slope[i] > 0
	if not bumpy or path.size() > 1500: return
	var fresh := {}
	for i in path: fresh[i] = true
	for go in 4:
		var best := {}; var stuck := {}
		for up in [1, -1]:
			var g := _level(fresh, up)
			if g.stuck: stuck.merge(g.stuck); continue
			if best.is_empty() or g.moved.size() < best.moved.size(): best = g
		if best:
			if best.moved.is_empty(): return
			p.corners = {}; p.touched = {}; p.shape = best.h
			for c in best.moved:
				p.corners[c] = best.h[c]
				for j in _around(c): p.touched[j] = true
			if p.cells.is_empty(): # the street is there, only the hill gets smoother
				p.smooth = true; p.cost = 10 * p.corners.size()
				for i in path:
					if exit_at(i): p.cells.append(i)
			return
		var rest := {}
		for i in fresh: # leave out what is close to an obstacle and try again
			if not stuck.keys().any(func(j): return absi(i / N - j / N) < 4 + go and absi(i % N - j % N) < 4 + go): rest[i] = true
		if rest.is_empty(): return
		fresh = rest

func _around(c: int) -> Array: # the up to four cells that meet at a corner
	var x := c / (N + 1); var y := c % (N + 1); return [at(x - 1, y - 1), at(x - 1, y), at(x, y - 1), at(x, y)].filter(func(j): return j >= 0)
func _level(fresh: Dictionary, up: int) -> Dictionary: # up = 1 fills, -1 cuts
	var h := corner.duplicate(); var w := N + 1; var queue := PackedInt32Array(); var head := 0; var moved := {}; var stuck := {}; var is_way := func(j: int) -> bool: return j >= 0 and (fresh.has(j) or (is_road(tile[j]) or is_rail(tile[j])) and not is_gate(tile[j]))
	for i in fresh: queue.append_array(PackedInt32Array(_corner_ids(i)))
	while head < queue.size():
		var c := queue[head]; head += 1; var x := c / w; var y := c % w
		if head > 6000: return {"stuck": fresh}
		for j in _around(c):
			if not is_way.call(j) or wet[j]: continue
			var u: int = x - j / N; var v: int = y - j % N; var along: bool = is_way.call(step(j, 0)) or is_way.call(step(j, 1)); var across: bool = is_way.call(step(j, 2)) or is_way.call(step(j, 3)); var mates := []
			if along or not across: mates.append(c + 1 - 2 * v)
			if across: mates.append(c + (1 - 2 * u) * w)
			if along and across: mates.append(c + (1 - 2 * u) * w + 1 - 2 * v)
			for m in mates:
				if h[m] == h[c]: continue
				if (h[c] - h[m]) * up > 0: h[m] = h[c]; moved[m] = true; queue.append(m)
				else: h[c] = h[m]; moved[c] = true; queue.append(c)
		for a in range(maxi(0, x - 1), mini(w, x + 2)):
			for b in range(maxi(0, y - 1), mini(w, y + 2)):
				var n := a * w + b
				if (h[c] - up - h[n]) * up > 0: h[n] = h[c] - up; moved[n] = true; queue.append(n)
	for c in moved.keys():
		if h[c] == corner[c]: moved.erase(c); continue
		if h[c] < 1 or h[c] > 15: stuck[_around(c)[0]] = true
		for j in _around(c):
			if anchor[j] >= 0 or wet[j] or is_gate(tile[j]) or is_round(tile[j]) or over(j): stuck[j] = true
	return {"h": h, "moved": moved, "stuck": stuck}

func _plan_way(p: Dictionary, path: Array, n: int) -> void:
	var i: int = path[n]; var t := tile[i]
	if anchor[i] >= 0: p.msg = "Gebäude im Weg"; return
	if is_gate(t):
		if p.tool == "rail": p.msg = "Auffahrt im Weg" if is_ramp(t) else "Tunnel im Weg"
		return
	if is_round(t):
		if p.tool == "rail": p.msg = "Kreisverkehr im Weg"
		return
	if p.tool == "line":
		if is_road(t) or t == LINE or over(i): return # the motorway carries power itself
		if wet[i]: p.cost += 8
		p.cost += 2; p.cells.append(i); return
	var rail: bool = p.tool == "rail"
	if is_rail(t) if rail else (t == CROSS_A or t == CROSS_B): return
	if is_road(t) if rail else t == RAIL: # crossing at a right angle only
		var step: int = path[mini(n + 1, path.size() - 1)] - path[maxi(n - 1, 0)]; var along_a := absi(step) >= N
		var side_ := N if along_a else 1; var f := step(i, 1 if along_a else 2); var g := step(i, 0 if along_a else 3); var own := func(j: int) -> bool: return j >= 0 and (is_road(tile[j]) if rail else is_rail(tile[j]))
		if wet[i] or n > 0 and n < path.size() - 1 and step != 2 * side_ and step != -2 * side_ or own.call(f) or own.call(g): p.msg = "Kreuzung nur im rechten Winkel"; return
		p.over[i] = (CROSS_B if along_a else CROSS_A) if rail else (CROSS_A if along_a else CROSS_B); p.cost += 50; p.cells.append(i); return
	if not rail and is_road(t) and not _turns(p.tool, path, n): return
	if wet[i]:
		if is_road(t): p.cost += 50; p.cells.append(i); return
		var end: bool = n == 0 or n == path.size() - 1
		if end and (path.size() < 2 or not _on_edge(i)): p.msg = "Brücke muss am Ufer oder am Kartenrand enden"; return
		if not end and path[n + 1] - i != i - path[n - 1]: p.msg = "Brücken sind gerade"; return
		p.cost += 75 if rail else 100 if p.tool == "main" else 50; p.cells.append(i); return
	if slope[i]: p.cost += 25
	if rail: p.cost += 25; p.cells.append(i); return
	p.cost += maxi(5, STREETS[p.tool][1] - (street_price(t) if is_road(t) else 0)); p.cells.append(i)

## Does a drag turn this piece of street into its own kind? Only along a street, so that one that is crossed stays as it is.
func _turns(k: String, path: Array, n: int) -> bool:
	var i: int = path[n]; var t := tile[i]
	if not is_street(t) or t == STREETS[k][0] or wet[i] and k != "main": return false
	if t == ROAD and k in ["avenue", "main"]: return true
	return (k != "road" or t == QUIET) and (path.size() == 1 or n > 0 and tile[path[n - 1]] == t or n < path.size() - 1 and tile[path[n + 1]] == t)

## Straight through whatever is in the way, from flat ground to flat ground.
func _plan_tunnel(p: Dictionary, from: int, to: int) -> void:
	var a := from / N; var b := from % N; var c := to / N; var d := to % N; var along := absi(c - a) >= absi(d - b); to = at(c, b) if along else at(a, d); var n := absi(c - a) if along else absi(d - b); var dir := (0 if c > a else 1) if along else (3 if d > b else 2)
	p.cells.append(from); p.inside = PackedInt32Array(); p.dir_in = dir
	if n < 1: p.msg = "Ziehe von einer Seite des Berges zur anderen"; return
	p.cells.append(to); p.cost = 150 * (n + 1)
	for k in range(1, n): var j := from; j = at(a + STEP[dir].x * k, b + STEP[dir].y * k); p.inside.append(j); p.cost += 100 if wet[j] else 0; if is_tunnel(tile[j]): p.msg = "Hier ist schon ein Tunnel"
	if n < 3: p.msg = "Zu kurz: mindestens 4 Felder"
	elif n > 40: p.msg = "Zu lang: höchstens 40 Felder"
	elif absi(land[from] - land[to]) > 4: p.msg = "Zu steil: höchstens 4 Stufen Unterschied"
	for e in [[from, dir], [to, dir ^ 1]]:
		var i: int = e[0]; var t := tile[i]; var low := step(i, e[1] ^ 1)
		if wet[i]: p.msg = "Der Eingang braucht trockenes Land"
		elif slope[i]: p.msg = "Der Eingang braucht ebenes Land"
		elif anchor[i] >= 0: p.msg = "Gebäude im Weg"
		elif over(i) or is_gate(t) or is_round(t) or is_rail(t): p.msg = "Hier geht kein Eingang"
		elif low >= 0 and not is_road(tile[low]) and not wet[low] and anchor[low] < 0 and not is_rail(tile[low]) and not is_round(tile[low]) and not over(low): p.get_or_add("stubs", []).append(low); p.cells.append(low); p.cost += 10
## One way streets follow the drag, bus lanes just lie there. Both leave crossings alone. A second time takes them away.
func _plan_lane(p: Dictionary, a: int, b: int, c: int, d: int) -> void:
	p.lanes = {}; var bus: bool = p.tool == "buslane"; var path := [at(a, b)]; var x := a; var y := b; var same := true
	while x != c or y != d:
		if absi(c - a) >= absi(d - b) and x != c or y == d: x += signi(c - x)
		else: y += signi(d - y)
		path.append(at(x, y))
	for n in path.size():
		var i: int = path[n]; var t := tile[i]; var ways := 0; var way := 0
		if not is_street(t): continue
		for e in 4: ways += 1 if linked(i, e) else 0
		if ways > 2 and path.size() > 1: continue
		if path.size() > 1: way = STEP.find(Vector2i(path[n + 1] / N - i / N, path[n + 1] % N - i % N) if n < path.size() - 1 else Vector2i(i / N - path[n - 1] / N, i % N - path[n - 1] % N)) + 1
		p.lanes[i] = 8 if bus else way; same = same and lane[i] == p.lanes[i]; p.cells.append(i)
	if p.cells.is_empty(): p.msg = "Ziehe über eine Straße"; return
	if path.size() == 1 and not bus and not lane[path[0]]: p.msg = "Ziehe in die Fahrtrichtung"; return
	if same: for i in p.lanes: p.lanes[i] = 0
	p.cost = 0 if same else 5 * p.cells.size()

## Motorways run above the ground in 2 x 2 blocks. Roads and rails go on below.
func _plan_highway(p: Dictionary, a: int, b: int, c: int, d: int) -> void:
	var path := []; var along := absi(c - a) >= absi(d - b); p.blocks = []
	for x in range(mini(a, c), maxi(a, c) + 1): path.append(x * M + (b if along else d))
	for y in range(mini(b, d), maxi(b, d) + 1):
		var k := (c if along else a) * M + y
		if k not in path: path.append(k)
	for k in path:
		if high[k]: continue
		p.blocks.append(k); p.cost += 100; var hard := false
		for i in block_cells(k):
			p.cells.append(i); hard = hard or wet[i] or slope[i]
			if anchor[i] >= 0: p.msg = "Gebäude im Weg"
			elif is_gate(tile[i]): p.msg = "Auffahrt im Weg" if is_ramp(tile[i]) else "Tunnel im Weg"
			elif is_round(tile[i]): p.msg = "Kreisverkehr im Weg"
		if hard: p.cost += 50
	if p.blocks.is_empty(): p.msg = "Liegt schon"

func _plan_ramp(p: Dictionary, i: int) -> void:
	p.cells.append(i); p.cost = 25; var t := tile[i]; p.msg = "Setze sie direkt neben die Autobahn"
	if over(i): return
	for d in 4:
		var up := step(i, d); var low := step(i, d ^ 1)
		if up < 0 or not over(up): continue
		var side_road := is_road(t) and (linked(i, d ^ 2) or linked(i, d ^ 3))
		if is_ramp(t): p.msg = "Liegt schon"
		elif anchor[i] >= 0: p.msg = "Gebäude im Weg"
		elif is_round(t) or is_round(tile[low] if low >= 0 else 0): p.msg = "Kreisverkehr im Weg"
		elif wet[i] or slope[i]: p.msg = "Braucht ebenes, trockenes Land"
		elif is_rail(t): p.msg = "Schiene im Weg"
		elif is_road(t) and is_road(tile[up]): p.msg = "Diese Straße führt unten durch, setze sie daneben"
		elif side_road: p.msg = "Lass ein Feld Platz zwischen Straße und Autobahn"
		elif rise(i, d) > 2.0: p.msg = "Zu steil"
		elif low < 0 or anchor[low] >= 0 or wet[low] or is_rail(tile[low]) and not is_road(tile[low]) or is_gate(tile[low]): p.msg = "Braucht eine Straße davor"
		else:
			if not is_road(tile[low]): # add the missing piece of road
				var near := false
				for e in 4:
					var j := step(low, e); near = near or j >= 0 and j != i and is_road(tile[j]) and not is_ramp(tile[j])
				if not near: p.msg = "Braucht eine Straße davor"; continue
				p.stub = low; p.cells.append(low); p.cost += 35 if slope[low] else 10
			p.dir = d; p.msg = ""; return

## Height a ramp on cell i has to climb in direction d.
func rise(i: int, d: int) -> float:
	var e := ramp_top(i, d); return maxf(e[0], e[1]) - land[i]
func ramp_top(i: int, d: int) -> Array: # deck height at both ends of the upper edge, in rising a or b
	var a := i / N; var b := i % N; var out := []
	for k in 2:
		var x: int = a + (1 if d == 0 else 0 if d == 1 else k); var y: int = b + (0 if d == 2 else 1 if d == 3 else k); out.append(deck_at(x, y))
	return out
func deck_at(x: float, y: float) -> float: # anywhere on the motorway
	var a := mini(int(x) >> 1, M - 1) * 2; var b := mini(int(y) >> 1, M - 1) * 2; var u := (x - a) / 2; var v := (y - b) / 2
	return lerpf(lerpf(deck(a, b), deck(a + 2, b), u), lerpf(deck(a, b + 2), deck(a + 2, b + 2), u), v)

func _plan_area(p: Dictionary, i: int) -> void:
	var t := tile[i]
	if over(i):
		if p.tool == "doze": # the motorway goes first, whatever is below stays
			var k := block(i); var gone: Dictionary = p.get_or_add("deck", {})
			if gone.has(k): return
			gone[k] = true; p.cost += 20
			for j in block_cells(k) + _ramps_at(k):
				if j not in p.cells: p.cells.append(j)
			return
		if p.tool != "district": return
	match p.tool:
		"zone":
			var z: int = p.opt.zone
			if wet[i] or is_road(t) or is_round(t) or is_rail(t) or t == LINE or t == PARK or zone[i] == z or anchor[i] >= 0 and not stage[i]: return
			var price: int = ZONES[z][1]
			if zone[i] and kind_of(zone[i]) == kind_of(z):
				if price > ZONES[zone[i]][1]: p.cost += price - ZONES[zone[i]][1]
				elif anchor[i] >= 0 and stage[anchor[i]] > 1: return # too tall for less density
				p.cells.append(i); return
			if anchor[i] >= 0: return
			p.cost += price; p.cells.append(i)
		"tree":
			if not wet[i] and not zone[i] and anchor[i] < 0 and (t == 0 or is_tree(t) and t < 12): p.cost += 3; p.cells.append(i)
		"park":
			if not wet[i] and anchor[i] < 0 and not is_road(t) and not is_round(t) and not is_rail(t) and t != LINE and t != PARK: p.cost += 20; p.cells.append(i)
		"district":
			if not wet[i] and district[i] != p.opt.id: p.cells.append(i)
		"doze":
			if not t and not zone[i]: return
			if anchor[i] >= 0:
				if anchor[i] not in p.cells: p.cells.append(anchor[i]); p.cost += side(anchor[i]) ** 2
			elif is_tunnel(t):
				for j in [i, tunnels.get(i, i)]: if j not in p.cells: p.cells.append(j); p.cost += 20
			elif is_round(t):
				if i not in p.cells: p.cells.append_array(PackedInt32Array(ring(i))); p.cost += 9
			elif i not in p.cells: p.cells.append(i); p.cost += 1

func _ramps_at(k: int) -> Array:
	var out := []
	for i in block_cells(k):
		for d in 4:
			var j := step(i, d)
			if j >= 0 and tile[j] == RAMP + (d ^ 1): out.append(j)
	return out

func apply(p: Dictionary) -> bool:
	if p.msg or p.cells.is_empty() or p.has("hint"): return false
	if p.tool in SHAPING: return _apply_shape(p)
	if p.tool not in ["tree", "district"]: founded = true
	var touched := {}
	for i in p.cells:
		if p.tool == "doze" and anchor[i] == i:
			var s := side(i)
			for x in s:
				for y in s: touched[i + x * N + y] = true
		else: touched[i] = true
	if p.tool == "move":
		for x in side(p.old):
			for y in side(p.old): touched[p.old + x * N + y] = true
	for i in p.get("touched", {}): touched[i] = true
	var rest := {} # what is left of houses that stood partly in the way
	for q in p.get("raze", {}):
		for x in side(q):
			for y in side(q):
				var j: int = q + x * N + y
				if j not in p.cells: rest[j] = true
				touched[j] = true
	var before := _snap(touched.keys())
	if p.has("touched"): _earthwork(p)
	if p.has("smooth"): money -= p.cost; _log(before, touched.keys(), p.cost); history.back().ground = p.ground; return true
	for i in rest: _clear(i, true)
	if p.tool == "move": _carry(p); money -= p.cost; _log(before, touched.keys(), p.cost); return true
	if p.has("lanes"):
		for i in p.lanes: lane[i] = p.lanes[i]
		money -= p.cost; _log(before, touched.keys(), p.cost); _deed(p); return true
	for i in p.cells if p.has("touched") or rest else touched:
		match p.tool:
			"grid": _clear(i, false); tile[i] = ROAD
			"round": _clear(i, true)
			"tunnel": _clear(i, false); tile[i] = TUNNEL + p.dir_in if i == p.cells[0] else TUNNEL + (p.dir_in ^ 1) if i == p.cells[1] else ROAD
			"road", "avenue", "quiet", "main":
				var way := lane[i]; _clear(i, false); tile[i] = p.over.get(i, ROAD if wet[i] and p.tool != "main" else STREETS[p.tool][0]); lane[i] = way
			"highway":
				if not is_road(tile[i]) and not is_rail(tile[i]): _clear(i, false)
				high[block(i)] = 1
			"ramp": _clear(i, false); tile[i] = RAMP + p.dir if i == p.cells[0] else ROAD
			"rail": _clear(i, false); tile[i] = p.over.get(i, RAIL)
			"line": _clear(i, false); tile[i] = LINE
			"zone": zone[i] = p.opt.zone
			"tree": planted += 1; tile[i] = 6 if not is_tree(tile[i]) else mini(12, tile[i] + 1)
			"park": _clear(i, false); tile[i] = PARK
			"district": district[i] = p.opt.id
			"doze" when over(i) or p.get("deck", {}).has(block(i)): high[block(i)] = 0; way_traffic[block(i)] = 0
			"doze": _clear(i, anchor[i] >= 0 and stage[i] > 0)
			_: _clear(i, false); tile[i] = THINGS[p.tool].tile; anchor[i] = i if p.has("row") else p.origin; powered[i] = 1 if THINGS[p.tool].has("power") else 0
	if p.tool == "round":
		for k in 9: var j: int = p.ring + k / 3 * N + k % 3; zone[j] = 0; tile[j] = ROUND + k
	if THINGS.has(p.tool) and THINGS[p.tool].has("gift"): built[p.tool] = true
	if THINGS.has(p.tool) or p.tool == "doze": Marks._look(self)
	money -= p.cost
	_log(before, touched.keys(), p.cost); _deed(p)
	if THINGS.has(p.tool): for i in [p.origin] if p.has("origin") else p.cells: fresh[i] = true
	if p.has("ground"): history.back().ground = p.ground
	return true

func _deed(p: Dictionary) -> void: # the newspaper takes notes
	deeds[p.tool] = deeds.get(p.tool, 0) + p.cells.size()
	if p.has("raze"): deeds.raze = deeds.get("raze", 0) + p.raze.size()
	if STREETS.has(p.tool) or p.tool == "rail":
		for i in p.cells: if wet[i]: deeds.bridge = deeds.get("bridge", 0) + 1; last_bridge = i

## A line for bus, tram or metro through these stops. Closed when the last stop is the first one.
func add_line(kind_: String, stops: Array) -> bool:
	var cost := flow.line_cost(self, kind_, stops)
	if stops.size() < 2 or money < cost or lines.size() >= 24 or not has("lines") or kind_ == "metro" and not has("metro") or flow.course(self, kind_, stops).is_empty(): return false
	var n := 1
	while lines.any(func(l): return l.nr == n): n += 1
	money -= cost; lines.append({"kind": kind_, "nr": n, "name": str(n), "color": Flow.COLORS[(n - 1) % Flow.COLORS.size()], "stops": stops.duplicate(), "load": 0, "month": 0}); goals_dirty = true; deeds.ride = 1; founded = true; return true
func drop_line(n: int) -> void: lines.remove_at(n); goals_dirty = true

func _carry(p: Dictionary) -> void:
	var s := side(p.old); var t := tile[p.old]; var lv := level[p.old]; var on := powered[p.old]
	for x in s:
		for y in s: _clear(p.old + x * N + y, false)
	for i in p.cells: _clear(i, false); tile[i] = t; anchor[i] = p.origin if t != PARK else -1; powered[i] = on
	level[p.origin] = lv

func _earthwork(p: Dictionary) -> void: # the ground changes below a new street
	p.ground = {}
	for c in p.corners: p.ground[c] = [corner[c], p.corners[c]]; corner[c] = p.corners[c]
	_shape(p.touched.keys()); terrain_dirty = true

func _apply_shape(p: Dictionary) -> bool:
	var cells: Array = p.touched.keys(); var before := _snap(cells); var ground_ := {}
	for c in p.corners: ground_[c] = [corner[c], p.corners[c]]; corner[c] = p.corners[c]
	_shape(cells)
	for i in cells:
		if p.tool == "water": wet[i] = 1; _clear(i, false); district[i] = 0
		else: wet[i] = 0 # drained, or lifted out of the water
	money -= p.cost; terrain_dirty = true; _log(before, cells, p.cost); history.back().ground = ground_; return true

func extend(i: int) -> bool:
	var k := thing_at(i)
	if not EXTENDABLE.has(k) or level[i]: return false
	var cost: int = THINGS[k].price / 2
	if money < cost: return false
	var before := _snap([i]); level[i] = 1; fresh[i] = true; money -= cost; deeds.extend = 1; _log(before, [i], cost); return true

func _clear(i: int, keep_zone: bool) -> void:
	tile[i] = 0; anchor[i] = -1; stage[i] = 0; state[i] = 0; level[i] = 0; powered[i] = 0; traffic[i] = 0; lane[i] = 0; trash[i] = 0
	if not keep_zone: zone[i] = 0

func _snap(cells: Array) -> Dictionary:
	var d := {}
	for i in cells: d[i] = [tile[i], zone[i], anchor[i], stage[i], state[i], level[i], district[i], wet[i], corners_of(i), high[block(i)], lane[i]]
	return d

func _log(before: Dictionary, cells: Array, cost: int) -> void:
	for i in cells: changed[i] = true
	goals_dirty = true; history.append({"before": before, "after": _snap(cells), "cost": cost}); redo_stack.clear()
	if history.size() > 60: history.pop_front()

func _swap(from: Array, to: Array, want: String, set_: String, sign_: int) -> bool:
	if from.is_empty(): return false
	var h: Dictionary = from.back(); var now := _snap(h[want].keys())
	for i in now: # the city may have grown on these cells since
		if now[i] != h[want][i] and not (now[i][7] == h[want][i][7] and now[i][8] == h[want][i][8] and now[i][9] == h[want][i][9] and now[i][1] == h[want][i][1] and h[set_][i][1] == 0 and h[want][i][2] < 0 and now[i][2] < 0):
			from.pop_back(); return false
	for c in h.get("ground", {}): corner[c] = h.ground[c][0 if sign_ > 0 else 1]
	if h.has("ground"): _shape(now.keys()); terrain_dirty = true
	from.pop_back(); to.append(h); money += sign_ * h.cost; goals_dirty = true
	for i in h[set_]:
		var v: Array = h[set_][i]; tile[i] = v[0]; zone[i] = v[1]; anchor[i] = v[2]; stage[i] = v[3]; state[i] = v[4]; level[i] = v[5]; district[i] = v[6]; wet[i] = v[7]; high[block(i)] = v[9]; lane[i] = v[10]; changed[i] = true
	for k in built.keys():
		if THINGS[k].tile not in tile: built.erase(k)
	Marks._look(self)
	return true
func undo() -> bool: return _swap(history, redo_stack, "after", "before", 1)
func redo() -> bool: return _swap(redo_stack, history, "before", "after", -1)

# --- save ---------------------------------------------------------------

const SAVED := ["names", "earned", "mark_prize", "glad", "mend", "trash", "litter", "title", "slot", "rich", "all_unlocked", "opened", "steps", "content", "homes", "tile", "zone", "anchor", "stage", "state", "level", "district", "powered", "traffic", "land", "wet", "slope", "dirt", "value", "crime", "dense", "day", "money", "tax", "demand", "units", "units_relief", "caps", "power_use", "power_max", "power_trade", "edge_road", "points", "reached", "unlocked", "districts", "feed", "said", "wrecks", "watered", "fires", "storm", "disasters", "game_level", "water_use", "water_max", "laws", "funds", "loans", "eq", "health", "counts", "built", "arc_people", "empty_homes", "approval", "complaints", "fire_cover", "police_cover", "corner", "purse", "year_sum", "aid", "broke", "founded", "start", "high", "way_traffic", "way_links", "towns", "treaties", "spots", "joined", "tidy", "vacant", "lots", "ages", "wits", "lifespan", "lane", "lines", "bare", "noise", "soil", "guests", "old_town", "joy", "quests", "quest_log", "wins", "planted", "party", "deeds", "printed", "tale", "lately", "papers", "issue", "ink", "press", "last_bridge", "album", "riders", "workers"]
func save(path: String) -> bool:
	while _part: tick_some() # a day under way ends first
	var f := FileAccess.open(path, FileAccess.WRITE)
	if not f: return false
	var d := {"version": 1}
	for k in SAVED: d[k] = get(k)
	f.store_var(d); return true
func restore(path: String) -> bool:
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD) if path.ends_with(".stadt") else FileAccess.open(path, FileAccess.READ) # ready-made cities are packed
	if not f: return false
	var d = f.get_var()
	if not d is Dictionary or d.get("version") != 1: return false
	_fit(int(sqrt(d.tile.size()))); high.resize(M * M); way_traffic.resize(M * M); high.fill(0); way_traffic.fill(0); way_links = 0; treaties = {}; spots = {}; doors = {}; door_of = {}; title = "Meine Stadt"; slot = ""; rich = false; all_unlocked = false; steps = false; content = 0; joined = [false, false, false, false]; mood.resize(M * M); mood.fill(0); _name_towns(); stat = {}; vacant = {}; lots = {}; ages.clear(); lane.resize(N * N); lane.fill(0); trash.resize(N * N); trash.fill(0); litter = 0.0; litter_at = -1; haul.fill(0); haul_max = HAUL; haul_known = false; _served = false; cut_off = false; _buckets = []; _loads = PackedInt32Array(); for arr in [noise, soil]: arr.resize(M * M); arr.fill(0)
	_w = {}; _part = 0; _sites = {}; _sites_mark = ""; fresh = {}; riders = 0; workers = 1.0 # nothing of the last city may stay
	mend = true; names = {}; lines = []; bare = {}; guests = 0.0; old_town = 0; joy = 0.0; quests = []; quest_log = {}; wins = 0; earned = {}; marks = {}; mark_prize = 0; glad = 0; planted = 0; party = {}; deeds = {}; printed = {}; papers = []; issue = 0; ink = 0.0; tale = {}; lately = {}; press = 0; last_bridge = -1; album = []; flow = Flow.new(); purse = 0.0; year_sum = 0; aid = 0; broke = false
	for k in SAVED:
		if d.has(k): set(k, d[k])
	if not d.has("issue"): printed = {}; tale = {}; lately = {}; ink = 150.0 # before 0.25 the paper counted months
	if not press: press = absi(hash(title + str(start))) | 1 # before 0.21.2
	if d.tax.size() < 4: # before 0.12: every density was free, tall shops were offices
		opened = {}; tax.append(tax[1]); demand.append(0.0); units.append(0); units_relief.append(0); caps.append(1000)
		for i in N * N: zone[i] = OLD_ZONES.get(zone[i], zone[i]); if zone[i]: opened[zone[i]] = true
	elif not d.has("opened"): opened = {}
	if not d.has("corner"): _corners(); founded = true
	if not steps: # before 0.28 buildings were free and areas opened earlier: the city keeps all that
		for q in STEPS: for k in q[2]: if not k is int or reached >= {7: 2, 10: 3, 2: 4}[k]: opened[k] = true
		steps = true
	terrain_dirty = true; history.clear(); redo_stack.clear(); goals_dirty = true
	var recount: bool = not d.has("homes")
	if recount: units = [0, 0, 0, 0]; homes = [0, 0, 0]
	var where := [PackedInt32Array(), PackedInt32Array(), PackedInt32Array(), PackedInt32Array()] # so people have somewhere to go before the first census
	for i in N * N:
		changed[i] = true
		if anchor[i] == i and stage[i] and state[i] == OK: where[kind(i)].append(i)
		if recount and anchor[i] == i and stage[i] and state[i] == OK:
			units[kind(i)] += crowd(i)
			if kind(i) == 0: homes[grade_of(zone[i])] += crowd(i)
	flow.homes = where[0]; flow.shops = where[1]; flow.plants = where[2]; flow.works = where[1] + where[2] + where[3]; _wishes(); find_exits(); Marks._look(self); return true
