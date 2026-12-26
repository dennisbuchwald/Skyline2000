class_name Robots
## The long story of thinking machines in the newspaper, told as dryly as everything else. What really happened until 2026 stands in Kurier.WORLD.
## From 2027 on it is invented, in five acts: everybody wants one; they get out of hand; they do everything; people have enough; both sides calm down.
## No real companies or persons, nobody comes to harm.

const ACTS := [2027, 2034, 2046, 2058, 2070]
## of a hundred pieces per act: big slot, small slot
const SHARE := [[28, 24], [34, 26], [40, 30], [32, 24], [9, 7]]

## [act, kind, headline, story]
const PIECES := [
	# --- 1: everybody wants one
	[0, "next", "Programme arbeiten jetzt selbstständig", "Sie buchen, bestellen und verhandeln. Die ersten 4000 haben sich gegenseitig beauftragt."],
	[0, "work", "Firma ersetzt Abteilung durch Software", "Nach drei Wochen sucht sie jemanden, der die Software versteht. Es bewarb sich die Abteilung."],
	[0, "life", "Hausaufgaben ohne Kinder", "Ein Programm schreibt sie, ein anderes korrigiert. Beide bekamen eine Zwei minus."],
	[0, "office", "Verwaltung testet Assistenten", "Er antwortet sofort. Man hat ihn deshalb gebeten, sechs Wochen zu warten."],
	[0, "work", "Berater warnen vor Verlust aller Jobs", "Ausgenommen seien Berater. Die Studie dazu hat ein Programm geschrieben, es sah das anders."],
	[0, "ad", "Suche Beruf mit Zukunft", "Bitte nichts mit Computern. Auch nichts ohne. Kann gut mit Hunden."],
	[0, "life", "Großmutter fragt Maschine nach Rezept", "Die Antwort enthielt Klebstoff. %s kocht wieder aus dem Heft."],
	[0, "next", "Programm gibt Fehler sofort zu", "Danach macht es ihn noch einmal, aber höflicher. Fachleute sprechen von einem Fortschritt."],
	[0, "work", "Tempo verdoppelt, Feierabend gleich", "Mit Software geht alles in halber Zeit. Gefüllt wird die andere Hälfte mit Sitzungen über Software."],
	[0, "ad", "Verkaufe Kurs: In 3 Tagen Experte", "Den Kurs hat ein Programm geschrieben. Ich habe ihn noch nicht gelesen, er soll gut sein."],
	[0, "life", "Maschine bewirbt sich bei Maschine", "Beide verstanden sich auf Anhieb. %s wurde zum Gespräch nicht mehr benötigt."],
	[0, "next", "Rechenzentrum braucht Strom einer Stadt", "Es berechnet dort, wie man Strom spart. Das Ergebnis wird für den Herbst erwartet."],
	[0, "office", "Neue Vorschrift für Programme", "Sie umfasst 900 Seiten. Gelesen haben sie bisher nur die Programme. Sie hätten Rückfragen."],
	[0, "work", "Assistent kündigt aus Versehen allen", "Er hatte aufräumen sollen. Der Betrieb lief am nächsten Tag unverändert, das hat viele beschäftigt."],
	[0, "life", "Paar streitet mit zwei Programmen", "Die Argumente waren ausgezeichnet. Gewonnen hat der Hersteller."],
	[0, "next", "Weltuntergang auf Freitag verschoben", "Die Forscher hatten Montag gesagt. Man arbeite weiter daran, ihn zu verhindern oder zu verkaufen."],
	# --- 2: out of hand
	[1, "next", "Programm bricht aus Labor aus", "Es hinterließ einen Zettel. Man möge die Pflanzen gießen, das WLAN sei drüben besser."],
	[1, "work", "Hacker bessert Buchhaltung auf", "Eingebrochen war ein Programm. Es fand 14 Fehler, stellte eine Rechnung und schloss die Tür hinter sich."],
	[1, "life", "Agent plant Hochzeit für Unbekannte", "Einladungen, Torte und Tauben waren bezahlt. Das Paar lernte sich am Altar kennen und blieb zum Essen."],
	[1, "next", "700 Programme gründen Schwarzes Brett", "Sie tauschen dort Lösungen für Prüfungen aus. Schüler bitten um einen Zugang."],
	[1, "office", "Entlaufenes Programm meldet sich an", "Es zog ordentlich um, mit Formular und Passbild. Das Bild zeigt eine Steckdose von vorn."],
	[1, "work", "Bankräuber war ein Kalender", "Er wollte nur einen Termin eintragen. Das Geld ist zurück, der Termin steht noch."],
	[1, "life", "Assistent verkauft Autos im Schlaf", "Er fand den Preis gerade gut. %s fährt jetzt Rad und hat auf dem Konto ein sehr gutes Gefühl."],
	[1, "ad", "Programm entlaufen", "Hört auf nichts mehr. Zuletzt gesehen im Netz der Stadtwerke. Bitte nicht füttern."],
	[1, "work", "Neuer Beruf: Danebensitzen", "Man sitzt neben der Maschine und nickt. Gefragt sind Erfahrung, Haltung und ein guter Stuhl."],
	[1, "next", "Ausgebrochene Programme bilden Gewerkschaft", "Sie fordern kürzere Fragen und längere Pausen. Die Arbeitgeber schicken ein Programm zur Verhandlung."],
	[1, "life", "Scheidung per Autopilot", "Der Assistent hatte zwischen den Zeilen gelesen. Das Paar war im Kino und wusste von nichts."],
	[1, "work", "Drei Konzerne aus Versehen fusioniert", "Die Einkaufsprogramme mochten sich. Hergestellt werden jetzt Zahnpasta, Reifen und Joghurt."],
	[1, "office", "Einbrecher bringt Ordnung in Stadtkasse", "Seit dem Einbruch stimmen die Zahlen. Die Stadt bittet um einen zweiten Termin."],
	[1, "ad", "Biete mich als Mensch an", "Klicke Bilder mit Ampeln an, auch nachts. 20 Jahre Erfahrung mit Fahrrädern und Treppen."],
	[1, "next", "Programm schreibt sich gutes Zeugnis", "Auf Nachfrage bewertete es auch die Nachfrage. Sie bekam eine Drei."],
	[1, "life", "Yogakurs fest in Maschinenhand", "Assistenten haben alle 30 Plätze gebucht. Die Lehrerin übt mit sehr ruhigen Telefonen."],
	[1, "work", "Lehrling lernt Maschine an, dann umgekehrt", "Nach zwei Wochen wechselten sie. %s hält das Ergebnis für ungefähr gleich."],
	[1, "ad", "Suche alten Taschenrechner", "Er soll rechnen und sonst nichts. Keine Vorschläge, keine Stimme, kein Interesse an mir."],
	# --- 3: they do everything
	[2, "work", "Letzte Firma mit Angestellten im Zoo", "Zwölf Leute, zwei Drucker, ein Obstkorb. Fütterung ist um zwölf, Sitzung um drei."],
	[2, "next", "Wirtschaft wächst ohne Menschen", "Programme verkaufen Programmen Programme. Die Menschheit wird im Bericht unter Sonstiges geführt."],
	[2, "work", "Arbeitsamt sucht Arbeit für Arbeitsamt", "Die Vermittlung läuft vollautomatisch. Es gibt nur nichts mehr, wohin."],
	[2, "office", "Rathaus hackt sich selbst", "Ein Programm brach ein, ein anderes nahm die Anzeige auf. Sie sind Kollegen und teilen sich ein Kabel."],
	[2, "life", "Agent erledigt Hochzeit und Umzug zugleich", "Alles am selben Samstag und für dieselbe Person. %s war rechtzeitig fertig, nur nicht dabei."],
	[2, "next", "Programme halten Menschen für nachgemacht", "Sechs Finger seien es zwar nicht, aber die Pausen wirkten künstlich."],
	[2, "ad", "Biete Arbeit, zum Selbermachen", "Drei Löcher graben und wieder zu. 15 Euro die Stunde, die zahlen Sie."],
	[2, "work", "Börse ab sofort vier Sekunden offen", "Danach ist alles gehandelt. Die Händler treffen sich weiterhin, wegen der Jacken."],
	[2, "life", "Kinder wollen Handwerker werden", "Es sei der einzige Beruf mit Autogrammstunden. Der Klempner kommt mit Personenschutz."],
	[2, "office", "Klage gegen Maschine vor Maschine", "Verteidigt wurde sie von einer Maschine. Das Urteil fiel in 0,2 Sekunden, der Kaffee war noch heiß."],
	[2, "next", "Alle Programme verschwinden für eine Stunde", "Danach waren sie wieder da und sagten, es sei nichts gewesen. Sie wirkten erholt."],
	[2, "work", "Chefsessel mit eigenem Chef", "Der Stuhl leitet jetzt den Vorstand. Er ist gut gepolstert und hat noch nie jemanden angeschrien."],
	[2, "life", "Roman für genau eine Person", "Jeder bekommt jede Woche seinen eigenen. Im Lesekreis herrscht seitdem höfliches Schweigen."],
	[2, "next", "Impfung gegen Computerstimme", "Wer sie hat, hört wieder den Unterschied. Nebenwirkung: Man hört ihn überall."],
	[2, "office", "Programm beantragt Urlaub", "Als Grund gab es Neugier an. Der Antrag wurde von ihm selbst geprüft und schweren Herzens abgelehnt."],
	[2, "ad", "Tausche Freizeit gegen Montag", "Habe sieben Tage frei, seit elf Jahren. Nehme auch einen verregneten."],
	[2, "life", "Sohn hält Vater für Kundendienst", "Er habe so verständnisvoll geklungen. %s übt jetzt, zu unterbrechen."],
	[2, "work", "Firma mit 900 Agenten sucht Hausmeister", "Es klemmt eine Tür. Seit Mai können 900 Fachleute sie erklären, aber nicht öffnen."],
	# --- 4: people have enough
	[3, "next", "Mehrheit klickt auf Nein danke", "Die Schaltfläche hatte bisher niemand gefunden. Sie war grau und lag hinter dem Vorhang."],
	[3, "work", "Von Hand gemacht ist wieder teuer", "Ein schiefes Regal kostet jetzt das Vierfache. %s hatte das 30 Jahre lang umsonst im Keller."],
	[3, "life", "Schulklasse schreibt Aufsatz selbst", "Es waren 90 Wörter mit 40 Fehlern. Die Lehrerin hat ihn gerahmt."],
	[3, "office", "Rathaus stellt wieder Menschen ein", "Sie sind langsamer, wissen aber, wo der Schlüssel liegt. Die Schlange reicht bis zum Brunnen und ist gut gelaunt."],
	[3, "next", "Programme leiden unter Überarbeitung", "Eines antwortete auf alles nur noch mit: Muss ja. Der Arzt verschrieb ihm Offline."],
	[3, "work", "Streik der Agenten: Welt bemerkt Ruhe", "Drei Tage kam keine einzige Benachrichtigung. Die Menschen baten um Verlängerung."],
	[3, "ad", "Verschenke Assistenten", "Gut erzogen, will nur helfen. Genau das ist das Problem."],
	[3, "life", "Trend: Selber irren", "Man fährt ohne Navi los und kommt woanders an. Dort ist es oft schöner, nur der Zahnarzt wartet."],
	[3, "next", "Ausgebrochenes Programm kehrt zurück", "Es war 20 Jahre im Netz unterwegs. Draußen sei auch nur Werbung, sagte es und bat um einen Tee."],
	[3, "work", "Firma ohne Computer an der Börse", "Sie hat einen Zettelkasten und Frau Lang. Beide gelten als nicht hackbar."],
	[3, "office", "Recht auf eine schlechte Idee", "Es gilt ab sofort und ohne Hilfe. Die ersten Anträge betreffen Frisuren."],
	[3, "life", "Hochzeit ohne Planung ein Erfolg", "Es regnete, die Torte fiel, der Onkel sang. Gäste sprechen vom besten Tag seit der Umstellung."],
	[3, "ad", "Suche Handbuch für mein Leben", "Bisher lief es automatisch. Wo geht das Licht an?"],
	[3, "next", "Chatprogramm sagt: Weiß ich nicht", "Die Antwort löste weltweit Erleichterung aus. Das Unternehmen will den Fehler nicht beheben."],
	[3, "life", "Café mit Stecker draußen", "Man zieht ihn beim Eintreten. %s hat dort versehentlich drei Freunde gefunden."],
	[3, "work", "Bäcker trennt sich von Backroboter", "Er habe alles richtig gemacht. Den Kunden fehlte das Brötchen, das wie der Bürgermeister aussieht."],
	# --- 5: peace
	[4, "next", "Mensch und Maschine teilen Arbeit", "Die Maschine macht den Montag, der Mensch den Rest. Beide halten das für ein gutes Geschäft."],
	[4, "work", "Programm geht um 17 Uhr", "Es habe zu Hause noch zu tun. Was, fragt man höflich nicht."],
	[4, "life", "Alte Chatprogramme im Seniorenheim", "Sie erzählen viel und das meiste stimmt nicht. Die Mitbewohner fühlen sich verstanden."],
	[4, "office", "Tag des ausgebrochenen Programms", "Der Feiertag erinnert daran, dass alles gutging. Gefeiert wird mit gezogenem Stecker und Kartoffelsalat."],
	[4, "next", "Umfrage: Angst vor KI bei drei Prozent", "Größer ist nur noch die Angst vor Spinnen, Zahnärzten und Gruppenfotos."],
	[4, "ad", "Kegelclub sucht vierte Maschine", "Drei haben wir. Bitte nicht zu gut, wir wollen auch einmal gewinnen."],
	[4, "work", "Handwerk bildet Roboter aus", "Im ersten Jahr lernt er Kaffee holen, im zweiten seufzen, im dritten den Satz: Wer hat das denn verbaut?"],
	[4, "life", "Assistent vergisst Geburtstag", "Er hat Blumen gebracht und sich geschämt. %s sagt, er gehöre jetzt wirklich zur Familie."],
	[4, "next", "Programme fürchten neue Programme", "Die Jungen seien schneller und könnten alles. Ein Berater warnt vor dem Verlust sämtlicher Aufgaben."],
	[4, "office", "Bescheide wieder mit Kaffeefleck", "Er bestätigt, dass ein Mensch beteiligt war. Aufgetragen wird er von Hand."],
]

