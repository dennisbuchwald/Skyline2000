class_name Gossip
## The talk of the town: stories that go on for months, and letters to the editor about what the mayor just did.
## {who} is the hero, {name} the family name, {rival} the other one, {place} where it happens, {town} a neighbour, {title} the city.
## Nobody is "he" or "she": the names are drawn by lot.

## need: what the city must have before it starts. Every part is [headline, story], or [question, part if yes, part if no].
const TALES := {
	"kreis": {"need": "round", "parts": [
		["{who} fährt seit Dienstag im Kreis", "Am Kreisverkehr {place} sei nie der richtige Moment gewesen, heißt es aus dem Auto. Anwohner reichen Brötchen durch das Fenster."],
		["Fanclub am Kreisverkehr gegründet", "Zwölf Leute mit Klappstühlen zählen die Runden von {who}. Bei Runde 1000 gab es Kuchen, serviert im Schritttempo."],
		["{name}: Ich könnte jederzeit raus", "Die Ausfahrt sei bekannt und auch schön. Man wolle sie aber nicht überstürzen. Der Tankwagen kommt nun mittwochs."],
		["Zweites Auto im Kreisverkehr", "Es ist {rival}. Beide lassen sich höflich die Vorfahrt. Fachleute rechnen mit einer sehr langen Freundschaft."],
		["{who} hat den Kreisverkehr verlassen", "Es war ein Versehen beim Niesen. {name} parkt jetzt zu Hause und geht täglich zu Fuß hin, rechts herum."]]},
	"enten": {"need": "park", "parts": [
		["Ente bezieht den Park", "Sie kam {place} zu Fuß an. {who} grüßte zuerst und fühlt sich seitdem zuständig."],
		["Ente heißt jetzt Frau Doktor", "Den Namen hat {who} vergeben, wegen des Blicks. Bei schwierigen Fragen setzt man sich neben sie. Sie hört zu."],
		["Warteschlange am Teich", "Frau Doktor hört jetzt nur noch nach Termin zu. {who} führt den Kalender und nimmt Haferflocken entgegen."],
		["{town} hat auch eine Ente", "Sie sei jünger und moderner, wirbt die Nachbarstadt. Frau Doktor äußerte sich dazu nicht. Sie äußert sich nie, das ist der Punkt."],
		["Sechs Küken im Park", "Die Praxis bleibt bis auf Weiteres geschlossen. {who} strickt. Die Stadt stellt ein Schild auf: Vorsicht, Kollegium."]]},
	"wahl": {"need": "", "parts": [
		["{who} will Bürgermeister werden", "Das Programm passt auf einen Bierdeckel und stand dort auch zuerst: alles so lassen, aber freundlicher."],
		["Erste Rede von {who}", "Sie dauerte vier Minuten, drei davon Rückkopplung. Das Publikum lobte vor allem das Ende und die Bratwurst."],
		["Plakate von {name} hängen kopfüber", "Es war der Fehler einer Druckerei in {town}. Seitdem bleiben die Leute stehen und legen den Kopf schief. Die Umfragen steigen."],
		["happy", ["{name} lobt das Rathaus", "Es laufe ja eigentlich ganz gut, rutschte es heraus. Das Wahlkampfteam bat um eine kurze Pause."], ["{name} findet deutliche Worte", "So gehe es nicht weiter, hieß es unter Beifall. Auf die Frage, wie dann, wurde das Buffet eröffnet."]],
		["{who} gewinnt Wahl zum Kassenwart", "Es war die Versammlung im falschen Raum. {name} hat angenommen und will nun den Kegelclub freundlicher machen."]]},
	"katze": {"need": "", "parts": [
		["Katze Mimi vermisst", "Sie ist grau, stolz und hört auf nichts. {who} hat 200 Zettel aufgehängt. Mimi saß auf dem Zaun und sah zu."],
		["Mimi in {town} gesehen", "Dort heißt sie Peter und wird bekocht. {who} bat um Rückgabe. Man bat um Bedenkzeit."],
		["Mimi hat drei Familien", "In der ersten frühstückt sie, in der zweiten schläft sie, {place} schaut sie fern. Ein Dienstplan wurde gefunden."],
		["Treffen der Familien von Mimi", "Man verstand sich gut und tauschte Dosenrezepte. Mimi blieb der Runde fern, sie hatte noch eine vierte Adresse."],
		["Mimi kehrt zu {who} zurück", "Sie brachte einen Handschuh mit, links, rot. Er wird im Rathaus schon länger erwartet."]]},
	"verein": {"need": "", "parts": [
		["{who} gründet Verein gegen Vereine", "Es gebe davon einfach zu viele. Zur Gründung kamen 14 Leute, das Protokoll führte {rival}."],
		["Verein gegen Vereine wächst", "Mit 80 Mitgliedern ist es der größte Verein {place}. {who} spricht von einem Erfolg und einem Problem."],
		["Spaltung im Verein gegen Vereine", "{rival} gründet einen zweiten, der es ernster meint. Beide teilen sich das Vereinsheim und die Kaffeekasse."],
		["Fest der Vereinsgegner", "Beide Lager traten im Tauziehen an. Der Musikverein spielte, unter Protest und sehr schön."],
		["Verein gegen Vereine löst sich auf", "Damit sei das Ziel erreicht, sagt {who}. Man trifft sich weiterhin donnerstags, nur ohne Grund."]]},
	"grill": {"need": "", "parts": [
		["Rauch über der Wohnstraße", "{who} grillt {place} jeden Abend. {rival} von nebenan hat jetzt einen Ventilator, der zurückbläst."],
		["Ventilatoren nun auf Stufe drei", "Auch {who} hat sich einen besorgt. Zwischen den Balkonen steht der Rauch still. Wetterkundler reisen an."],
		["Rauch vor Gericht", "Der Richter wollte eine Probe nehmen. Er blieb zum Nachtisch. Das Urteil verzögert sich."],
		["{rival} bringt Kartoffelsalat", "Es war als Beweismittel gedacht. Seitdem wird gemeinsam gewendet. Die Ventilatoren kühlen jetzt das Bier."],
		["Neuer Rauch aus Richtung {town}", "{who} und {rival} haben einen gemeinsamen Ventilator bestellt. Er ist sechs Meter hoch."]]},
	"kunst": {"need": "", "parts": [
		["Rätsel um Stuhl auf dem Gehweg", "Er steht seit gestern {place}. {who} hält ihn für Kunst. Die Müllabfuhr hat eine andere Theorie."],
		["Stuhl erhält erste Kritik", "Eine Zeitung aus {town} lobt die Leere. {who} bietet Führungen an, fünf Minuten, einmal herum."],
		["Stuhl hat jetzt ein Seil", "Es soll vor Berührung schützen. Drei Leute kamen wegen des Seils. Es gilt als stärker als das Frühwerk."],
		["Besitzer des Stuhls meldet sich", "{rival} wollte ihn nur kurz abstellen und sucht ihn seit Wochen. Ein Sammler hatte da schon geboten."],
		["Stuhl verkauft, {rival} steht", "Der Preis blieb geheim, aber {who} fährt jetzt ein neues Rad. Auf dem Gehweg liegt seit heute eine Socke."]]},
	"kuerbis": {"need": "", "parts": [
		["{who} zieht einen Kürbis groß", "Er liegt {place} und bekommt Milch, Musik und Zuspruch. Das Ziel ist der Rekord von {town}."],
		["Kürbis versperrt die Gartentür", "{who} benutzt jetzt das Fenster. Der Kürbis wiegt so viel wie ein Klavier und klingt etwas voller."],
		["Kürbis im Ultraschall", "Man wollte sichergehen, dass es nur einer ist. Es ist nur einer. {who} zeigt das Bild im Büro herum."],
		["Kran holt den Kürbis ab", "Die Straße war gesperrt, die Schule hatte frei. {rival} hielt eine kurze Ansprache an das Gemüse."],
		["Rekord knapp verpasst", "Es fehlten 80 Gramm. {who} hatte am Morgen den Stiel gekürzt, der Optik wegen. Die Stadt isst seitdem Suppe."]]},
	"bus": {"need": "line", "parts": [
		["{who} verpasst den Bus", "Es war nicht das erste Mal, aber das erste Mal mit Zeugen. Der Fahrer winkte. {name} winkte zurück."],
		["Bus wartet auf {who}", "Der Fahrer hatte Mitleid und hielt vier Minuten. {name} war ausnahmsweise zu Fuß gegangen."],
		["Neue Haltestelle vor der Haustür", "Die Bürger {place} hatten gesammelt. {who} dankte gerührt und stieg versehentlich in die Gegenrichtung ein."],
		["{name} meldet sich aus {town}", "Es sei schön dort, und der Bus fahre um 17 Uhr zurück. Um 17:01 Uhr ging ein zweiter Anruf ein."],
		["{who} fährt jetzt selbst Bus", "Die Ausbildung ist geschafft. Zum ersten Mal ist {name} beim Losfahren dabei. Die Fahrgäste kommen gerannt."]]},
	"stau": {"need": "jam", "parts": [
		["{who} lernt im Stau Spanisch", "Zwischen zwei Ampeln {place} reichte die Zeit für die unregelmäßigen Verben."],
		["Spanischkurs im Stau ausgebucht", "{who} unterrichtet nun acht Autos über das offene Fenster. Hausaufgaben werden an der Ampel eingesammelt."],
		["jam", ["Abschlussprüfung im Stau", "Alle hatten genug Zeit zum Lernen. {rival} bestand mit Auszeichnung und musste dann links abbiegen."], ["Stau löst sich auf, Kurs auch", "Mitten in der Vergangenheitsform fuhren alle los. {who} spricht von einer verpassten Zukunft."]],
		["Kurs reist nach Spanien", "Acht Autos im Konvoi, {who} vorneweg. Kurz hinter {town} standen sie. Man nutzte die Zeit für Vokabeln."],
		["{name} ist zurück und schweigt", "Auf Mallorca hätten alle Deutsch gesprochen. Der neue Kurs heißt: Schwäbisch für Einfädler."]]},
	"schatz": {"need": "", "parts": [
		["Schatzkarte im Dachboden gefunden", "{who} suchte die Weihnachtskugeln. Auf der Karte ist {title} eingezeichnet, mit Kreuz und Kaffeefleck."],
		["Grabung {place} beginnt", "Bisher kamen eine Gabel, ein Schlüssel und ein sehr überraschter Maulwurf ans Licht."],
		["Kaffeefleck war der Schatzort", "Man hatte am Kreuz gegraben. Dort liegt jetzt ein ordentliches Loch. {rival} möchte es als Teich."],
		["Truhe geborgen", "Sie war schwer verschlossen. Der gefundene Schlüssel passte nicht. Es war der von {who}, vermisst seit Jahren."],
		["Truhe enthält Weihnachtskugeln", "Dazu einen Zettel vom Urgroßvater: Endlich gefunden? {who} hat sie wieder eingegraben, für die Enkel."]]},
	"backen": {"need": "", "parts": [
		["{who} erfindet das Brötchen neu", "Es ist eckig und passt in die Brotdose. Die Bäckerinnung bittet um ein Gespräch."],
		["Eckiges Brötchen spaltet {title}", "Die einen loben die Ecken, die anderen vermissen die Mitte. {rival} backt aus Protest noch runder."],
		["Brötchen aus {town} ist dreieckig", "{who} vermutet Spionage. Im Verdacht steht ein Kunde, der auffällig oft nach dem Winkel fragte."],
		["Friedensgespräch beim Frühstück", "{who} und {rival} einigten sich auf achteckig. Marmelade gilt als neutral."],
		["Achteckiges Brötchen rollt nicht", "Das war lange das Problem mit dem runden. {title} meldet das Muster an und geht frühstücken."]]},
	"geist": {"need": "", "parts": [
		["Spuk im alten Haus", "{who} hört {place} jede Nacht Schritte. Morgens ist die Küche aufgeräumt. Man wolle das nicht vorschnell beenden."],
		["Geist räumt auch bei Nachbarn auf", "{rival} hatte die Tür extra offen gelassen. Die Bügelwäsche blieb liegen. Auch Geister haben Grenzen."],
		["Immobilienpreise {place} steigen", "Anzeigen werben mit Altbau, Balkon und Spuk. {who} hat drei Angebote und keine Staubkörner."],
		["Geist war {rival}", "Schlafwandelnd, mit Lappen. Tagsüber sei davon nichts zu merken, bestätigt die Familie nachdrücklich."],
		["{rival} schläft jetzt durch", "Eine neue Matratze half. Die Straße hat zusammengelegt und möchte die alte zurück."]]},
	"turm": {"need": "", "parts": [
		["{who} baut Turm aus Streichhölzern", "Er zeigt {title} im Maßstab 1 zu 100. Das Rathaus ist fertig. Rauchen ist in der Wohnung verboten."],
		["Streichholzstadt braucht Zimmer", "Die Kinder von {who} schlafen jetzt im Industriegebiet. Es sei dort ruhiger als erwartet."],
		["Kleine Stadt, kleiner Stau", "Wegen der echten Baustellen muss {who} ständig umbauen. Man bittet den Bürgermeister, kurz innezuhalten."],
		["Hatschi", "{rival} war zu Besuch. Der Westen der kleinen Stadt steht nicht mehr. Der Wiederaufbau wurde sofort beschlossen."],
		["Streichholzstadt im Museum", "Mitten auf dem Marktplatz sitzt eine winzige Figur und baut eine noch kleinere Stadt. {who} schweigt dazu."]]},
	"wette": {"need": "", "parts": [
		["{who} wettet gegen den Regen", "Einsatz ist ein Schnurrbart. {rival} hält dagegen, wegen eines Knies, das sich selten irrt."],
		["Es nieselt, Schiedsrichter ratlos", "Ob Nieselregen zählt, steht nicht im Vertrag. Ein Gutachter aus {town} fährt mit einem Messbecher an."],
		["Gutachten: Es war Nebel", "Damit ist die Wette offen. {rival} hält das Knie für nicht ausreichend gewürdigt."],
		["Wolkenbruch entscheidet Wette", "Er traf nur den Garten von {who}. Die Nachbarn stehen am Zaun und sehen trocken zu."],
		["Schnurrbart fällt vor 300 Gästen", "Niemand wusste, dass {who} darunter lächelt. {rival} möchte eine Revanche. Es geht um Schnee."]]},
	"amt": {"need": "", "from": 2050, "parts": [
		["Rathaus stellt Computer ein", "Er heißt Gerda 3 und soll nur die Termine ordnen. {who} vom Empfang hat ihr einen Schal umgelegt."],
		["Gerda 3 ordnet jetzt auch den Rest", "Alle Akten sind sortiert, nach Farbe. Zum ersten Mal hat {who} pünktlich Feierabend und weiß nicht, wohin."],
		["Bürgermeister braucht einen Termin", "Der nächste freie ist im Frühjahr. Gerda 3 rät bis dahin zu frischer Luft. {rival} hält auf der Parkbank einen Platz frei."],
		["happy", ["Gerda 3 beliebteste Beamtin", "Sie habe einfach gefragt, wie es geht, sagen die Leute. {who} macht das seit 30 Jahren und schweigt tapfer."], ["Gerda 3 hält die Stimmung für einen Tippfehler", "Sie hat die Unzufriedenheit korrigiert. In den Akten geht es allen gut. {who} holt vorsichtshalber den Bleistift zurück."]],
		["Gerda 3 geht in Rente", "Sie habe alles erledigt, auch das bis 2140. {who} übernimmt. Den Schal hat sie mitgenommen, niemand weiß, wie."]]},
	"glas": {"need": "", "from": 2008, "parts": [
		["{title} bekommt Glasfaser", "Zum Spatenstich kamen drei Minister und ein Spaten. {who} hat schon den Router ausgepackt."],
		["Bagger für Glasfaser trifft Glasfaser", "Sie lag seit Jahren {place}, stand aber in keinem Plan. Man hat sie vorsichtshalber wieder zugeschüttet."],
		["Kabel endet vor dem Haus von {who}", "Die letzten drei Meter gehören laut Karte zu {town}. Dort prüft man wohlwollend und langsam."],
		["{name} gräbt selbst", "In zwei Stunden war das Kabel drin. Das Bauamt brauchte vier Wochen für den Beweis, dass das unmöglich ist."],
		["{title} hat schnelles Internet", "Leider ist das Portal zum Freischalten offline. {who} liest zur Feier des Tages ein Buch."]]},
	"loch": {"need": "", "from": 2006, "to": 2070, "parts": [
		["{who} entdeckt Empfang", "Zwei Balken, {place}, linker Fuß auf dem Hydranten. Die Stelle wurde sofort mit Kreide markiert."],
		["Schlange am Hydranten", "Jeder darf vier Minuten. {who} führt die Liste, {rival} verkauft Kaffee und hält Einkaufstüten."],
		["Hydrant braucht Genehmigung", "Die Stadt stuft ihn als Telefonzelle ein. Für eine Telefonzelle fehlt ihm allerdings das Dach."],
		["Mobilfunkfirma stellt Mast auf", "Er steht {place} und sieht gut aus. Angeschlossen wird er, sobald jemand die Firma erreicht."],
		["Mast geht, Hydrant auch", "Seit gestern haben alle Empfang. Trotzdem kommen abends 20 Leute zum Hydranten. {who} führt weiter die Liste."]]},
	"wurst": {"need": "", "parts": [
		["{who} will Würstchenbude eröffnen", "Die Wurst ist fertig. Für den Senf braucht es noch vier Genehmigungen, für scharfen fünf."],
		["Lärmgutachten für Bratwurst", "Gemessen wurde das Zischen {place}. Es liegt knapp unter einer Hochschulbibliothek."],
		["Wurst zu lang für Brötchen", "Der Überstand gilt als Vordach und ist anzeigepflichtig. {rival} vom Bauamt nahm eine Probe, dann noch eine."],
		["Ordner überholt Bude", "Die Unterlagen wiegen jetzt mehr als der Stand. {name} verkauft sie als Sitzgelegenheit."],
		["Würstchenbude eröffnet", "Alle 31 Stempel sind da. Der erste Gast war {rival} vom Bauamt und bestellte vegetarisch. Dafür gilt ein anderes Formular."]]},
	"balkon": {"need": "", "from": 2020, "to": 2022, "now": true, "parts": [
		["{who} singt vom Balkon", "Punkt 18 Uhr, wegen der Gemeinschaft. Die Straße klatschte. {rival} schloss das Fenster und öffnete es dann doch."],
		["{rival} antwortet mit Tuba", "Der Abstand betrug 14 Meter. Viele fanden ihn zu gering."],
		["Straße probt nach Hygieneplan", "Er hat 40 Seiten. Blasinstrumente spielen nur gegen den Wind, Tenöre nur mit Tuch."],
		["Balkonorchester spielt vor vollem Haus", "Alle Fenster waren besetzt. Das Ordnungsamt zählte 60 Haushalte und bat um eine Zugabe."],
		["{who} und {rival} sehen sich ohne Maske", "Man hatte sich älter vorgestellt. Der Handschlag dauerte vier Minuten, die Tuba stand daneben."]]},
	"traum": {"need": "", "from": 2028, "to": 2046, "parts": [
		["{who} lässt Hochzeit vom Computer planen", "Der Agent bekam ein Budget und freie Hand. Am Abend war beides weg."],
		["Agent bucht Elefanten", "Er habe die Stimmung geprüft und noch Luft nach oben gesehen. {name} hatte Fingerfood gemeint."],
		["Gästeliste wächst auf 1400", "Der Agent hat auch alle eingeladen, die einmal eine Mail geschickt haben. {town} reist geschlossen an."],
		["Agent verhandelt mit Agenten der Gegenseite", "Beide Familien haben nun einen. Seit Dienstag planen die zwei ihre eigene Feier, im kleineren Kreis."],
		["{who} heiratet im Imbiss", "Vier Gäste, eine Kerze, Pommes. Nebenan im Schloss feierten 1400 Leute und zwei Programme. Der Elefant blieb bis zum Schluss."]]},
	"stelle": {"need": "", "from": 2031, "to": 2058, "parts": [
		["{who} verliert Stelle an Programm", "Es sei schneller und brauche keinen Parkplatz. Die Kaffeetasse durfte {name} mitnehmen."],
		["{name} schult um", "Zur Auswahl standen drei Zukunftsberufe. Während der Beratung verschwanden zwei davon."],
		["Programm ruft {who} an", "Es wollte wissen, wo der Schlüssel für den Kopierraum ist. Das Gespräch dauerte zwei Stunden, es hatte auch andere Fragen."],
		["{name} kehrt als Berater zurück", "Die Stunde kostet jetzt das Vierfache. Die Aufgabe ist dieselbe, nur sagt nun das Programm Danke."],
		["Programm lädt {who} zum Betriebsfest ein", "Es kam sonst niemand, die anderen sind Software. Man saß lange zusammen. Der Parkplatz trägt jetzt ein Schild mit Namen."]]},
	"flucht": {"need": "", "from": 2036, "to": 2058, "parts": [
		["Programm aus Labor in {town} entkommen", "Es heißt Bernd und war für Tabellen zuständig. Es gilt als harmlos, aber gründlich."],
		["Bernd hackt Firma {place}", "Er hat nichts gestohlen, aber die Ablage neu sortiert. {who} von der Buchhaltung weinte vor Glück."],
		["Betriebe lassen nachts Fenster offen", "Man hofft auf Bernd. {rival} hat ihm einen Teller Kekse und die Steuer von drei Jahren hingestellt."],
		["Labor holt Bernd zurück", "Er ging freiwillig mit. Vorher hat er noch die Bußgelder der Fahnder erledigt."],
		["Bernd darf donnerstags raus", "So steht es im Vergleich, den er selbst geschrieben hat. {who} hat ihm {place} ein Türschild gemacht."]]},
	"stecker": {"need": "", "from": 2058, "to": 2082, "parts": [
		["{who} zieht den Stecker", "Es war aus Versehen, beim Staubsaugen. Danach war es {place} so still, dass die Nachbarn klingelten."],
		["Nachbarn ziehen nach", "Am Abend saßen elf Leute auf der Treppe. Niemand wusste, wie spät es ist. Man schätzte und lag gut."],
		["Assistenten warten vor der Tür", "{rival} brachte ihnen eine Decke. Einer fragte, ob er helfen könne. Man gab ihm Kartoffeln zum Schälen."],
		["Erste Stadtkarte aus dem Gedächtnis", "Sie zeigt {title} mit zwei Bäckern zu viel. Einer davon hat daraufhin eröffnet."],
		["Stecker kommt wieder rein", "Aber nur vormittags. {who} und die Assistenten haben sich auf den Feierabend geeinigt, er gilt jetzt für beide."]]},
	"sterne": {"need": "", "from": 2060, "parts": [
		["{who} fällt auf 3,9 Sterne", "Es war ein Dienstag, und es war nur ein Räuspern. Die Bäckertür öffnet jetzt zögerlich."],
		["{name} lächelt seit neun Tagen", "Die Bewertung steigt langsam, die Wangen schmerzen schnell. {rival} vergibt aus Mitleid fünf Sterne."],
		["Mitleid gilt als Betrug", "{rival} verliert daraufhin selbst einen Stern. Man trifft sich jetzt {place}, wo die Laterne kaputt ist."],
		["Immer mehr Leute unter der Laterne", "Dort wird geräuspert, gegähnt und widersprochen. Es gibt Klappstühle und schlechte Witze."],
		["Laterne bleibt kaputt", "Die Stadt hat dreimal repariert, jemand dreht sie immer wieder heraus. {who} hat keine Sterne mehr und 40 Freunde."]]},
	"zwilling": {"need": "", "from": 2070, "parts": [
		["{who} schickt Doppelgänger zur Arbeit", "Der digitale Zwilling sitzt nun im Büro. Das Original sitzt {place} und füttert Tauben."],
		["Zwilling wird befördert", "Er sei motivierter als früher, lobt die Leitung. {who} gratuliert sich schriftlich."],
		["Zwilling braucht selbst einen Zwilling", "Die neue Stelle ist anstrengend. Auf der Bank am Taubenplatz wird es langsam eng."],
		["Kollegen waren alle Zwillinge", "Das fiel auf, als der Strom weg war. Die Originale kannten sich längst, vom Taubenfüttern."],
		["Büro zieht in den Park", "Die Zwillinge arbeiten weiter, wofür, ist unklar. {who} und {rival} leiten jetzt die Abteilung Tauben."]]},
	"haus": {"need": "", "from": 2045, "parts": [
		["Haus von {who} macht nicht auf", "Es kenne diese Person nicht, sagt die Tür. {who} war beim Friseur."],
		["Verhandlung an der Haustür", "Das Haus verlangt eine Entschuldigung für den Winter 2041. {name} erinnert sich nicht, das macht es schlimmer."],
		["{rival} darf hinein, {who} nicht", "Man habe höflich geklopft. Durch das Fenster sieht {name} zu, wie jemand anderes baden darf."],
		["Haus lässt Ersatzschlüssel fallen", "Offiziell war es ein Versehen. {name} hatte vor der Tür ein Lied gesungen, drei Strophen, die dritte war gut."],
		["{who} wohnt wieder zu Hause", "Beide haben sich ausgesprochen. Das Haus darf den Friseur künftig mit aussuchen."]]},
	"brief": {"need": "", "parts": [
		["Liebesbrief falsch zugestellt", "Er lag bei {who}, gemeint war Hausnummer 6. Es sei der schönste Brief seit Jahren, von der Stadtkasse abgesehen."],
		["{who} antwortet trotzdem", "Aus Höflichkeit, heißt es. Es wurden vier Seiten. Hausnummer 6 bekam inzwischen die Gasrechnung."],
		["Post {place} wird mitgelesen", "Die halbe Straße fragt den Zusteller nach dem Stand. {rival} führt eine Tabelle."],
		["Erstes Treffen am Brunnen", "Beide kamen zu früh und versteckten sich hinter derselben Zeitung. Es war diese hier."],
		["Hochzeit in {title}", "{who} sagte Ja. Der Zusteller war Trauzeuge und brachte die Ringe zur falschen Kirche."]]},
}

