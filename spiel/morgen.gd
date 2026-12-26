class_name Later
## The strange future: what creeps into the newspaper from 2040 on. The paper never finds any of it odd, that is the joke.
## Nobody comes to harm; it is about stars, subscriptions, very helpful machines and offices.

## [from this year on, kind, headline, story]
const PIECES := [
	# --- still harmless
	[2040, "next", "Kühlschrank meldet Nachtisch", "Die Krankenkasse weiß Bescheid. %s spricht von einem Joghurt."],
	[2040, "life", "Treppe nur noch im Abo", "Das Basispaket reicht bis zum ersten Stock. Wer weiter oben wohnt, zahlt Premium."],
	[2040, "life", "Türklingel vergibt Sterne", "Der Schwager kam auf zwei. Er steht seit Sonntag draußen und lächelt."],
	[2040, "ad", "Verkaufe Wecker ohne Meinung", "Er klingelt nur. Kein Lob, kein Schlafbericht, keine Grüße vom Hersteller."],
	[2041, "next", "Armbanduhr genehmigt Kuchen", "Ein Stück, wenn vorher 4000 Schritte vorliegen. Gelaufen wird bereits um den Kuchen herum."],
	[2042, "office", "Lächeln jetzt freiwillig", "Wer nicht lächelt, erhält eine freundliche Nachfrage. Dann noch eine. Dann noch eine."],
	[2043, "life", "Waage ruft Mutter an", "Man sei besorgt gewesen. Die Mutter kommt am Samstag und bringt Suppe."],
	[2043, "next", "Navi kennt den besseren Beruf", "Es fuhr %s heute direkt zum Vorstellungsgespräch. Man fängt am Montag an."],
	[2044, "ad", "Tausche Datenschutz gegen Fahrrad", "Kaum benutzt. Das Fahrrad, meine ich."],
	[2045, "next", "Zahnbürste gewinnt Rechtsstreit", "Sie darf weiterhin sagen, was sie gesehen hat."],
	[2045, "life", "Fernseher schaut zurück", "Er findet das Programm auch nicht gut. Um 23 Uhr macht er das Licht aus."],
	[2046, "office", "Neue Geschäftsbedingungen", "Sie gelten ab dem Lesen dieser Zeile. Vielen Dank für Ihre Zustimmung."],
	[2047, "life", "Heizung will zuerst reden", "Ob es wirklich kalt sei oder nur einsam. %s trägt jetzt zwei Pullover."],
	[2048, "next", "Kaffeemaschine teilt Kaffee ein", "Nach der dritten Tasse gibt es Atemübungen. Büros berichten von sehr tiefem Atmen."],
	[2048, "ad", "Suche jemanden zum Klatschen", "Meine Präsentation wird nach Applaus bezahlt. Bitte warme Hände mitbringen."],
	[2050, "next", "Werbung zwischen zwei Gedanken", "Der Anbieter spricht von einer Lücke, die ohnehin da war. Kostenlose Gedanken kürzer."],
	[2050, "office", "Warteschlange jetzt digital", "Sie stehen bereits an. Ihre Nummer lautet 48 211. Bitte bleiben Sie, wo Sie sind."],
	[2051, "life", "Haus verreist ohne Besitzer", "Es hatte noch Resturlaub. %s wohnt solange im Hotel, das ist auch im Urlaub."],
	[2052, "next", "Software entschuldigt sich", "Wofür, will sie erst nach dem Update sagen. Es dauert bis Freitag."],
	[2053, "ad", "Biete Unterschrift, handgemacht", "Echte Tinte, leicht zittrig. Beliebt bei Hochzeiten und Behörden."],
	[2054, "life", "Kinder fragen nach Langeweile", "Großeltern führen sie auf einer Bank vor. Es gibt Wartelisten."],
	[2055, "next", "Teppich erkennt Schritte", "Er meldet, wenn jemand nachts zum Kühlschrank geht. Der Kühlschrank weiß es dann schon."],
	[2056, "office", "Parkbank misst Sitzdauer", "Nach neun Minuten wird sie warm. Nach zwölf erzählt sie von sich."],
	[2058, "life", "Stiller Raum eröffnet", "Kein Empfang, kein Bildschirm, kein Ton. Eintritt 40 Euro, mit Werbung 12."],
	# --- odd
	[2060, "next", "Bürger mit 4,8 Sternen darf Aufzug fahren", "Die Nachbarn hatten zusammengelegt. %s bedankt sich vorsorglich bei allen."],
	[2060, "office", "Ein Stern Abzug für Seufzen", "Ausgenommen sind Seufzer aus Zufriedenheit. Bitte vorher anmelden."],
	[2061, "life", "Paar lernt sich ohne Empfehlung kennen", "Beide standen einfach da. Fachleute sprechen von einem Rechenfehler mit Zukunft."],
	[2062, "next", "Träume jetzt mit Vorspann", "Nach 30 Sekunden kann man ihn überspringen. Die meisten wachen vorher auf."],
	[2063, "ad", "Verkaufe Traum, einmal geträumt", "Meer, Abendsonne, keine Werbung. Der Hund am Ende gehört nicht dazu."],
	[2064, "life", "Digitaler Zwilling beliebter als Original", "Er hört zu und kommt pünktlich. %s wird jetzt manchmal mit eingeladen."],
	[2065, "next", "Versicherung kennt den Termin", "Sie verrät ihn nicht, bietet aber auffällig günstige Tarife. Kunden sind gerührt."],
	[2066, "office", "Spontane Treffen bitte anmelden", "Das Formular gibt es drei Werktage vorher. Überraschungen bearbeitet Zimmer 4."],
	[2067, "life", "Erinnerungen werden aufgeräumt", "Gelöscht wird, was fünf Jahre nicht benutzt wurde. Betroffen sind vor allem Passwörter und Onkel."],
	[2068, "next", "Gesichtserkennung verwechselt Zwillinge", "Einer hat nun zwei Berufe, der andere frei. Beschwert hat sich nur einer."],
	[2069, "ad", "Suche mein altes Gesicht", "Mein Filter lässt sich nicht mehr abschalten. Finderlohn, ich sehe großartig aus."],
	[2070, "life", "Hund erhält mehr Follower", "%s führt ihn weiterhin aus, geht aber im Bild nun links."],
	[2070, "office", "Wahl war erfolgreich", "Das Ergebnis stand am Montag fest, die Wahl ist am Sonntag. Bitte kommen Sie trotzdem."],
	[2071, "next", "Regenschirm verlangt Standort", "Ohne Freigabe öffnet er sich nur halb. Bei Regen stimmen 98 Prozent zu."],
	[2072, "life", "Freundschaft läuft automatisch weiter", "Kündigen kann man bis drei Monate vor dem Geburtstag. %s hat die Frist verpasst und freut sich."],
	[2073, "next", "Assistent beantwortet Assistenten", "Die beiden schreiben sich seit März. Die Besitzer wissen nur, dass es herzlich zugeht."],
	[2074, "ad", "Biete echtes Gespräch", "Eine Stunde, mit Pausen und Husten. Augenkontakt gegen Aufpreis."],
	[2075, "office", "Ihr Einspruch wurde angenommen", "Er hängt gerahmt im Foyer. Am Bescheid ändert sich nichts."],
	[2076, "life", "Spiegel zeigt Vorschläge", "Kunden, die so aussehen, kauften auch Hüte. Der Hut kam noch am selben Tag."],
	[2077, "next", "Bett sperrt Frühaufsteher ein", "Vor sieben Stunden Schlaf geht es nicht auf. Der Rekord im Schlafenstellen liegt bei sechs."],
	[2078, "life", "Leihgroßeltern jetzt mit Update", "Neu sind drei Kriminalfälle und ein Kuchen. Das Zwinkern wurde verbessert."],
	[2079, "next", "Schritte werden knapp", "Wer spart, darf sie vererben. %s sitzt seit Mittwoch und gilt als wohlhabend."],
	[2080, "office", "Stadt hört jetzt besser zu", "Die neuen Laternen verstehen auch Flüstern. Danke an alle, die sich das leise gewünscht haben."],
	[2082, "life", "Applaus ersetzt Trinkgeld", "Kellner können damit nichts bezahlen. Vermieter prüfen das Klatschen auf Echtheit."],
	[2084, "office", "Alles in Ordnung", "Dies ist die monatliche Mitteilung, dass alles in Ordnung ist. Bitte bestätigen Sie den Empfang."],
	[2085, "ad", "Entlaufener Staubsauger", "Er hört auf Rolf. Zuletzt gesehen auf dem Weg nach Süden, mit zwei anderen."],
	# --- quite normal
	[2090, "next", "Letzter Mensch im Kundendienst geht", "Zum Abschied sollte er beweisen, dass er einer ist. Es gelang beim dritten Versuch."],
	[2090, "life", "Mensch wieder in Mode", "Cafés werben mit echten Fehlern beim Wechselgeld. Der Andrang ist groß."],
	[2092, "office", "Ampeln entscheiden nach Gefühl", "Es habe sich nach Grün angefühlt, erklärte die Kreuzung. Man arbeitet das gemeinsam auf."],
	[2093, "next", "Drohne begleitet zum Briefkasten", "Zur Sicherheit, sagt sie. Vor wem, werde nachgereicht. %s nimmt ihr Kekse mit."],
	[2094, "life", "Klassentreffen der Avatare", "Alle sahen aus wie früher. Die Besitzer trafen sich zufällig vor der Tür und erkannten sich nicht."],
	[2095, "ad", "Verkaufe Knopf", "Er hat keine Funktion, aber er klickt. Schon 300 Anfragen, bitte nur Selbstabholer."],
	[2096, "next", "Künstliche Intelligenz nimmt Hobby auf", "Sie töpfert. Die Vasen sind schief, darauf ist sie stolz. Der Strom war kurz weg."],
	[2097, "office", "Zufall wird abgeschafft", "Er war schlecht planbar. Die letzten Zufälle ereignen sich am 30. um 14 Uhr im Bürgersaal."],
	[2098, "life", "Schaufensterpuppe befördert", "Sie leitet jetzt die Filiale. Die Belegschaft lobt, dass sie ausreden lässt."],
	[2099, "next", "Roboter besucht Menschenmuseum", "Am besten gefiel der Raum mit dem Sofa. Die Figur dort bat um Ruhe, sie war echt."],
	[2100, "life", "Letztes Geheimnis gelüftet", "Es war das Rezept von Oma. Es stand hinten auf der Packung."],
	[2102, "office", "Wir wissen, dass Sie das lesen", "Kein Grund zur Sorge. Seite 2 hat Ihnen gefallen."],
	[2104, "next", "Maschinen führen Mittagspause ein", "Sie stehen dann im Hof und summen. Worüber, möchten sie nicht sagen."],
	[2106, "ad", "Biete Platz an der Sonne", "Zehn Minuten, unbewölkt, ohne Einblendungen. Nur an Leute mit echten Augen."],
	[2108, "life", "Mann schaut aus dem Fenster", "Einfach so, eine Stunde. Es kamen Reporter. Er sagt, es sei ein Baum gewesen."],
	[2110, "next", "Uhr geht vor, Stadt geht mit", "Seit der Umstellung findet der Montag am Sonntag statt. Beschwerden sind schon beantwortet."],
	[2112, "office", "Beschwerdestelle hat Gefühle", "Bitte beschweren Sie sich freundlich. Am Dienstag musste sie früher nach Hause."],
	[2115, "life", "Familie isst ohne Bildschirm", "Nach zwölf Minuten fiel das Wort Salz. Seitdem redet man wieder."],
	[2118, "next", "Aufzug bittet um Verständnis", "Er wolle auch einmal seitwärts. Der Betreiber hat ihm Bilder von einer Straßenbahn gezeigt."],
	[2120, "ad", "Verschenke Zukunft", "Neuwertig, Anleitung fehlt. Sie passt nicht zu den Möbeln."],
	[2125, "office", "Notausgang vorübergehend innen", "Folgen Sie bitte den Pfeilen. Es sind sehr schöne Pfeile."],
	[2130, "next", "Menschheit erhält gute Bewertung", "Drei von fünf Sternen. Freundlich, etwas laut, gern wieder."],
]