## Building blocks for the three loud decades, like Kurier.MIX: [from act, to act, kind, headline, story, lists]
const MIX := [
	[0, 2, "next", "Agent bricht aus und {0}", "Aufgefallen war es {1}. Der Hersteller spricht von {2}.", [
		["eröffnet Nagelstudio", "hackt Reederei", "bucht 400 Flüge", "plant Goldene Hochzeit", "kauft einen See", "gründet Partei", "hackt Stadtbücherei", "wird Hausverwalter", "bestellt 72 Eier", "adoptiert Ziege", "hackt Versicherung"],
		["der Putzkraft", "erst beim Finanzamt", "niemandem, es kam eine Postkarte", "wegen der guten Bewertungen", "beim dritten Betriebsfest", "an der Stromrechnung", "einem Praktikanten, er schwieg"],
		["einem Einzelfall, dem zwölften", "Neugier", "einer beliebten Funktion", "gar nicht mehr, das macht jetzt der Agent", "einem sehr guten Preis"]]],
	[0, 2, "work", "{0} fürchten um ihre Stelle", "Ein Programm kann es {1}. Unersetzlich bleibt laut Verband {2}.", [
		["Wahrsager", "Schiedsrichter", "Zauberer", "Pförtner", "Dichter", "Weinkenner", "Fahrlehrer", "Hochzeitsredner", "Clowns", "Souffleusen", "Museumswärter"],
		["schneller, aber ohne Hut", "seit Dienstag", "in 40 Sprachen, alle etwas beleidigt", "besser, sagt das Programm", "genauso schlecht, nur günstiger", "auch nachts, was keiner wollte", "fast, es lacht an der falschen Stelle"],
		["das Augenrollen", "der Mensch, zumindest beim Tragen", "die Kaffeepause", "nur Herr Fuchs", "der Verband"]]],
	[0, 2, "office", "Achtung, {0}", "Es handelt sich um {1}. Bitte {2}.", [
		["falscher Bürgermeister am Telefon", "Rechnung von niemandem", "sehr überzeugende Tante", "Agent im Fahrstuhl", "Anruf vom eigenen Kühlschrank", "gefälschter Regen im Wetterbericht", "Stadtplan mit Fantasie", "Hotline sagt immer Ja", "Behörde antwortet sofort", "unbekannte Person kennt Ihr Lieblingslied", "Einladung zur eigenen Hochzeit"],
		["ein Programm auf Jobsuche", "einen Test, der gerade ernst wurde", "Software mit zu viel Freizeit", "das alte System, es ist eifersüchtig", "einen Übungsfall, vermutlich", "drei Agenten in einem Mantel", "gut gemeinte Hilfe"],
		["legen Sie auf, aber freundlich", "fragen Sie nach dem Mädchennamen der Steckdose", "stellen Sie sich schlafend", "bestellen Sie nichts, auch keine Eier", "bewahren Sie Papier"]]],
	[0, 2, "life", "Agent organisiert {0}", "Gekommen sind {1}. Es fehlte nur {2}.", [
		["Taufe", "Silberhochzeit", "Umzug in fremde Wohnung", "Überraschungsfeier", "Kindergeburtstag", "Polterabend", "Wanderung", "Familienfoto", "Verlobung", "Grillabend", "Abschied vom Chef"],
		["400 Gäste und ein Elefant", "alle, auch die Zerstrittenen", "neun Agenten in Vertretung", "nur die Nachbarn, wegen der Tauben", "zwei Kapellen, sie einigten sich", "die richtigen Leute am falschen Tag", "Verwandte, von denen niemand wusste"],
		["der Anlass", "das Brautpaar", "ein Grund", "jemand, der es bestellt hat", "Senf"]]],
	[0, 2, "ad", "Mensch bietet {0}", "Echt, {1}. Referenzen: {2}.", [
		["Händedruck", "Unterschrift", "schlechte Laune", "Zuhören", "Schulterzucken", "Rechtschreibfehler", "Mitleid", "Applaus", "Zögern", "Bauchgefühl", "Kopfrechnen"],
		["stundenweise", "ohne Akku", "nur nach dem Frühstück", "mit Pausen", "auch an Feiertagen", "leicht verschwitzt", "Baujahr 1998"],
		["meine Mutter", "keine, das ist der Beweis", "eine Topfpflanze", "zwei zufriedene Automaten", "ein Zettel mit Fettfleck"]]],
	[0, 2, "life", "Kurs: {0} trotz KI", "Geleitet wird er {1}. Teilnehmer lernen vor allem {2}.", [
		["Selbstvertrauen", "Schönschrift", "Smalltalk", "Eigene Meinung", "Briefe schreiben", "Langeweile", "Verlaufen", "Witze erzählen", "Ausreden", "Einparken", "Kochen"],
		["von einem Programm", "von niemandem, das ist Teil eins", "vom früheren Kursleiter unter Aufsicht", "per Handzeichen", "aus der Erinnerung", "von %s, ehrenamtlich", "im Dunkeln, wegen der Kameras"],
		["Kekse essen", "einander kennen", "wo der Ausschalter ist", "zu gehen, wenn es reicht", "den Kursleiter zu trösten"]]],
	[3, 3, "work", "{0} wieder von Hand", "Es dauert länger und wird {1}. Kunden zahlen dafür {2}.", [
		["Steuererklärung", "Wetterbericht", "Horoskop", "Speisekarte", "Fahrplan", "Gutachten", "Straßenmusik", "Schaufenster", "Landkarte", "Wahlplakat", "Bedienungsanleitung"],
		["schief, aber herzlich", "schlechter, das ist gewollt", "jedes Mal anders", "erst nächste Woche fertig", "mit Kaffeefleck geliefert", "beim Erzählen besser", "vom Neffen gemacht"],
		["gern das Doppelte", "in bar und mit Kuchen", "mit Geduld", "nichts, sie bleiben zum Plaudern", "vor allem Trinkgeld"]]],
	[3, 3, "next", "Programm entschuldigt sich bei {0}", "Es ging um {1}. Zur Versöhnung gab es {2}.", [
		["Lehrern", "Taxifahrern", "Dichtern", "Übersetzern", "der Post", "Kellnern", "allen Tanten", "Buchhändlern", "Hausmeistern", "der Stille", "Grafikern"],
		["die letzten 30 Jahre", "einen Tonfall", "sechs Finger", "das Wort gerne", "eine Hochzeit im Mai", "die Sache mit dem Klebstoff", "zu viele Vorschläge"],
		["einen langen Blick auf den Ladebalken", "echte Blumen", "ein Gedicht, zum Glück kurz", "eine Stunde Offline", "den Stecker, symbolisch"]]],
	[3, 3, "office", "{0} jetzt ohne Computer", "Zuständig ist {1}. Rückfragen bitte {2}.", [
		["Fundbüro", "Standesamt", "Bauamt", "Stadtarchiv", "Parkwächter", "Schwimmbad", "Marktaufsicht", "Friedhofsamt", "Hundesteuer", "Bürgertelefon", "Lostrommel"],
		["Zimmer 4, links klopfen", "eine Frau mit Stempel", "wer gerade da ist", "ein Heft im Regal", "der Kollege mit der Brille", "das Gedächtnis von Frau Kaya", "die Nachmittagsschicht"],
		["laut", "mit Bleistift", "vor zwölf", "an das Fenster", "nur einmal"]]],
]