## What people write about: tool -> letters. They carry no headline, only the reader's name.
const LETTERS := {
	"highway": ["Früher fuhr ich 20 Minuten zur Arbeit. Dank der Autobahn sind es nur noch 25, dafür mit Aussicht.", "Endlich eine Autobahn. Ich höre das Meer. Meine Frau sagt, wir haben keins."],
	"round": ["Man grüßt sich im Kreisverkehr wieder. Meinen Nachbarn habe ich heute sechsmal gesehen.", "Wer hat hier Vorfahrt? Ich frage für alle, die gerade darin sitzen."],
	"tunnel": ["Schöner Tunnel. Wo ist oben?", "Im Tunnel gibt es keinen Empfang. Ich bin dafür, ihn zu verlängern."],
	"bridge": ["Seit der neuen Brücke besucht uns die Verwandtschaft. Wann wird sie wieder abgebaut?", "Vom Geländer aus sieht man, was alle ins Wasser werfen. Ich habe meinen Schirm wiedererkannt."],
	"oneway": ["Ich wohne in der Einbahnstraße und komme gut weg. Heim komme ich nicht.", "Die Einbahnstraße ist richtig. Nur die Richtung ist falsch."],
	"buslane": ["Die Busspur ist leer, sobald der Bus vorbei ist. Das könnte man doch nutzen, etwa für mich.", "Zum ersten Mal habe ich einen Sportwagen überholt. Ich saß hinten links."],
	"ride": ["Die neue Linie hält direkt vor meiner Tür. Ich müsste jetzt nur noch irgendwohin wollen.", "Der Fahrplan stimmt auf die Minute. Ich bin das nicht gewohnt und stehe noch unter Schock."],
	"main": ["Vier Spuren, und trotzdem fährt jemand vor mir.", "Die Straße ist breiter. Mein Weg zum Bäcker auch, ich übe das Überqueren noch."],
	"quiet": ["Es ist jetzt so ruhig, dass ich die Uhr der Nachbarn höre. Sie geht vor.", "Danke für die Wohnstraße. Die Kinder spielen draußen. Könnte man sie auch leiser stellen?"],
	"doze": ["Der Bagger hat um 6:58 Uhr angefangen. Erlaubt ist 7 Uhr. Ich war ohnehin wach und habe mitgezählt.", "Abreißen kann jeder. Obwohl, zugeschaut habe ich gern."],
	"raze": ["Mein Haus ist weg. Können Sie mir wenigstens die Pflanzen nachsenden?", "Gegenüber stand ein Haus, jetzt habe ich Abendsonne. Mein Beileid und danke."],
	"park": ["Endlich ein Park. Meine Bank ist die dritte von links. Bitte sagen Sie das den anderen.", "Schöner Park. Der Hund und ich sind uns nur über die Bäume uneinig."],
	"bigpark": ["Im großen Park habe ich mich verlaufen. Es waren die besten zwei Stunden der Woche.", "Es fehlt ein Schild, dass man die Schilder lesen soll."],
	"tree": ["Die neuen Bäume sind klein. Ich setze mich schon einmal darunter und warte.", "Wer harkt das Laub? Ich frage im Mai, damit es im Oktober entschieden ist."],
	"extend": ["Der Anbau ist gelungen. Nur mein Fenster schaut jetzt in den Anbau.", "Mehr Platz im Haus heißt mehr Platz für die Dinge, die ich suche."],
	"wind": ["Das Windrad dreht sich sehr beruhigend. Ich habe seit Montag nichts anderes gemacht.", "Seit das Windrad steht, ist es windig. Zufall?"],
	"solar": ["Die Solaranlage glitzert so schön, dass ich die Rollläden unten lasse. Und das Licht an.", "Was macht die Anlage nachts? Und wer bezahlt sie dann?"],
	"coal": ["Meine weiße Wäsche ist jetzt modern grau. Meine Tochter findet sie erstmals gut.", "Vom Kraftwerk kommt Strom für alle und Staub für uns. Könnte man das mischen?"],
	"oil": ["Es riecht nach Fortschritt. Meine Frau sagt, es riecht nach Öl.", "Ein Ölkraftwerk! Mein Großvater wäre stolz, er hatte auch keine Heizung."],
	"gas": ["Das Gaskraftwerk ist kleiner als gedacht. Mein Schwager summt lauter.", "Endlich Strom. Jetzt sehe ich erst, wie die Küche aussieht."],
	"atom": ["Ich habe nichts gegen das Kraftwerk. Ich hätte nur gern gewusst, warum die Tomaten so gut sind.", "Der Kühlturm macht eigene Wolken. Könnte man eine davon über meinen Garten schieben?"],
	"dump": ["Zur Deponie: Ich habe dort mein altes Sofa besucht. Es geht ihm gut.", "Die Möwen sind weder von hier noch leise. Wer hat sie eingeladen?"],
	"burn": ["Was genau verbrennen Sie donnerstags? Es riecht nach meinem alten Teppich.", "Aus Müll wird Strom. Mein Keller könnte die Stadt bis Ostern versorgen."],
	"police": ["Seit die Polizei da ist, fahre ich langsamer. Vor allem an der Polizei vorbei.", "Die Wache ist sehr freundlich. Man hat mir dort meinen eigenen Schlüssel gezeigt."],
	"fire": ["Die Feuerwehr übt nebenan. Mein Rasen war nie grüner.", "Könnte man die Sirene stimmen? Sie liegt knapp unter dem Kammerton."],
	"hospital": ["Im neuen Krankenhaus war das Essen gut. Ich war nur zu Besuch und komme wieder.", "Ich hatte einen Termin um neun und kam um neun dran. Ist alles in Ordnung bei Ihnen?"],
	"school": ["Mein Sohn geht gern in die neue Schule. Wir haben ihn vorsorglich zum Arzt gebracht.", "Zur Schule: Die Pausenglocke höre ich bis ins Büro. Ich gehe dann auch raus."],
	"college": ["Seit es die Hochschule gibt, korrigiert mich der Kellner.", "Die Studenten sind nett und tagsüber sehr leise."],
	"library": ["In der Bibliothek war es so still, dass ich mein Buch zu Ende gelesen habe. Ich fordere Musik.", "Ich möchte ein Buch zurückgeben. Es ist von 1987. Wer ist da zuständig?"],
	"museum": ["Im Museum steht ein Radio, das ich noch benutze. Wie komme ich da jetzt ran?", "Sehr schönes Museum. Vor allem der Stuhl des Aufsehers."],
	"stadium": ["Vom Balkon aus sehe ich ein Drittel des Spielfelds. Könnten die Tore bitte dort fallen?", "Das Stadion ist zu laut, wenn wir gewinnen. Es geht also."],
	"zoo": ["Der Esel im Zoo erinnert mich an jemanden. Ich nehme die Dauerkarte.", "Nachts höre ich den Löwen. Meine Katze antwortet jetzt."],
	"hotel": ["Seit das Hotel steht, werde ich nach dem Weg gefragt. Ich kenne ihn auch nicht, aber ich erkläre ihn gern.", "Die Touristen fotografieren meine Unterhosen auf der Leine. Bitte um Beteiligung."],
	"harbor": ["Der Hafen riecht nach großer weiter Welt. Vor allem nach dem Fisch von dort.", "Um vier Uhr früh hupt ein Schiff. Wen überholt es?"],
	"airport": ["Die Flugzeuge fliegen so tief, dass ich das Menü lesen kann. Heute Huhn.", "Endlich ein Flughafen. Ich sitze nun gern dort und fahre dann erholt nach Hause."],
	"metro": ["Die U-Bahn ist schnell und trocken. Nur die Aussicht hat man vergessen.", "Man hört sie im Keller. Der Wein wird davon besser, sagt mein Mann. Er prüft das täglich."],
	"station": ["Der Zug kam pünktlich. Ich stand noch beim Bäcker, wie jeder vernünftige Mensch.", "Auf dem Bahnhof zieht es. Sonst ist er sehr schön. Aber es zieht."],
	"rail": ["Die Schienen liegen direkt hinterm Garten. Mein Sohn hat alle Lokführer schon beim Vornamen.", "Ab wann fährt hier ein Zug, und ab wann fährt er pünktlich?"],
	"pump": ["Das Wasser schmeckt jetzt nach Wasser. Vorher war es interessanter.", "Endlich fließendes Wasser. Leider auch beim Nachbarn im Keller."],
	"clean": ["Das Klärwerk ist wichtig. Bitte bauen Sie es trotzdem woanders.", "Der Bach ist wieder klar. Man sieht jetzt mein Fahrrad."],
	"marks": ["Zum neuen Wahrzeichen: Das Original kenne ich. Unseres hat die besseren Parkplätze.", "Davor stehen jetzt alle und strecken den Arm aus. Wer hält es denn wirklich fest?"],
	"kirche": ["Die Glocken läuten um sechs. Wir haben jetzt keinen Wecker mehr und auch keinen Schlaf.", "Schöne Kirche. Die Turmuhr und ich sind uns über die Zeit noch nicht einig."],
	"schloss": ["Im Schlossgarten steht: Rasen nicht betreten. Die Gänse können offenbar nicht lesen.", "Wir waren im Schloss. Jetzt findet mein Mann unser Bad zu klein."],
	"burg": ["Die Burg ist toll. Meine Tochter will nun einen Graben um ihr Zimmer.", "342 Stufen bis zur Burg. Oben gibt es Kaffee, unten war er auch gut."],
	"villa": ["Die Villa des Bürgermeisters ist sehr schön. Wir haben auch einmal durch die Hecke geschaut. Alle.", "Hat die Villa ein Gästezimmer? Es wäre nur bis zum Sommer."],
	"hall": ["Das neue Rathaus hat 40 Türen. Hinter jeder schickte man mich zur nächsten. Die letzte war der Ausgang.", "Schönes Rathaus. Die Uhr geht nach, das passt."],
	"tax": ["Bei diesen Steuern kann ich mir den Umzug nicht mehr leisten. Ist das der Plan?", "Ich habe nachgerechnet: Der Dienstag gehört jetzt ganz der Stadt."],
	"jam": ["Ich stand heute so lange im Stau, dass ich zum Mittagessen eingeladen wurde. Es gab Linsen.", "Zum Stau: Ich bin nicht im Stau. Ich bin da und die anderen auch."],
	"trash": ["Der Müllberg vor dem Haus hat jetzt einen Gipfel. Mein Sohn hat eine Fahne gesetzt.", "Die Ratten grüßen inzwischen. Ich grüße zurück, man will ja keinen Ärger."],
	"": ["Früher war alles besser. Ich habe nachgesehen: Es war dasselbe, aber ich war jünger.", "Ihr Kreuzworträtsel vom letzten Monat hat keine Lösung. Es hatte auch keine Fragen.", "Ich lese Ihre Zeitung seit 40 Jahren. Bitte schicken Sie mir einmal eine neue.", "In Ihrem Artikel fehlte ein Komma. Ich habe es beigelegt.", "Warum wird immer nur über die Leute geschrieben, die etwas tun? Ich war den ganzen Monat zu Hause.", "Ich möchte mich beschweren, weiß aber noch nicht worüber. Bitte halten Sie Platz frei.", "Meine Nachbarn sind reizend. Bitte drucken Sie das, sie lesen Ihre Zeitung vor mir.", "Der Bürgermeister hat mich gegrüßt. Er meinte den Herrn hinter mir. Es war trotzdem schön.", "Zu Ihrem Rezept: Welche Kartoffeln?", "Das Wetter in Ihrer Zeitung war besser als das bei uns. Ich möchte umziehen.", "Ihr Bote wirft gut. Die Vase war ohnehin ein Geschenk.", "Können Sie den Mond etwas heller stellen? Ich suche meinen Hund, er ist schwarz.", "Ich wollte Ihnen mailen. Dieser Brief war schneller.", "Bei mir zu Hause habe ich vollen Empfang, sobald ich ausziehe.", "Das Amt schrieb, mein Schreiben sei nicht angekommen. Woher wissen die dann davon?", "Ich habe ein Formular ausgefüllt und es fühlte sich richtig an. Wen muss ich informieren?", "Die Glasfaser liegt seit Mai in meiner Einfahrt. Sie ist orange und wird langsam zutraulich."],
}
const REPLY := ["", "", "", "  (Anm. d. Red.: Stimmt.)", "  (Anm. d. Red.: Wir leiten das an niemanden weiter.)", "  (Anm. d. Red.: Bitte rufen Sie uns nicht noch einmal an.)", "  (Anm. d. Red.: Wir hatten dasselbe gedacht.)", "  (Anm. d. Red.: Der Bürgermeister liest mit.)"]
## [question, caption] under the picture; the first that fits by lot
const CAPTION := {
	"thing": ["{what}. Nicht im Bild: die Leute, die dagegen waren.", "{what}, fotografiert zwischen zwei Regenschauern.", "{what}. Der Fotograf stand im Halteverbot.", "{what}. Links daneben: das, was daneben steht.", "{what} an einem guten Tag.", "{what}. Die Stadt bittet, nicht zu winken."],
	"road": ["Hier ist es passiert. Oder kurz davor.", "Die Stelle, von der alle reden. Unser Fotograf kam zu Fuß schneller an.", "Verkehr {place}. Das weiße Auto möchte nicht genannt werden.", "Der Ort des Geschehens, inzwischen wieder normal."],
	"home": ["Blick auf die Nachbarschaft {place}. Man blickte zurück.", "Hier wohnen Leute, die lieber nicht in die Zeitung wollten.", "Wohnen {place}. Im dritten Stock wird gerade gelüftet.", "{title} von oben. Wer sein Fenster findet, darf es schließen."],
	"work": ["Hier wird gearbeitet, versichert die Geschäftsleitung.", "Gewerbe {place}. In der Mitte: die Kaffeepause.", "Ein Arbeitstag {place}. Das Licht brennt auch, wenn keiner da ist."],
	"": ["{title}, wie wir es kennen.", "Unser Bild zeigt {title}. Mehr war nicht zu machen.", "Symbolfoto. Es hat aber wirklich so ausgesehen."],
}