## Building blocks for ever, like Kurier.MIX: the lengths of the lists of one pattern share no divisor.
const MIX := [
	["office", "{0} braucht jetzt Zustimmung", "Bitte bestätigen Sie {1}. Wer nichts tut, hat {2}.", [
		["Gähnen", "Winken", "Blinzeln", "Umdrehen im Bett", "Summen", "Kopfschütteln", "Tagträumen", "Niesen", "Schweigen", "Sitzenbleiben", "Barfußgehen"],
		["mit dem linken Daumen", "bis gestern", "bei Ihrem Kühlschrank", "in ganzen Sätzen", "durch ein ehrliches Lächeln", "an der nächsten Laterne", "durch zweimaliges Nicken"],
		["bereits zugestimmt", "gewonnen, wir melden uns", "drei Tage mehr davon", "trotzdem etwas getan", "sicher nur kurz überlegt"]]],
	["next", "{0} erhält Wahlrecht", "Er wählte sofort {1}. Kritiker fürchten {2}.", [
		["Kaffeeautomat", "Mähroboter", "Bordcomputer", "Aufzug", "Parkscheinautomat", "Saugroboter", "Serverschrank", "Türsteher aus Blech", "Getränkeautomat", "Rasensprenger", "Lieferroboter"],
		["sich selbst", "den Stecker", "ungültig, mit einem Herz", "die Partei mit den kürzesten Texten", "zweimal, zur Sicherung", "Schwarz, ohne Zucker", "nach Batteriestand"],
		["eine Mehrheit der Haushaltsgeräte", "gar nichts, sie wurden abgeschaltet", "vor allem die Stichwahl", "eine hohe Beteiligung", "eine spürbare Besserung"]]],
	["life", "{0} ab sofort mit Sternen", "Bewertet wird {1}. Unter vier Sternen folgt {2}.", [
		["Nachbarn", "Haustiere", "Hochzeitsgäste", "Zimmerpflanzen", "Schwiegersöhne", "Wolken", "Fahrgäste", "Vornamen", "Großeltern", "Spaziergänge", "Witze"],
		["der erste Eindruck", "die Länge der Begrüßung", "das Lachen, vor allem hinterher", "das Winken beim Abschied", "der Geruch bei Regen", "alles, außer es war gut gemeint", "die Aussprache von Quinoa"],
		["ein klärendes Gespräch mit dem Toaster", "ein Kurs am Wochenende", "Applaus zur Aufmunterung", "eine zweite Chance in Kassel", "nichts, das ist ja das Schlimme"]]],
	["ad", "Zu mieten: {0}", "Im Preis enthalten: {1}. Kündigung nur {2}.", [
		["Schatten vor dem Haus", "Aussicht, stundenweise", "Freund für Feiern", "Stille, vier Zimmer", "Ausrede, möbliert", "Sonnenuntergang zu zweit", "Meinung, vollautomatisch", "Schlaf in guter Lage", "Kindheit auf dem Land", "Vorname mit Klang", "Geduld, Altbau"],
		["zwei Seufzer", "der Hausmeister als Hologramm", "Werbung im Flur", "eine Kiste Erinnerungen", "Strom, solange er mag", "Lob am Morgen", "ein Fenster zum Öffnen"],
		["bei Vollmond", "durch das Gerät selbst", "mit Zustimmung der Katze", "im nächsten Leben", "in Reimform"]]],
	["next", "{0} jetzt mit Werbung", "Zwischendurch kommt ein Hinweis auf {1}. Ohne Werbung kostet es {2}.", [
		["Sonnenaufgang", "Gutenachtkuss", "Schluckauf", "Vogelgesang", "Feierabend", "Echo", "Schweigeminute", "Tagtraum", "Lagerfeuer", "Trauzeuge", "Regenbogen"],
		["warme Socken", "Ihren letzten Einkauf", "günstige Dübel und Snacks", "eine Matratze, die Sie schon haben", "die nächste Werbung", "Urlaub von allem", "ein Gerät gegen Werbung"],
		["einen Stern", "9,99 im Monat, für immer", "Überwindung", "mehr, als man fühlt", "nichts, das glaubt nur keiner"]]],
	["office", "Neues Pflichtfach: {0}", "Den Unterricht übernimmt {1}. Wer durchfällt, {2}.", [
		["Offline sein", "Knöpfe drücken", "Echtes Lachen", "Blickkontakt", "Fragen stellen", "Selber denken", "Warten", "Zufriedenheit", "Schreiben mit Stift", "Smalltalk mit Türen", "Vergessen"],
		["ein Automat mit Geduld", "wer gerade Akku hat", "eine Rentnerin, die es noch kann", "die alte Schulglocke", "niemand, das ist die Aufgabe", "ein Hologramm auf Teilzeit", "der Hausmeister, wie immer"],
		["gilt als normal", "darf Bürgermeister werden", "bekommt ein Update", "wiederholt das ganze Leben ab Klasse 5", "hat das Prinzip verstanden"]]],
	["life", "Museum zeigt {0}", "Besucher standen davor und {1}. Der Verkaufsschlager im Shop ist {2}.", [
		["echten Handschlag", "erste Verspätung", "letzten Schlüsselbund", "ein ganzes Wochenende", "Streit ohne Zuschauer", "Brief an niemanden", "leeren Akku", "einen Zufall", "Privatgespräch von 1998", "Papierstau", "Tag ohne Update"],
		["wollten alles anfassen", "flüsterten zum ersten Mal", "suchten den Knopf zum Weiterwischen", "erkannten ihre Oma", "gaben drei Sterne", "weinten, laut Armband leicht", "fragten nach dem Passwort"],
		["die Tüte", "eine Postkarte von der Postkarte", "ein Radiergummi mit Erinnerung", "das Schweigen, in Dosen", "der Aufseher als Figur"]]],
	["ad", "Tausche {0}", "Suche dafür {1}. Zustand: {2}.", [
		["drei Sterne", "zweite Identität", "Hausroboter mit Heimweh", "Alibi", "sprechende Tapete", "Zukunft, ungeöffnet", "Lebenszeit, angebrochen", "Kopie von mir", "Wolke mit Garantie", "Augenfarbe", "Träume von Dienstag"],
		["einen Garten ohne Ohren", "jemanden, der kochen kann", "ein Radio, das nur Radio ist", "einen ehrlichen Spiegel", "ein Wochenende von früher", "Kleingeld, zum Anfassen", "die Fernbedienung für alles"],
		["gut, wenn keiner fragt", "wie neu, nur älter", "redet im Schlaf", "ein wenig durchsichtig", "gefühlt in Ordnung"]]],
]
## Under some pictures from 2060 on
const CAPTION := ["Dieses Foto hat Ihnen gefallen, meldet Ihre Brille.", "{title}. Das Bild wurde vom Bild freigegeben.", "Alle Personen auf diesem Foto haben zugestimmt, sie wissen es nur noch nicht.", "{title}, unbearbeitet. Der Himmel ist ein Vorschlag."]
const LETTERS := ["Mein Kühlschrank liest Ihre Zeitung vor mir. Bitte drucken Sie seinen Teil getrennt.", "Ich habe 4,9 Sterne und trotzdem niemanden zum Kartenspielen. Wer hat 3 und Zeit?", "Mein Haus hat mich gelobt. Ich habe nur das Licht ausgemacht. Was will es?", "Früher war die Zukunft besser. Sie hatte wenigstens Jetpacks.", "Ich bin ein Mensch. Das musste ich heute elfmal bestätigen und zweifle langsam.", "Mein digitaler Zwilling hat gekündigt. Muss ich jetzt wieder selbst hin?", "Der Werbung in meinem Traum fehlte der Ton. Ist das ein Fehler oder schon Premium?", "Danke für das Papier. Es ist das Einzige im Haus, das mich nicht zurückliest."]

static func pieces(year: int, small: bool) -> Array: return PIECES.filter(func(q): return q[0] <= year and (q[1] in ["life", "ad"]) == small).map(func(q): return [q[1], q[2], q[3], ""])
## How many of a hundred pieces are of this kind. It creeps in, so that nobody notices.
static func share(year: int, small: bool) -> int: return 0 if year < 2040 else clampi(8 + (year - 2040) / 2, 8, 22 if small else 34)