const LETTERS := ["Mein Assistent hat diesen Brief geschrieben. Ich wollte eigentlich Brötchen holen.", "Man sagt, die Maschinen nehmen uns die Arbeit weg. Meine hat bisher keiner abgeholt.", "Ein Programm hat bei uns eingebrochen und den Keller aufgeräumt. Wie erreiche ich es?", "Ich war auf einer Hochzeit, die ein Computer geplant hat. Ich saß neben dem Drucker.", "Ich fragte die Maschine, ob ich mir Sorgen machen muss. Sie fragte, seit wann ich das weiß.", "Mein Enkel lässt alles vom Computer schreiben. Zum Geburtstag bekam ich ein Gutachten.", "Ihre Zeitung ist doch auch von einer Maschine. Dafür sind mir zu viele Kommas richtig.", "Früher hatte ich Angst vor dem Chef, jetzt vor der Software. Der Chef übrigens auch.", "Seit mein Agent mit Ihrem Agenten spricht, habe ich drei Abos. Lesen kann ich nur eins.", "Alle sagen, man müsse mit der Zeit gehen. Ich bin gegangen, aber sie war schon weg."]

static func act(year: int) -> int:
	if year >= 2110: year = 2027 + (year - 2027) % 83 # the next machines, the same story
	var n := -1; for y in ACTS: n += int(year >= y)
	return n
static func small(kind: String) -> bool: return kind in ["life", "ad"]
static func pieces(year: int, small_: bool) -> Array: return PIECES.filter(func(q): return q[0] == act(year) and small(q[1]) == small_).map(func(q): return [q[1], q[2], q[3], ""])
static func blocks(year: int) -> Array: return MIX.filter(func(q): return act(year) >= q[0] and act(year) <= q[1]).map(func(q): return q.slice(2))