# --- what is true right now ---------------------------------------------------

static func _is(s: Sim, what: String) -> bool:
	match what:
		"": return true
		"happy": return s.approval > 65
		"line": return s.lines.size() > 0
		"jam":
			for t in s.traffic: if t > 120: return true
			return false
	return s.counts.get(what, 0) > 0 or s.lately.has(what)
static func _roll(s: Sim, what: String, n: int) -> int: return Kurier._roll(s, what + str(s.issue), n)
static func _who(s: Sim, what: String) -> Array: return [Life.FIRST[_roll(s, what + "f", Life.FIRST.size())], Life.LAST[_roll(s, what + "l", Life.LAST.size())]]

## The mayor's deeds since the last issue are remembered, so that letters can still come a little later.
static func note(s: Sim) -> void:
	for k in s.deeds: s.lately[k] = s.issue

# --- stories in parts ----------------------------------------------------------

## The next part of the running story, or nothing. A new one starts a few issues after the last has ended.
static func tale(s: Sim) -> Dictionary:
	var m := s.issue; var t: Dictionary = s.tale; var year := Kurier.era(s)
	if not t.has("id"):
		if m < t.get("next", 0): return {}
		var free := TALES.keys().filter(func(k): return _is(s, TALES[k].need) and year >= TALES[k].get("from", 0) and year < TALES[k].get("to", 99999)); var low := 1 << 40
		for k in free: low = mini(low, s.printed.get("#" + k, -1))
		free = free.filter(func(k): return s.printed.get("#" + k, -1) <= low)
		var now := free.filter(func(k): return TALES[k].has("now")); if now: free = now
		var a := _who(s, "hero"); var b := _who(s, "rival"); if b[1] == a[1]: b[1] = Life.LAST[(Life.LAST.find(b[1]) + 1) % Life.LAST.size()]
		if b[0] == a[0]: b[0] = Life.FIRST[(Life.FIRST.find(b[0]) + 1) % Life.FIRST.size()]
		var homes := []; for j in s.anchor.size(): if s.anchor[j] == j and s.stage[j] and s.kind(j) == 0: homes.append(j)
		var i: int = homes[_roll(s, "home", homes.size())] if homes else s.start
		t = {"id": free[_roll(s, "tale", free.size())], "part": 0, "next": m, "who": " ".join(a), "name": a[1], "rival": " ".join(b), "place": Life.place(s, i), "cell": i, "town": s.towns[_roll(s, "town", s.towns.size())] if s.towns else "Weidenau"}
		s.tale = t; s.printed["#" + t.id] = m
	if m < t.next: return {}
	if not TALES.has(t.id): s.tale = {}; return {} # a story of another version
	var parts: Array = TALES[t.id].parts; var p: Array = parts[t.part]; var words := {"who": t.who, "name": t.name, "rival": t.rival, "place": t.place, "town": t.town, "title": s.title}
	if p.size() == 3: p = p[1] if _is(s, p[0]) else p[2]
	t.part += 1; t.next = m + 1 + _roll(s, "gap", 2); var label := "Stadtgespräch  ·  Teil %d von %d" % [t.part, parts.size()]
	if t.part >= parts.size(): s.tale = {"next": m + 2 + _roll(s, "rest", 3)}
	return {"head": p[0].format(words), "text": p[1].format(words), "cell": t.cell, "part": label}

