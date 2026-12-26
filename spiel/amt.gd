class_name Bureau
## Everyday trouble of the country: cables that never arrive, holes in the network, forms for everything, and the years with the masks.
## As dry as the rest. What really happened stands in Kurier.WORLD; nobody is mocked for being ill.

## of a hundred pieces: big slot, small slot
const SHARE := [15, 13]

## [from year, to year, kind, headline, story]
const PIECES := [
	# --- cables and holes in the network
	[2003, 2030, "office", "Schnelles Internet kommt nächstes Jahr", "Es ist dieselbe Mitteilung wie letztes Jahr. Man habe sie aus Gründen der Sparsamkeit wiederverwendet."],
	[2008, 2060, "life", "Empfang nur auf dem Garagendach", "%s telefoniert dort seit Jahren. Bei Regen gehen Gespräche schneller zu Ende, das spart Gebühren."],
	[2010, 2070, "office", "Straße zum dritten Mal geöffnet", "Erst Wasser, dann Strom, jetzt Glasfaser. Die Bagger grüßen sich. Ein Reißverschluss wird geprüft."],
	[2010, 2070, "work", "Glasfaser liegt bis zur Grundstücksgrenze", "Für die letzten neun Meter ist eine andere Firma zuständig. Sie sucht noch die Grenze."],
	[2010, 2080, "life", "Dorf hat Internet, wenn Müllers schlafen", "Ab 22 Uhr geht es. Der Gemeinderat hat Müllers einen Kuchen gebracht und ein Kissen."],
	[2012, 2070, "next", "Funkloch jetzt mit Wegweiser", "Wanderer kommen von weit her wegen der Ruhe. Der Mobilfunkanbieter prüft Eintritt."],
	[2012, 2060, "ad", "Leitung abzugeben, nehme Brieftaube", "Die Taube ist schneller und kennt den Weg. Bitte keine Angebote per Mail, sie kommen nicht an."],
	[2014, 2070, "work", "Firma schickt Daten mit dem Fahrrad", "Der Bote schafft 4 Terabyte in zwölf Minuten. Bergab gilt er als schnellste Leitung im Landkreis."],
	[2015, 2060, "life", "Vertreter verkauft Glasfaser zum achten Mal", "Alle Nachbarn haben unterschrieben. Ein Kabel hat noch keiner gesehen, aber den Vertreter mag man."],
	[2016, 2070, "office", "Funkmast genehmigt, Standort nicht", "Alle wollen Empfang, keiner den Mast. Man einigte sich auf das Nachbardorf, dort denkt man ebenso."],
	[2018, 2060, "life", "Video lädt seit Pfingsten", "%s hat inzwischen das Buch gelesen. Es sei besser, aber ohne den drehenden Kreis."],
	[2020, 2080, "work", "Förderantrag für Glasfaser nur online", "Das Portal braucht eine schnelle Leitung. Die betroffenen Gemeinden bitten um Geduld oder ein Fax."],
	[2024, 2090, "next", "Mond hat Empfang, Umland wartet", "Vier Balken im Krater. Auf der Landstraße dahinter hilft weiterhin Winken."],
	[2030, 2045, "office", "Letztes Funkloch steht unter Denkmalschutz", "Es ist das letzte von noch 400. Führungen samstags, Telefone bleiben von selbst aus."],
	[2045, 2080, "work", "Glasfaser fertig, Technik veraltet", "Der letzte Haushalt ist angeschlossen. Die Bagger drehen um und beginnen vorne mit dem Nachfolger."],
	[2070, 9999, "office", "Ausbau im Plan, Plan wird gesucht", "Er lag zuletzt bei den Urenkeln des Projektleiters. Bis dahin gilt der Zeitplan als eingehalten."],
	# --- forms
	[2002, 9999, "office", "Zuständig ist Zimmer 12", "Zimmer 12 verweist auf Zimmer 3. Zimmer 3 ist eine Besenkammer, dort ging es dann schnell."],
	[2002, 9999, "work", "Bäcker backt zwei Stunden, dokumentiert sechs", "Die Brötchen sind gut, die Akte ist hervorragend. Kunden dürfen beides mitnehmen."],
	[2002, 9999, "work", "Betrieb gründet Abteilung für Formulare", "Sie ist nach drei Monaten die größte. Hergestellt wird nebenher noch ein Stuhl im Jahr."],
	[2004, 9999, "life", "Hochzeit scheitert an Heftklammer", "Die Urkunde muss lose vorliegen. %s hat sie entfernt, nun fehlt der Nachweis der Klammer."],
	[2005, 9999, "office", "Behörde schafft Vorschrift ab", "Die Abschaffung regeln zwei neue. Der Abbau liegt damit bei plus eins, Tendenz erfreulich."],
	[2006, 9999, "work", "Gründer wartet auf Stempel", "Die Idee war neu, als er den Antrag stellte. Inzwischen gibt es dafür ein Museum."],
	[2008, 9999, "ad", "Suche Anlage C", "Zahle gut. Nehme auch eine gebrauchte, wenn das Aktenzeichen noch lesbar ist."],
	[2010, 9999, "office", "Digitales Amt bittet um Ausdruck", "Den Ausdruck bitte einscannen und persönlich vorbeibringen. Der Vorgang ist sonst nicht papierlos."],
	[2010, 9999, "life", "Baum gefällt, Bescheid erhalten", "Der Sturm war nicht angemeldet. %s vertritt den Baum im Widerspruchsverfahren."],
	[2012, 9999, "work", "Brücke gesperrt, Umleitung über Gutachten", "Es umfasst 1100 Seiten und trägt nach Angaben der Prüfer deutlich mehr als die Brücke."],
	[2012, 9999, "work", "Windrad fertig, Genehmigung unterwegs", "Der Antrag wurde mit zwei Lastwagen geliefert. Einer davon hatte keine Genehmigung für die Straße."],
	[2014, 9999, "office", "Beschleunigung verzögert sich", "Das Gesetz für schnellere Verfahren ist im Verfahren. Mit einem Ergebnis ist nach den Ferien der übernächsten Kinder zu rechnen."],
	[2015, 9999, "ad", "Biete Platz in der Warteschlange", "Vor mir nur noch elf. Seit 2009 gepflegt, mit Klappstuhl und netten Nachbarn."],
	[2016, 9999, "life", "Kindergeburtstag erfüllt alle Auflagen", "Topfschlagen mit Helm, Sackhüpfen mit Prüfsiegel. Die Kinder fanden den Brandschutzbeauftragten am besten."],
	[2018, 9999, "work", "Kiosk stellt Juristin ein", "Wegen der Pfandregeln. Gummibärchen gibt es nun gegen Unterschrift, die roten mit Widerrufsrecht."],
	[2018, 9999, "office", "Formular versteht sich nicht mehr", "In Feld 9 steht: siehe Feld 14. In Feld 14 steht: netter Versuch."],
	[2020, 9999, "next", "Ausland bestaunt deutsche Akte", "Die Delegation durfte sie anfassen. Danach wurde das Anfassen protokolliert und die Delegation abgeheftet."],
	[2022, 9999, "work", "Unternehmer beantragt weniger Anträge", "Der Antrag ist unvollständig. Es fehlt ein Antrag."],
	[2024, 9999, "life", "Rentnerin versteht Bescheid auf Anhieb", "Fachleute halten das für einen Druckfehler. Sie wurde gebeten, ihn ihnen zu erklären."],
	[2026, 9999, "office", "Ministerium für Abbau zieht um", "Das Gebäude war zu klein geworden. Die 900 neuen Kollegen werden herzlich begrüßt."],
	# --- the years with the masks
	[2020, 2022, "life", "Familie kennt sich jetzt", "Nach acht Wochen im selben Wohnzimmer stellte man fest: Der Sohn ist 15 und spielt Trompete."],
	[2020, 2022, "life", "Jeder Haushalt backt Sauerteig", "Er braucht Wärme, Pflege und einen Namen. %s hat ihn von der Steuer abgesetzt, als Kind."],
	[2020, 2022, "office", "Neue Regel gilt ab gestern", "Sie ersetzt die von morgen. Ob sie auch hier gilt, hängt vom Landkreis und vom Wochentag ab."],
	[2020, 2022, "office", "Abstand beträgt einen Elch", "Zur Not zwei Schafe oder ein Schwager. Im Bus gilt weiterhin der Schwager."],
	[2020, 2022, "life", "Gruß mit dem Ellenbogen", "Der Handschlag wird vermisst, die Umarmung der Tante nicht von allen."],
	[2020, 2022, "work", "Konferenz mit Katze", "Sie lief über die Tastatur und genehmigte das Budget. Die Abteilung steht seither besser da."],
	[2020, 2022, "ad", "Verkaufe Laufband", "Gekauft im April, benutzt im April. Trägt derzeit Wäsche."],
	[2020, 2022, "work", "Gesundheitsamt meldet Zahlen per Fax", "Am Montag weniger, weil am Sonntag keiner am Gerät steht. Das Virus wurde um Rücksicht gebeten."],
	[2021, 2023, "next", "Land hat 80 Millionen Virologen", "Vor zwei Jahren waren es noch 80 Millionen Bundestrainer. Die Umschulung verlief schnell."],
	[2021, 2023, "life", "Stäbchen in der Nase gehört zum Frühstück", "Ein Strich ist gut, zwei sind schlecht. %s hat aus Versehen den Kaffee getestet, er war negativ."],
	[2023, 2050, "life", "Maske in Winterjacke gefunden", "Sie lag neben einem Bon von 2021 und einem Hustenbonbon. Alle drei kamen zurück in die Tasche."],
	[2023, 2045, "office", "Pfeile auf dem Boden bleiben", "Niemand weiß, wer sie entfernen darf. Im Rathaus geht man seit Jahren im Kreis, aber mit Abstand."],
	[2024, 2060, "ad", "Verschenke 400 Rollen Klopapier", "Aus Vorrat, erstklassig gelagert. Es war eine andere Zeit."],
	[2024, 2050, "life", "Sauerteig von 2020 wird eingeschult", "Er ist groß für sein Alter. %s sagt, man habe den Absprung verpasst."],
]
static func pieces(year: int, small: bool) -> Array: return PIECES.filter(func(q): return q[0] <= year and year < q[1] and (q[2] in ["life", "ad"]) == small).map(func(q): return [q[2], q[3], q[4], ""])