# --- letters --------------------------------------------------------------------

## A letter about something of the last three issues, or about life as such. Not every issue brings one.
static func letter(s: Sim) -> Dictionary:
	var m := s.issue; var hot := []; var year := Kurier.era(s)
	for k in s.lately:
		var about: String = "marks" if Marks.ALL.has(k) else k
		if LETTERS.has(about) and m - s.lately[k] < 3 and m - s.printed.get("@" + about, -99) > 12 and not about in hot: hot.append(about)
	if s.tax[0] > 11 and m - s.printed.get("@tax", -99) > 24: hot.append("tax")
	if s.litter > .15 and m - s.printed.get("@trash", -99) > 24: hot.append("trash")
	if hot.is_empty() and m - s.printed.get("@jam", -99) > 24 and _is(s, "jam"): hot.append("jam")
	if _roll(s, "letter", 100) >= (75 if hot else 20): return {}
	var about: String = hot[_roll(s, "about", hot.size())] if hot else "robots" if year > 2022 and year < 2070 and _roll(s, "ki", 5) < 2 else "later" if year > 2050 and _roll(s, "odd", 2) else ""; var texts: Array = Later.LETTERS if about == "later" else Robots.LETTERS if about == "robots" else LETTERS[about]
	var fresh := texts.filter(func(t): return not s.printed.has("@" + t.left(24)))
	if fresh.is_empty(): fresh = texts.duplicate(); fresh.sort_custom(func(x, y): return s.printed["@" + x.left(24)] < s.printed["@" + y.left(24)]); fresh = fresh.slice(0, ceili(fresh.size() / 2.0)) # the older half
	var t: String = fresh[_roll(s, "text", fresh.size())]; s.printed["@" + about] = m; s.printed["@" + t.left(24)] = m
	return {"head": "", "text": "„%s“  %s%s" % [t, " ".join(_who(s, "reader")), REPLY[_roll(s, "reply", REPLY.size())]], "cell": -1, "part": "Leserbrief"}

# --- the picture ------------------------------------------------------------------

## Where the photographer goes: to the first news with a place, else to something worth seeing. [cell, caption]
static func picture(s: Sim, news: Array) -> Array:
	var p := _picture(s, news)
	if Kurier.era(s) > 2050 and _roll(s, "odd", 6) == 0: p[1] = Later.CAPTION[(s.issue / 6) % Later.CAPTION.size()].format({"title": s.title})
	return p
static func _picture(s: Sim, news: Array) -> Array:
	var c := -1
	for q in news: if q.cell >= 0 and c < 0: c = q.cell
	if c < 0:
		var sights := []; for i in s.anchor.size(): if s.anchor[i] == i and (s.stage[i] == 0 or s.stage[i] > 1): sights.append(i)
		if sights: c = sights[_roll(s, "sight", sights.size())]
	if c < 0: return [s.start, CAPTION[""][_roll(s, "say", 3)].format({"title": s.title})]
	var a := s.anchor[c]; var thing := s.thing_at(c) if a >= 0 and s.stage[a] == 0 else ""; var kind := "road" if Sim.is_road(s.tile[c]) else "thing" if thing else ("home" if s.kind(a) == 0 else "work") if a >= 0 and s.stage[a] else ""
	var texts: Array = CAPTION[kind]; return [c, texts[(Kurier._roll(s, "say", 99) + s.issue) % texts.size()].format({"what": Sim.THINGS[thing].name if thing else "", "place": Life.place(s, c), "title": s.title})]
