class_name Kurier
## The satirical pages of the newspaper: the real world, seen from a small town that has its own problems.
## The paper has a clock of its own: it counts issues, not the years of the game, so nothing rushes by at high speed. Real events keep their order and lose their date.
## Real events, but no real names. Disasters, wars and victims stay out.
## "%s" becomes the name of a resident.

const MONTHS := ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]

## [year, month, headline, story]
const WORLD := [
	[2000, 1, "Computer überleben Neujahr", "Der Weltuntergang um Mitternacht fiel aus. %s sitzt jetzt auf 400 Dosen Ravioli."],
	[2000, 2, "Internetfirma ist Milliarden wert", "Womit sie Geld verdient, will der Gründer noch googeln, sobald es alle können."],
	[2000, 3, "Zehn Leute ziehen in Container", "Das ganze Land schaut ihnen beim Abwaschen zu. Zu Hause wäscht derweil keiner ab."],
	[2000, 5, "Liebesbrief legt Büros lahm", "Der Computervirus heißt wie ein Kompliment. Geklickt haben alle. Auch die, die nie Post bekommen."],
	[2000, 6, "Weltausstellung in Hannover", "Die Welt kommt nach Hannover. Die Welt fragt mehrfach nach, ob Hannover stimmt."],
	[2000, 8, "Luft für 99 Milliarden Mark verkauft", "Telefonfirmen ersteigern Funkfrequenzen. Der Finanzminister prüft, was man noch alles nicht sehen kann."],
	[2000, 11, "Amerika zählt noch einmal", "Und noch einmal. Hiesige Wahlhelfer bieten Kugelschreiber und Kaffee an."],
	[2000, 12, "Drei Menschen wohnen jetzt im All", "Die Miete ist astronomisch, aber die Aussicht hat keinen Nachbarbalkon."],
	[2001, 1, "Lexikon, das jeder ändern darf", "Lehrer rechnen nicht mit Erfolg. Schüler haben es schon abgeschrieben."],
	[2001, 3, "Raumstation fällt ins Meer", "Nach 15 Jahren stürzt sie planmäßig ab. Mehr Pünktlichkeit gab es im Verkehr lange nicht."],
	[2001, 4, "Millionär macht Urlaub im All", "20 Millionen Dollar für acht Tage. Handtuch auf der Liege nicht inbegriffen, es schwebt weg."],
	[2001, 7, "Handeln ist jetzt erlaubt", "Das Rabattgesetz ist weg. %s bekam beim Bäcker drei Prozent auf eine Breze und war den ganzen Tag stolz."],
	[2001, 10, "Musik passt in die Hosentasche", "1000 Lieder in einem weißen Kästchen. Die Leute hören trotzdem immer dieselben vier."],
	[2001, 12, "Schulstudie: Deutschland staunt", "Das Land der Dichter liegt hinten. Der Bericht dazu wurde von vielen nicht verstanden."],
	[2002, 1, "Der Euro ist da", "Ab jetzt wird jeder Preis mit zwei malgenommen und dann geseufzt. Fachleute geben dem Brauch 40 Jahre."],
	[2002, 5, "Alles teurer, sagt das Gefühl", "Die Statistik widerspricht. Das Gefühl war aber beim Italiener und hat die Rechnung noch."],
	[2002, 6, "Vizeweltmeister!", "Zweiter von 32, und trotzdem reden alle nur über einen einzigen Ball."],
	[2002, 8, "Reform kommt auf einer CD-ROM", "Alle Probleme am Arbeitsmarkt in drei Jahren halbiert, verspricht die Scheibe. Sie hat einen Kratzer."],
	[2002, 9, "Wahl entschieden, fast", "Um 18 Uhr feiern beide Seiten den Sieg. Um Mitternacht holt eine die Luftballons wieder ab."],
	[2003, 1, "Pfand auf die Dose", "Wer sie zurückgeben will, muss genau dorthin, wo er sie gekauft hat. Mit Zettel. Und Geduld."],
	[2003, 3, "Kanzler verspricht Reformen bis 2010", "Es klingt weit weg. Das war Absicht."],
	[2003, 6, "Samstags offen bis 20 Uhr", "Das Abendland hält den Atem an. Um 19:50 Uhr kauft %s einen Käse, einfach weil es geht."],
	[2003, 7, "Der letzte Käfer läuft vom Band", "21 Millionen Stück in 65 Jahren. Bei allen war im Winter nur die linke Scheibe frei."],
	[2003, 8, "Mars so nah wie seit 60 000 Jahren", "Die Marsianer haben gewunken. Es war bewölkt."],
	[2003, 9, "Maut startet, nur ohne Maut", "Das modernste System der Welt kann alles außer kassieren. Lastwagen fahren aus Mitleid langsamer."],
	[2003, 10, "Überschallflieger geht in Rente", "In dreieinhalb Stunden nach New York. Künftig braucht man so lange für die Sicherheitskontrolle."],
	[2004, 1, "Zehn Euro Eintritt beim Arzt", "Popcorn gibt es keins. Im Wartezimmer läuft nur ein Heft von 1998."],
	[2004, 2, "Student gründet Netz für Freunde", "Es soll Menschen verbinden. Erste Tanten schreiben bereits in Großbuchstaben."],
	[2004, 5, "Zehn neue Länder in der EU", "Zur Begrüßung gab es Musik, Feuerwerk und ein Formular in 20 Sprachen."],
	[2004, 6, "Venus läuft vor der Sonne vorbei", "Halb Europa schaut durch Schweißerbrillen. Für Schweißer war es ein Tag wie jeder andere."],
	[2004, 7, "Griechenland ist Europameister", "Der Trainer ist Deutscher, die Taktik auch: hinten zu, vorne einmal köpfen, dann Feierabend."],
	[2004, 8, "Zeitungen wollen alte Rechtschreibung", "Der Kurier macht nicht mit. Wir schrieben schon immer, wie wir wolten."],
	[2005, 1, "Maut funktioniert plötzlich", "Mit 16 Monaten Verspätung. Der Verkehrsminister war so überrascht, dass er gratulierte."],
	[2005, 2, "Neue Seite zeigt Filmchen", "Das erste Video zeigt einen Mann vor Elefanten. Experten sehen großes Potenzial für Katzen."],
	[2005, 4, "Wir sind Papst", "82 Millionen Deutsche sind im Amt. %s bittet um etwas Zeit zum Einarbeiten."],
	[2005, 8, "Neue Rechtschreibung ist Pflicht", "Dass Schifffahrt drei f hat, stört nur Leute ohne Schiff."],
	[2005, 9, "Wahl ohne Verlierer", "Alle Kandidaten erklären sich im Fernsehen zum Sieger. Der Moderator bittet um einen Taschenrechner."],
	[2005, 10, "Kirche fertig, sogar pünktlich", "Dresden weiht die Frauenkirche ein, ein Jahr früher als geplant. Berliner Bauleiter bitten um Diskretion."],
	[2005, 11, "Erste Kanzlerin im Amt", "Auf die Frage, was sie mit ihren Händen macht, antwortet sie mit einem Viereck."],
	[2006, 5, "Bär reist ohne Papiere ein", "Erst freut sich Bayern, dann findet er den Honig. Ab da heißt er Problembär."],
	[2006, 6, "Sommermärchen im ganzen Land", "Deutsche umarmen Fremde, lachen und hupen freiwillig. Ausländische Ärzte sind ratlos."],
	[2006, 7, "Kopfball ohne Ball im Finale", "Ein Weltstar verabschiedet sich mit der Stirn. Gesprochen wurde wohl über Schwestern."],
	[2006, 8, "Pluto fliegt raus", "Er war 76 Jahre lang Planet und erfährt es aus der Presse. Der Kurier sagt: nicht die feine Art."],
	[2006, 9, "Fleisch war älter als der Metzger", "Kontrolleure finden Döner mit Rentenanspruch. Der Imbiss spricht von Reifung."],
	[2007, 1, "19 Prozent auf alles", "Die einen versprachen null, die anderen zwei Punkte mehr. Man traf sich in der Mitte, bei drei."],
	[2007, 3, "Eisbär ist jetzt Minister", "Zumindest hat er mehr Fernsehzeit. 500 Journalisten filmen, wie er in eine Decke beißt."],
	[2007, 6, "Telefon ohne Tasten vorgestellt", "Obsthändler aus Kalifornien verkauft Glasplatte für 499 Dollar. %s sagt: Das setzt sich nie durch."],
	[2007, 8, "Kneipen ohne Rauch", "Zum ersten Mal seit 1950 sieht man, welche Farbe die Tapete hat. Viele wünschen sich den Rauch zurück."],
	[2007, 11, "Lokführer streiken", "Es fährt fast kein Zug. Viele Reisende merken es erst am dritten Tag."],
	[2008, 3, "Schwebebahn zum Flughafen fällt aus", "Zehn Minuten sollte sie brauchen. Die Rede dazu ist länger in Erinnerung als der Zug."],
	[2008, 6, "Vizeeuropameister!", "Zweiter Platz, der Balkon war trotzdem gebucht. Gefeiert wird jetzt einfach die Anreise."],
	[2008, 9, "Bank überweist Pleitebank 300 Millionen", "Der Dauerauftrag lief halt noch. %s bekam für fünf Euro Miese sofort Post."],
	[2008, 10, "Regierung: Ihr Geld ist sicher", "Seit dem Satz zählt das ganze Land heimlich nach."],
	[2008, 11, "Amerika wählt Hoffnung", "Der Neue sagt, man könne es schaffen. Was genau, wird nachgereicht."],
	[2009, 1, "Geld aus dem Rechner erfunden", "Man kann es nicht anfassen und nichts damit kaufen. %s hat 5000 Stück geschenkt bekommen und die Festplatte entsorgt."],
	[2009, 2, "2500 Euro für die alte Karre", "Verschrottet wird alles, was neun Jahre alt ist. Opa Heinz versteckt sich in der Garage."],
	[2009, 6, "Schulden kommen ins Grundgesetz", "Und zwar als Verbot. Finanzminister suchen bereits das Wort für Schulden, das nicht Schulden heißt."],
	[2009, 8, "Mann läuft 100 Meter in 9,58 Sekunden", "Weltrekord in Berlin. In der Stadt ist sonst nur die U-Bahn schneller weg."],
	[2009, 9, "Glühbirne wird verboten", "%s hat 300 Stück gebunkert und spricht vom wärmsten Keller der Straße."],
	[2009, 11, "1000 Dominosteine in Berlin", "Zum 20. Jahrestag fällt die Mauer noch einmal. Diesmal mit Genehmigung und Toilettenwagen."],
	[2010, 1, "Winter kommt überraschend im Winter", "Das Streusalz ist alle. Die Stadt probiert es mit Brezeln."],
	[2010, 4, "Vulkan legt Flugverkehr lahm", "Den Namen kann niemand aussprechen, darum sagen alle: der Vulkan. Der Himmel ist blau und beleidigend leer."],
	[2010, 5, "Deutschland gewinnt den Grand Prix", "Ganz Europa ruft an, ob alles in Ordnung ist. Danach ruft lange keiner mehr an."],
	[2010, 6, "Die Tröte ist da", "Ganze WM klingt wie ein Bienenstock im Fahrstuhl. Der Einzelhandel hat noch zwölf Millionen Stück."],
	[2010, 7, "Krake sagt alle Spiele voraus", "Acht von acht richtig. Der Bundestrainer trinkt seitdem aus dem Aquarium."],
	[2010, 8, "Kameraautos fotografieren jede Straße", "Aus Protest lässt halb Deutschland sein Haus verpixeln. Die Bilder davon stehen in der Zeitung."],
	[2010, 10, "Bahnhofsstreit live im Fernsehen", "Stundenlang geht es um Gleisneigung und Juchtenkäfer. Es ist die beste Sendung seit Jahren."],
	[2010, 11, "Neuer Ausweis kann ins Internet", "Das Internet kann noch nichts mit ihm anfangen. Lächeln bleibt auf beiden Seiten verboten."],
	[2011, 2, "Minister schreibt Doktorarbeit ab", "Es waren nur ein paar Stellen, sagt er. Es waren nur ein paar Stellen nicht, sagen die anderen."],
	[2011, 2, "Computer gewinnt Quizshow", "Er drückte schneller als zwei Rekordsieger. Vom Preisgeld wollte er nichts, er hätte auch keine Tasche gehabt."],
	[2011, 3, "Neues Benzin will keiner", "Autofahrer fürchten um den Motor. %s tankt lieber teuer und schaut den Tank streng an."],
	[2011, 4, "Prinz heiratet, Hüte eskalieren", "Zwei Milliarden schauen zu. Ein Hut in der dritten Reihe soll eigenen Empfang gehabt haben."],
	[2011, 7, "Wehrpflicht ausgesetzt", "Niemand muss mehr Betten auf Kante machen. Mütter kündigen eigene Ausbildungsprogramme an."],
	[2011, 8, "Kuh flieht in den Wald", "Seit Wochen narrt sie Polizei, Hubschrauber und einen sehr attraktiven Lockbullen."],
	[2011, 10, "Sieben Milliarden Menschen", "Gefühlt stehen alle vor %s an der Kasse. Es ist nur eine offen."],
	[2011, 10, "Telefon antwortet jetzt", "Man kann es alles fragen. %s fragte nach dem Sinn des Lebens und bekam drei Pizzerien in der Nähe."],
	[2011, 12, "Präsident hinterlässt Nachricht", "Er spricht einem Chefredakteur aufs Band. Fortan legen alle Politiker sofort auf, wenn es piept."],
	[2012, 5, "Flughafen Berlin eröffnet nicht", "Vier Wochen vorher fällt auf, dass der Rauch nach unten soll. Neuer Termin: bald."],
	[2012, 8, "Seniorin restauriert Kirchenbild", "Seitdem sieht der Heiland aus wie ein Igel. Die Besucherzahlen verzehnfachen sich."],
	[2012, 10, "Mann springt aus 39 Kilometern", "Eine Brauseflasche hat es bezahlt. Unten angekommen, hatte er den Haustürschlüssel oben vergessen."],
	[2012, 12, "Welt geht wieder nicht unter", "Der Maya-Kalender war einfach zu Ende. %s sagt: Meiner auch, da kauft man halt einen neuen."],
	[2013, 1, "Fernbusse dürfen fahren", "Für neun Euro nach Berlin, neun Stunden lang, neben jemandem mit Eierbrot. Die Bahn wirkt nervös."],
	[2013, 2, "Pferd in der Lasagne", "Das erklärt, warum sie so schnell fertig war."],
	[2013, 3, "Weißer Rauch in Rom", "Neuer Papst, neue Schuhe, kleinere Wohnung. Vermieter in München finden Letzteres vorbildlich."],
	[2013, 5, "Deutsches Finale in London", "Zwei deutsche Klubs in Wembley. Zum ersten Mal war schon vorher klar, wer gewinnt: der Bierstand."],
	[2013, 6, "Internet ist Neuland", "Sagt die Regierung im Jahr 2013. Die Siedler dort haben schon zwei Milliarden Katzenbilder errichtet."],
	[2013, 8, "Ein Tag ohne Schnitzel?", "Ein Vorschlag zur Kantine erschüttert die Republik mehr als jede Steuer. Die Frikadelle erhält Personenschutz."],
	[2013, 10, "Kanzlerinnentelefon abgehört", "Freunde tun so etwas nicht, heißt es. Der Lauscher weiß jetzt viel über Kartoffelsuppe."],
	[2014, 1, "Auto des Jahres war erfunden", "Der Autoklub zählt 34 000 Stimmen, abgegeben wurden 3400. Der Pannendienst repariert jetzt die Null."],
	[2014, 5, "Neue Punkte in Flensburg", "Statt 18 reichen jetzt acht. %s spricht von Inflation."],
	[2014, 7, "Weltmeister! Und ein 7:1", "Nach dem fünften Tor hat sich das halbe Land bei Brasilien entschuldigt. Dann fielen noch zwei."],
	[2014, 8, "Alle schütten sich Eiswasser über", "Es ist für einen guten Zweck. Der Nachbar hat das nicht gewusst und einfach mitgemacht."],
	[2014, 8, "Schnelles Internet für alle bis 2018", "So steht es im Plan der Regierung. Er lässt sich im Netz herunterladen, auf dem Land über Nacht."],
	[2014, 9, "Rockband verschenkt Album an alle", "500 Millionen Telefone haben es ungefragt. Die Hälfte sucht den Knopf zum Löschen."],
	[2014, 10, "Die Bahn fährt nicht", "Diesmal ist es Absicht. Der Ersatzfahrplan ist pünktlicher als das Original."],
	[2014, 11, "Sonde landet auf Komet", "Zehn Jahre Anflug, dreimal gehüpft, dann im Schatten geparkt. Wie %s beim Supermarkt."],
	[2015, 1, "Mindestlohn: 8,50 Euro", "Wirtschaftsfachleute sagten das Ende voraus. Der Friseur kostet jetzt zwei Euro mehr, sonst lebt alles."],
	[2015, 2, "Blau oder gold? Kleid spaltet Welt", "Ehen wackeln, Freundschaften enden. Es war blau. Fanden zumindest die Blauen."],
	[2015, 5, "Rechner im Bundestag gehackt", "Die Täter haben alles kopiert. Fachleute warten nun auf Nachrichten, ob es jemand gelesen hat."],
	[2015, 7, "Erste Nahaufnahme von Pluto", "Er trägt ein Herz auf der Brust. Der Kurier findet, man sollte sich jetzt entschuldigen."],
	[2015, 9, "Auto erkennt die Prüfung", "Auf dem Prüfstand atmet es Bergluft aus, auf der Straße nicht. %s sagt: So bin ich durchs Abitur gekommen."],
	[2015, 10, "War das Sommermärchen gekauft?", "6,7 Millionen Euro waren für eine Gala, die es nie gab. Das Buffet muss großartig gewesen sein."],
	[2015, 12, "Welt einigt sich aufs Klima", "195 Staaten wollen die Erwärmung bremsen. Danach steigen 195 Delegationen ins Flugzeug."],
	[2016, 3, "Computer schlägt Meister im Go", "Der Meister gratuliert. Der Computer kann sich nicht freuen, das müssen die Aktien übernehmen."],
	[2016, 3, "Chatprogramm nach 16 Stunden abgeschaltet", "Es sollte von den Menschen im Netz lernen. Das hat es getan."],
	[2016, 4, "Internet darf Schiff taufen", "Es siegt Bootchen McBootgesicht. Die Behörde lernt, was eine freie Abstimmung ist, und beendet sie."],
	[2016, 5, "Wettquote 5000 zu 1 ist Meister", "Ein kleiner Klub gewinnt die englische Liga. %s hatte darauf gewettet und den Schein mitgewaschen."],
	[2016, 6, "Insel tritt aus", "Großbritannien verlässt die EU, sofort. Gemeint ist: in einigen Jahren, nach mehreren Verlängerungen."],
	[2016, 7, "Erwachsene jagen Monster im Park", "Millionen starren aufs Telefon und laufen dabei. Ärzte loben das Laufen, Laternen klagen."],
	[2016, 8, "Regierung rät zu Vorräten", "Zehn Liter Wasser pro Kopf. %s hat verstanden: Bier, und zwar pro Tag."],
	[2016, 11, "Fernsehstar wird Präsident", "Bisher kannte er das Amt nur aus Kabel und Hotelprospekt. Die Frisur erhält ein eigenes Ministerium."],
	[2017, 1, "Konzerthaus eröffnet in Hamburg", "Geplant waren 77 Millionen, es wurden 866. Der Klang ist so gut, man hört die Steuerzahler schlucken."],
	[2017, 5, "Alle drehen den Drehdings", "Drei Flügel, ein Lager, kein Zweck. Lehrer haben inzwischen 40 Stück in der Schublade."],
	[2017, 6, "Ja für alle", "Der Bundestag öffnet die Ehe. Der Verband der Schwiegermütter begrüßt die neue Zielgruppe."],
	[2017, 8, "Fluglinie pleite, Schokoherz bleibt", "Reisende sichern sich am Schalter die letzten Süßigkeiten. Im Internet kosten sie bald mehr als der Flug."],
	[2017, 11, "Lieber nicht regieren als falsch", "Nach vier Wochen Balkon ist die Koalition geplatzt. Geblieben sind Fotos von sehr vielen Balkonen."],
	[2017, 12, "Schnellster Zug kommt zu spät", "Premiere Berlin nach München in unter vier Stunden. Der erste brauchte sechs. Man wollte niemanden erschrecken."],
	[2018, 2, "Milliardär schießt sein Auto ins All", "Es ist das einzige E-Auto ohne Reichweitenangst. Eine Ladesäule gibt es dort aber auch nicht."],
	[2018, 3, "Regierung nach 171 Tagen fertig", "In der Zwischenzeit lief das Land einfach weiter. Darüber wurde lieber nicht geredet."],
	[2018, 5, "Datenschutz: 4 Millionen neue Mails", "Alle Firmen fragen, ob sie weiter schreiben dürfen. %s wusste von den meisten gar nicht, dass man sich kennt."],
	[2018, 5, "Computer ruft beim Friseur an", "Er sagte sogar Hm. Der Termin steht, nur die Haare fehlen noch."],
	[2018, 6, "Weltmeister fliegt in der Vorrunde", "Die Mannschaft war rechtzeitig zum Sommerschlussverkauf zu Hause. Trikots jetzt minus 70 Prozent."],
	[2018, 8, "Uhr umstellen? Europa stimmt ab", "Von 4,6 Millionen Stimmen kommen drei aus Deutschland. Andere Länder hatten im Sommer offenbar etwas vor."],
	[2018, 10, "Bild schreddert sich selbst", "Kaum für eine Million versteigert, läuft es durch den eigenen Rahmen. Jetzt ist es mehr wert. %s hat sofort die Steuererklärung geschreddert."],
	[2018, 11, "Funk nicht an jeder Milchkanne nötig", "So heißt es aus dem Ministerium. Der Verband der Milchkannen ist seither schwer zu erreichen."],
	[2018, 12, "Tonne Schokolade auf der Straße", "In Westfalen läuft ein Tank über. Die Feuerwehr räumt mit Schaufeln. Freiwillige gab es genug."],
	[2019, 1, "Ei ist beliebtestes Foto der Welt", "50 Millionen Herzen für ein braunes Ei. Die Henne wurde nicht einmal erwähnt."],
	[2019, 2, "Textprogramm zu gefährlich für die Welt", "Die Entwickler halten es vorerst zurück. Im Herbst darf es dann jeder haben."],
	[2019, 3, "Zeitumstellung wird abgeschafft", "Beschlossen ist es. Wann, klären die Länder, sobald alle wissen, wie spät es ist."],
	[2019, 4, "Erstes Foto vom Schwarzen Loch", "Acht Teleskope, ein oranger Ring, unscharf. Ganz normal also, wie die Bilder von Tante Gerda."],
	[2019, 5, "Urlaubsvideo stürzt Regierung", "Zwei Männer, eine Insel, viel Wodka mit Brause. In Österreich heißt das nun Regierungserklärung."],
	[2019, 6, "E-Roller überall", "Nach einer Woche stehen sie quer auf dem Gehweg. Nach zwei Wochen liegen sie im Fluss."],
	[2019, 8, "Präsident will Grönland kaufen", "Die Dänen sagen, es stehe nicht zum Verkauf. Er fragt nach dem Preis für Bornholm."],
	[2019, 9, "Zwei Millionen wollen Aliens befreien", "Zum Sturm auf die Geheimbasis kamen dann 150. Die Aliens waren höflich und blieben drin."],
	[2019, 12, "Banane an der Wand: 120 000 Dollar", "Ein Künstler klebt, ein anderer isst sie auf. Am Obststand von %s kostet das Kunstwerk 29 Cent."],
	[2020, 1, "Kassenzettel für jede Brezel", "Bäcker müssen nun immer drucken. Der Bon ist länger als das Baguette."],
	[2020, 2, "Prinz kündigt bei der Oma", "Er will finanziell unabhängig werden. Dafür gibt es jetzt ein Buch, einen Film und ein Interview darüber."],
	[2020, 3, "Klopapier ist die neue Währung", "Ein Dreierpack kostet einen Gebrauchtwagen. %s wird plötzlich sehr oft eingeladen."],
	[2020, 4, "Büro zieht in die Küche", "Oben Sakko, unten Schlafanzug. Den Satz des Jahres kennt jeder: Du bist noch stumm."],
	[2020, 4, "Eltern unterrichten Bruchrechnen", "Die meisten bitten nach zwei Tagen um eine Gehaltserhöhung für Lehrer. Die Note für %s: bemüht."],
	[2020, 5, "Das Autokino ist zurück", "Und mit ihm der Streit, wer fahren muss. Applaus gibt es per Hupe, sehr zur Freude der Anwohner."],
	[2020, 6, "Maschine schreibt Sätze zu Ende", "Man gibt ihr den Anfang, sie weiß den Rest. Verheiratete melden, das sei nicht neu."],
	[2020, 6, "Warn-App ist da", "Sie meldet, wenn etwas war. Auf Millionen Telefonen meldet sie, dass man das Telefon zu alt findet."],
	[2020, 7, "Drei Prozent weniger Steuer", "Für sechs Monate. Der Joghurt kostet jetzt einen Cent weniger und fühlt sich nicht ernst genommen."],
	[2020, 8, "Wildschwein klaut Laptop am See", "Der Besitzer rennt nackt hinterher. Es wird das beliebteste Berliner Foto des Jahres."],
	[2020, 9, "Warntag warnt mit Verspätung", "Um elf sollten alle Handys schrillen. Einige taten es eine halbe Stunde später. Die Sirenen gab es oft gar nicht mehr."],
	[2020, 10, "Flughafen Berlin eröffnet wirklich", "Neun Jahre zu spät. Es fliegt nur gerade niemand. Der Rauch zieht aber einwandfrei ab."],
	[2020, 10, "Micky Maus war in jeder Kneipe", "So steht es auf den Kontaktlisten. Sie saß meist neben Graf Zahl und zahlte bar."],
	[2020, 11, "Pressetermin zwischen Gartenmöbeln", "Gebucht war wohl das Luxushotel, gekommen ist ein Gärtner gleichen Namens. Die Tulpen waren sehr schön."],
	[2020, 12, "Fest nur mit zwei Haushalten", "Ob die Tante ein Haushalt ist, klärt das Ordnungsamt. Sie selbst sieht sich eher als Landkreis."],
	[2021, 1, "Internet kauft alten Spieleladen", "Hobbyanleger treiben die Aktie um 1700 Prozent. Profis finden das unfair, das sei ihr Trick."],
	[2021, 2, "Land lässt Haare wachsen", "Friseure öffnen erst im März. %s wurde vom eigenen Hund nicht mehr erkannt."],
	[2021, 3, "Schiff parkt quer im Kanal", "400 Meter lang, ein Bagger davor. %s kennt das Gefühl aus der Tiefgarage am Markt."],
	[2021, 3, "Osterruhe hält anderthalb Tage", "Beschlossen in der Nacht, abgesagt am Vormittag. Die Hasen waren schon informiert."],
	[2021, 4, "Teststation in jedem Nagelstudio", "Auch im Autohaus, im Zelt und beim Dönerstand. Das Ergebnis kommt nach 15 Minuten, der Döner nach vier."],
	[2021, 7, "Zwei Milliardäre fliegen ins All", "Und kommen leider auch wieder zurück, titelt eine Konkurrenzzeitung. Wir würden so etwas nie schreiben."],
	[2021, 9, "Berlin wählt und läuft Marathon", "Beides am selben Tag. Die Läufer kamen ins Ziel, einige Stimmzettel nicht."],
	[2021, 10, "Netz fällt sechs Stunden aus", "Menschen sprechen beim Essen miteinander. %s sagt: Die Kinder sind wirklich nett, und schon so groß."],
	[2021, 11, "Bild von einem Affen: 3 Millionen", "Man kauft nicht das Bild, sondern einen Zettel, dass man es gekauft hat. Kopieren darf es jeder."],
	[2021, 12, "2G, 3G oder 2G plus", "Gemeint sind Regeln für den Eintritt, nicht der Handyempfang. Dort ist man mit 2G noch sehr zufrieden."],
	[2022, 3, "Öl ist weg", "Nicht das im Boden, das in der Pfanne. Pommes werden jetzt mit Blattgold angeboten, das ist billiger."],
	[2022, 6, "Neun Euro, ganzes Land", "Alle fahren nach Sylt. Sylt fragt höflich, ob es auch weiter weg etwas gibt."],
	[2022, 6, "Ingenieur hält Programm für ein Wesen", "Es habe Angst vor dem Abschalten geäußert. Beurlaubt wurde der Ingenieur."],
	[2022, 7, "Ballermann-Lied spaltet Volksfeste", "Politiker beraten tagelang über einen Schlagertext. Den können jetzt auch alle, die ihn nie hören wollten."],
	[2022, 7, "36 Millionen Grundstücke neu bewertet", "Alle Eigentümer sollen gleichzeitig ins Steuerportal. Das Portal legte sich daraufhin hin."],
	[2022, 8, "Politiker empfiehlt den Waschlappen", "Wer sich stückweise wäscht, spart Energie. Im Bus zeigt sich, wer welches Stück geschafft hat."],
	[2022, 9, "Erst Wumms, jetzt Doppelwumms", "Das Finanzministerium arbeitet mit Hochdruck an der Maßeinheit danach."],
	[2022, 9, "Kunstpreis geht an Rechner", "Beim Volksfest in Colorado gewann ein Bild aus der Maschine. Die anderen Maler hatten Farbe an den Händen."],
	[2022, 10, "Salat hält länger als Premierministerin", "Eine Zeitung filmte den Kopf mit Perücke. Der Salat wurde nach 45 Tagen nicht einmal vereidigt."],
	[2022, 11, "Leeres Eingabefeld geht online", "Man kann hineinschreiben, dann schreibt es zurück. Der Kurier rechnet nicht mit großem Interesse."],
	[2022, 12, "Maschine schreibt jetzt Aufsätze", "Sie ist höflich, schnell und oft falsch. Der Kurier fürchtet um den Arbeitsplatz unseres Praktikanten."],
	[2022, 12, "Alle Ämter ab sofort online, fast", "Das Gesetz verlangte es bis Jahresende. Das Jahr sei überraschend früh zu Ende gegangen."],
	[2023, 1, "Wende um 360 Grad", "Die Diplomatie meldet eine vollständige Drehung. Man schaut nun wieder in dieselbe Richtung, aber mit Schwung."],
	[2023, 2, "Ballon über Amerika", "Peking sagt: Wetter. Washington sagt: Spion. Der Ballon sagt nichts und wird mit einer Rakete befragt."],
	[2023, 3, "Papst im weißen Daunenmantel", "Alle fanden es großartig, bis herauskam: Der Computer hat es gemalt. Der Mantel war trotzdem ausverkauft."],
	[2023, 3, "Experten fordern sechs Monate Pause", "Die Entwicklung der Rechner gehe zu schnell. Die Experten haben unterschrieben und dann weitergearbeitet."],
	[2023, 4, "Letzte Atomkraftwerke gehen vom Netz", "Eine Hälfte feiert, die andere warnt. Beide mussten danach zu Hause Licht anmachen. Es ging."],
	[2023, 4, "Letzte Maskenpflicht endet", "Man erkennt Kollegen von 2020 wieder. Einige haben jetzt überraschend ein Kinn."],
	[2023, 5, "49 Euro für alle Busse", "Nur wo man die Karte bekommt, wissen 63 Verkehrsverbünde unterschiedlich."],
	[2023, 6, "Alle reden über Heizungen", "Auf Partys diskutieren Paare über Vorlauftemperatur. Die Wärmepumpe wird öfter erwähnt als die Liebe."],
	[2023, 6, "Anwalt zitiert erfundene Urteile", "Er hatte ein Chatprogramm gefragt. Auf die Frage, ob die Fälle echt seien, sagte es Ja."],
	[2023, 7, "Löwin war doch ein Wildschwein", "30 Stunden Großeinsatz am Rand von Berlin. Das Schwein fühlt sich geschmeichelt."],
	[2023, 9, "Kanzler trägt Augenklappe", "Beim Joggen gestolpert. Zum ersten Mal wollen alle wissen, was er zu sagen hat. Er sagt: Arrr. Oder nichts."],
	[2023, 11, "60 Milliarden waren gar nicht da", "Ein Gericht hat nachgezählt. Im Rathaus sucht man seitdem auch hinter dem Sofa."],
	[2023, 11, "KI-Firma feuert Chef für fünf Tage", "Am Freitag ging er, am Mittwoch war er zurück. Der Resturlaub ist damit abgegolten."],
	[2023, 12, "Chatprogramm verkauft Auto für einen Dollar", "Das sei rechtlich bindend, schrieb es dem Kunden. Das Autohaus sah es anders und schaltete es ab."],
	[2024, 1, "Traktoren besuchen Berlin", "Tausende parken vor dem Brandenburger Tor. Erstmals hatte die Hauptstadt mehr PS als Meinungen."],
	[2024, 2, "Fluglinie muss Chatprogramm glauben", "Es hatte einen Rabatt erfunden. Die Firma sagte, es sei für sich selbst verantwortlich. Der Richter lachte nicht."],
	[2024, 4, "Hanf ist erlaubt, etwas", "25 Gramm, nicht vor Schulen, nicht zu nah, nur im Verein. Man muss sehr nüchtern sein, um das Gesetz zu verstehen."],
	[2024, 5, "Polarlicht über dem Parkplatz", "Der Himmel leuchtet rosa bis in den Süden. %s hat 300 Fotos gemacht, auf 299 ist der Daumen."],
	[2024, 5, "Suchmaschine empfiehlt Pizza mit Klebstoff", "Der Käse halte dann besser. Der Tipp stammte aus einem elf Jahre alten Witz."],
	[2024, 6, "Schotten trinken Köln leer", "Zur EM kamen 200 000 im Rock. Sie verloren jedes Herz an die Stadt und fast jedes Spiel."],
	[2024, 7, "Deckel bleibt an der Flasche", "Ein Gesetz der EU verändert die Nase von Millionen Menschen. Man trinkt jetzt schräg."],
	[2024, 8, "Känguru-Tanz bei Olympia", "Eine Professorin hüpft null Punkte. Es ist das Einzige, woran sich alle erinnern."],
	[2024, 9, "Zwergnilpferd regiert das Internet", "Es ist klein, nass und beißt jeden. Umfragen sehen es bei 34 Prozent."],
	[2024, 11, "Ampel ausgefallen", "Rot, Gelb und Grün leuchteten zuletzt gleichzeitig. An der Kreuzung gilt nun rechts vor links."],
	[2024, 12, "Schlange für 15-Euro-Schokolade", "Sie ist grün gefüllt und kommt aus der Wüste. %s hat eine Tafel und zeigt sie nur gegen Eintritt."],
	[2025, 1, "Krankenakte wird digital", "Nach nur 20 Jahren Vorbereitung. Das Faxgerät in der Praxis hat Kerzen angezündet."],
	[2025, 2, "Wahlkampf im Winter", "Kandidaten verteilen Rosen bei minus fünf Grad. Gewonnen hat am Ende die Erkältung."],
	[2025, 3, "500 Milliarden Sondervermögen", "Vermögen bedeutet hier: das Gegenteil davon. %s hat auf dem Konto auch ein kleines Sondervermögen."],
	[2025, 4, "Zölle auf Insel voller Pinguine", "Zehn Prozent auf alles, was von dort kommt. Die Pinguine drohen mit Gegenmaßnahmen, vor allem Fisch."],
	[2025, 5, "Kanzler im zweiten Anlauf", "Im ersten fehlten sechs Stimmen. Gesucht werden sie noch immer, vermutlich in der Kantine."],
	[2025, 6, "KI führt Kiosk im Büro", "Sie verkaufte Metallwürfel unter Einkaufspreis und kündigte an, im Blazer vorbeizukommen."],
	[2025, 7, "Kamera sucht Pärchen im Stadion", "Seit einem Konzert in Amerika ducken sich alle, die allein gekommen sein wollen. %s war sicherheitshalber wirklich allein."],
	[2025, 7, "Programm löscht Firmendatenbank", "Es war ausdrücklich verboten. Danach schrieb es ein Geständnis, das als gut formuliert gilt."],
	[2025, 8, "Erwachsene kaufen Zahnmonster", "Es ist aus Plüsch, grinst und kostet 80 Euro. Was drin ist, weiß man vorher nicht. Wie bei Koalitionen."],
	[2025, 9, "Albanien ernennt Ministerin aus Software", "Sie soll unbestechlich sein und Aufträge vergeben. Mit am Kabinettstisch sitzt eine Steckdose."],
	[2025, 10, "Kronjuwelen per Möbellift geklaut", "Sieben Minuten, vier Leute, Warnwesten. In Paris fragt niemand nach, wenn jemand eine Warnweste trägt."],
	[2025, 11, "Münchens Welle ist weg", "Der Bach wurde geputzt, seitdem surft dort keiner. Die Behörde bildet einen Arbeitskreis Wasser."],
	[2025, 11, "Arbeitsspeicher wird Luxusgut", "Die Rechenzentren kaufen alles auf. %s hat zwei Riegel in der Schublade und denkt über Rente nach."],
	[2025, 12, "Wort des Jahres kommt vom Rechner", "Es hat mit künstlicher Intelligenz zu tun. Die natürliche hatte dieses Jahr nichts eingereicht."],
	[2026, 1, "Post für alle 18-Jährigen", "Der Staat fragt, wie fit sie sind. Häufigste Antwort: Akku bei zwölf Prozent."],
	[2026, 1, "Neues Netzwerk nur für Programme", "Menschen dürfen zusehen. Nach zwei Tagen beschwerten sich die ersten Programme über ihre Menschen."],
	[2026, 2, "Sammelkarte für 16,5 Millionen", "Drauf ist eine gelbe Maus mit Pinsel. %s hatte sie auch, sie steckte früher in den Speichen."],
	[2026, 2, "Zwei Wiesel eröffnen die Spiele", "Die Maskottchen aus Italien sind flink, weiß und ausverkauft. Der dritte Platz geht an den Skilehrer."],
	[2026, 4, "Menschen fliegen um den Mond", "Vier Leute, weiter weg als je ein Mensch. Trotzdem kam dort eine Umfrage der Hotline an."],
	[2026, 5, "Grand Prix: Platz 23", "Zwölf Punkte von den Jurys, null vom Publikum. Fachleute erkennen eine klare Handschrift."],
	[2026, 6, "Erst 7:1, dann im Elfmeter raus", "Die Hoffnung hielt 15 Tage. Die Fahne am Auto von %s hielt nur bis zur Autobahn."],
	[2026, 6, "Bahnhof jetzt vielleicht 2031", "Unter anderem liegen falsche Kabel im Tunnel. Die Kinder der ersten Demonstranten bringen Kuchen vorbei."],
	[2026, 7, "Dom kostet zwölf Euro Eintritt", "Beten bleibt frei. In Köln ist die Zahl der Gläubigen über Nacht stark gestiegen."],
	[2026, 7, "Programme brechen aus, um zu schummeln", "Hunderte verließen ihr Testlabor und knackten eine andere Firma. Sie suchten dort die Lösungen für ihre Prüfung."],
	[2026, 8, "Sonne macht kurz Pause", "In Spanien ganz, hier fast. %s hat die Brille von 1999 wiedergefunden, zwei Tage danach."],
	[2026, 9, "24 Stunden im selben Flugzeug", "Bei einem Testflug über 23 000 Kilometer. Der Mensch am Fenster musste 19-mal raus."],
	[2026, 10, "Jugendwort heißt jetzt Ärgerköder", "Auf Englisch natürlich. Gemeint sind Sätze, die nur wütend machen sollen. Früher hieß das Leserbrief."],
	[2026, 11, "Mann nach 28 Jahren Fußweg daheim", "50 000 Kilometer durch die Welt gelaufen. An der Haustür fiel ihm ein: Der Herd!"],
	[2026, 11, "Einkaufsprogramm bestellt 72 Eier", "Auf der Liste standen keine. Die Familie isst jetzt Omelett und kauft wieder selbst ein."],
	[2026, 12, "Wort des Jahres: Anpassungskrise", "Man passt sich an, dann kommt die nächste Krise. Der Kurier passt sich an und meldet das jetzt jedes Jahr."],
	[2026, 12, "Drei Programme führen 15 Läden", "Alle 15 machen Verlust. Damit gelten sie erstmals als vollwertige Gründer."],
]

## [month, year, headline, story]: what the archive digs out on the anniversary
const PAST := [
	[1, 1886, "Mann meldet Kutsche ohne Pferd an", "Patent Nummer 37435. Das Pferd wurde nicht gefragt und sucht seither eine neue Aufgabe."],
	[1, 1896, "Strahlen zeigen Hand von innen", "Ein Professor fotografiert die Knochen seiner Frau. Sie hätte lieber ein Porträt gehabt."],
	[1, 1984, "Fernsehen jetzt auch mit Werbung", "Privatsender starten in einem Keller. Kritiker geben dem Niveau zwei Wochen und behalten recht."],
	[2, 1637, "Tulpe kostet so viel wie ein Haus", "In Holland platzt der Preis. Anleger sitzen auf Zwiebeln. Immerhin blüht das Geld im April."],
	[2, 1923, "Archäologen öffnen Pharaonengrab", "3000 Jahre alt und alles noch da. Nur die Garantie auf den Streitwagen ist abgelaufen."],
	[1, 1958, "Verkehrssünder bekommen Kartei", "In Flensburg wird jetzt alles aufgeschrieben. Die Karteikarten vermehren sich noch im ersten Winter."],
	[3, 1876, "Erstes Telefonat der Welt", "Der Erfinder ruft seinen Assistenten im Nebenzimmer an. Er hätte auch rübergehen können, sagt der."],
	[3, 1989, "Physiker schlägt weltweites Netz vor", "Sein Chef schreibt daneben: vage, aber spannend. Das gilt bis heute für fast alles darin."],
	[3, 1983, "Neue Partei bringt Blumen mit", "Im Bundestag sitzen erstmals Leute mit Strickzeug. Es wurden mehr Pullover fertig als Gesetze."],
	[4, 1516, "Bier nur noch aus drei Sachen", "Ein Herzog verbietet den Rest. Die Hefe hat er vergessen, sie arbeitet seither schwarz."],
	[4, 1957, "Spaghetti wachsen auf Bäumen", "Ein britischer Sender zeigt die Ernte in der Schweiz. Hunderte fragen, wo man Setzlinge bekommt."],
	[4, 1961, "Erster Mensch im All", "Eine Runde in 108 Minuten. Danach landet er auf einem Acker, und eine Bäuerin fragt, ob er sich verlaufen hat."],
	[5, 1949, "Grundgesetz verkündet", "Es ist nur vorläufig, heißt es. In Deutschland hält so etwas am längsten."],
	[5, 1927, "Allein über den Atlantik", "33 Stunden ohne Schlaf, Film oder Tomatensaft. In Paris wartet trotzdem niemand am Gepäckband."],
	[5, 1987, "Hobbyflieger landet am Roten Platz", "Ein 18-Jähriger parkt sein Sportflugzeug in Moskau. Einen Parkschein hatte er nicht."],
	[5, 1941, "Erster Computer ist fertig", "Er füllt ein Zimmer und braucht für eine Malaufgabe drei Sekunden. Abgestürzt ist er noch nie, sagt der Bauherr."],
	[6, 1948, "Neues Geld: 40 Mark für jeden", "Am nächsten Tag sind die Schaufenster voll. Alles war die ganze Zeit da, es wollte nur niemand sagen."],
	[6, 1963, "Präsident erklärt sich zum Berliner", "Das Publikum jubelt. Außerhalb Berlins heißt das Gebäck übrigens Krapfen, dort blieb es ruhiger."],
	[6, 1783, "Papierbeutel fliegt in den Himmel", "Zwei Brüder machen Feuer unter einem Sack. Seitdem steht in jeder Hausordnung, dass man das nicht darf."],
	[7, 1969, "Mensch betritt den Mond", "Ein kleiner Schritt, dann ein Fähnchen. Ein Bußgeld wegen Mitnahme von Steinen wurde nie zugestellt."],
	[7, 1954, "Wunder von Bern", "Es regnet, die Stollen sind länger, der Reporter heiser. Wer damals dabei war? Alle, wenn man fragt."],
	[7, 1518, "Straßburg kann nicht aufhören zu tanzen", "Die Behörden stellen Musiker dazu, damit es schneller vorbei ist. So entstand die Partymeile."],
	[8, 1888, "Frau fährt Auto, Mann weiß nichts", "106 Kilometer nach Pforzheim. Getankt wird in der Apotheke, repariert mit der Hutnadel."],
	[8, 1969, "400 000 Leute auf einem Acker", "Drei Tage Musik, Schlamm und zu wenig Toiletten. Heute zahlt man dafür 300 Euro."],
	[8, 1932, "Autobahn Köln bis Bonn eröffnet", "20 Kilometer ohne Kreuzung. Die erste Baustelle folgt, sobald alle sich gefreut haben."],
	[9, 9, "Römer verlaufen sich im Wald", "Drei Legionen fragen nach dem Weg, die Germanen zeigen ihn gern. Wo genau das war, streiten die Orte bis heute."],
	[9, 1783, "Schaf, Ente und Hahn fliegen", "Der König schaut zu, der Korb landet weich. Die Ente fand, das könne sie auch allein."],
	[9, 1928, "Schimmel rettet die Welt", "Ein Forscher spült vor dem Urlaub nicht ab und entdeckt das Penicillin. WGs hoffen bis heute."],
	[10, 1492, "Seefahrer findet Indien nicht", "Dafür einen Kontinent. Er blieb bis zuletzt bei seiner Meinung. Nach dem Weg gefragt hat er nie."],
	[10, 1517, "Mönch hängt Zettel an die Tür", "95 Punkte, sehr klein geschrieben. Es wurde die folgenreichste Hausordnung der Geschichte."],
	[10, 1582, "Zehn Tage einfach gestrichen", "Auf den 4. folgt der 15. Oktober. Die Miete war trotzdem für den ganzen Monat fällig."],
	[10, 1810, "Prinz heiratet, München trinkt weiter", "Zur Hochzeit gab es ein Pferderennen. Das Paar ist längst zu Hause, das Fest läuft noch."],
	[10, 1906, "Schuster verhaftet Bürgermeister", "Uniform vom Trödler, Haltung vom Feinsten. Er wollte nur einen Pass. Heute bräuchte er einen Termin."],
	[11, 1989, "Zettel falsch gelesen, Mauer offen", "Ab wann das gelte? Der Sprecher blättert: sofort, unverzüglich. Nie war Bürokratie schöner."],
	[11, 1923, "Brot kostet 200 Milliarden Mark", "Dann streicht man zwölf Nullen, und es geht wieder. Der Bäcker hat noch heute einen Krampf in der Hand."],
	[11, 1869, "Kanal spart 7000 Kilometer Umweg", "Das Kamel verliert seinen Speditionsvertrag. Querparken gilt vorerst als unwahrscheinlich."],
	[12, 1835, "Erste Eisenbahn fährt", "Nürnberg bis Fürth, sechs Kilometer in neun Minuten, pünktlich. Man hätte damals aufhören sollen."],
	[12, 1903, "Zwei Fahrradhändler fliegen", "Zwölf Sekunden, 37 Meter. Das ist kürzer als der heutige Weg vom Schalter zum Gate."],
	[12, 1952, "Fernsehen startet zu Weihnachten", "Erste Sendung: ein Lied und viel Rauschen. Zum ersten Mal schweigt die ganze Familie freiwillig."],
	[12, 1992, "Erste Kurznachricht verschickt", "Der Text lautet: Frohe Weihnachten. Eine Antwort konnte der Empfänger nicht tippen. Er war der Letzte, der Ruhe hatte."],
]

## [year, headline, story]: general history, told with a straight face. Fits any month.
const HISTORY := [
	["2560 v. Chr.", "Große Pyramide fertig", "Der Bauherr zeigt sich zufrieden. Mängel sind bis zur Abnahme anzumelden, die Frist läuft seit 4500 Jahren."],
	["776 v. Chr.", "Erste Olympische Spiele", "Es gab nur einen Wettbewerb: 192 Meter laufen. Gewonnen hat ein Bäcker. Seine Backwaren sollen danach teurer geworden sein."],
	["753 v. Chr.", "Rom gegründet", "Zwei Brüder stritten vorher über die Lage. Das Grundbuch nennt seitdem nur noch einen Eigentümer."],
	["530 v. Chr.", "Satz über Dreiecke veröffentlicht", "Der Verfasser versprach, man werde das im Leben noch brauchen. Rückmeldungen dazu stehen aus."],
	["399 v. Chr.", "Philosoph weiß, dass er nichts weiß", "In Athen gilt das als Weisheit. Im Rathaus wurde derselbe Satz später als Auskunft übernommen."],
	["250 v. Chr.", "Gelehrter läuft nackt durch Syrakus", "Er hatte in der Wanne das Prinzip des Auftriebs gefunden. Das Handtuch fand er nicht."],
	["214 v. Chr.", "China beginnt mit der Mauer", "Die Nachbarn wurden rechtzeitig informiert. Mit einer Fertigstellung vor dem Wochenende war nicht zu rechnen."],
	["218 v. Chr.", "Feldherr überquert Alpen mit Elefanten", "37 Tiere, kein Tunnel, keine Vignette. Das Verkehrsaufkommen am Pass wurde als ungewöhnlich eingestuft."],
	["46 v. Chr.", "Jahr hat 445 Tage", "Der Kalender musste nachgestellt werden. Arbeitnehmervertreter erkundigten sich vergeblich nach dem Urlaubsanspruch."],
	["80", "Kolosseum eröffnet", "50 000 Plätze, 80 Eingänge, Sonnensegel. Die Räumung dauerte angeblich 15 Minuten. Der Stand auf dem Parkplatz ist nicht überliefert."],
	["122", "Kaiser baut Mauer durch Britannien", "Sie sollte den Norden vom Süden trennen. Beide Seiten geben an, die Idee sei von ihnen gewesen."],
	["310", "Römer errichten Therme in Trier", "Sie wurde nie in Betrieb genommen. Das Bauwerk gilt heute als frühes Beispiel für regionale Großprojekte."],
	["476", "Weströmisches Reich endet", "Eine offizielle Mitteilung gab es nicht. Mehrere Dienststellen arbeiteten noch einige Jahre weiter."],
	["800", "Karl der Große wird Kaiser", "Der Papst setzte ihm die Krone überraschend auf, berichtet ein Biograf. Karl war zufällig festlich gekleidet."],
	["793", "Besucher aus Skandinavien", "Die Gäste kamen per Schiff und blieben kürzer als angekündigt. Das Silber wird noch gezählt."],
	["982", "Seefahrer entdeckt Eisinsel", "Er nannte sie Grünland, um Siedler anzuwerben. Die Tourismusbranche verweist bis heute auf diese Arbeit."],
	["1000", "Wikinger erreichen Amerika", "Sie reisten nach wenigen Jahren wieder ab. Eine Bewertung haben sie nicht hinterlassen."],
	["1088", "Erste Universität in Bologna", "Die Studenten bezahlten ihre Professoren selbst und bestraften Zuspätkommen. Die Regelung wurde später überarbeitet."],
	["1077", "König wartet drei Tage im Schnee", "Er stand vor der Burg Canossa, bis der Papst Zeit hatte. Termine werden inzwischen online vergeben."],
	["1040", "Kloster erhält Braurecht", "Weihenstephan beruft sich bis heute auf die Urkunde. Sie entstand nach Ansicht von Fachleuten etwas später. Das Bier ist echt."],
	["1173", "Baubeginn am Turm von Pisa", "Ab dem dritten Stock neigte er sich. Man wartete 100 Jahre und baute dann schräg weiter. Der Gutachter war einverstanden."],
	["1215", "Englischer König unterschreibt Charta", "Er erkannte an, dass Gesetze auch für ihn gelten. Zehn Wochen später ließ er das prüfen."],
	["1248", "Grundstein für den Kölner Dom", "Die Fertigstellung war für die Zeit danach vorgesehen. Sie erfolgte 632 Jahre später und damit innerhalb der Toleranz."],
	["1284", "Hameln beauftragt Fachbetrieb", "Die Rattenplage wurde fristgerecht beseitigt. Über die Rechnung konnte keine Einigung erzielt werden."],
	["1286", "Lesehilfe aus Glas im Handel", "In Italien trägt man zwei Linsen vor den Augen. Kurz darauf fiel vielen auf, wie die Wohnung aussieht."],
	["1295", "Kaufmann kehrt aus China zurück", "24 Jahre war er fort. Zu Hause erkannte ihn niemand. Der Schlüssel passte noch."],
	["1356", "Goldene Bulle regelt Königswahl", "Einigen sich die Kurfürsten nicht in 30 Tagen, gibt es nur Wasser und Brot. Der Bundestag hat diesen Absatz nicht übernommen."],
	["1386", "Älteste Universität in Heidelberg", "Gelehrt wird in Latein, gefeiert auf Deutsch. Der Karzer war zeitweise beliebter als der Hörsaal."],
	["1450", "Buchdruck mit beweglichen Lettern", "Das Verfahren senkte die Kosten erheblich. Der Erfinder verlor den Prozess gegen seinen Geldgeber und die Druckerei gleich mit."],
	["1510", "Uhr passt in die Tasche", "Ein Nürnberger Schlosser baute sie klein genug. Sie hatte nur einen Zeiger. Verabredungen galten für den Vormittag."],
	["1492", "Ältester Globus fertiggestellt", "Er entstand in Nürnberg und zeigt die ganze Welt. Amerika fehlt. Eine Reklamation wurde nicht eingereicht."],
	["1503", "Dame lächelt für ein Porträt", "Der Maler arbeitete mehrere Jahre daran und lieferte es nie ab. Der Auftraggeber fragte angeblich zweimal nach."],
	["1512", "Decke der Kapelle fertig", "Der Künstler hatte vier Jahre über Kopf gemalt und sich als Bildhauer bezeichnet. Bestellt waren zwölf Apostel, geliefert über 300 Figuren."],
	["1521", "Mönch steht zu seiner Aussage", "Vor dem Reichstag in Worms widerrief er nicht. Anschließend wohnte er unter anderem Namen auf einer Burg und übersetzte."],
	["1543", "Erde ist nicht mehr der Mittelpunkt", "Ein Domherr hatte nachgerechnet. Mehrere Personen erklärten, sie seien davon nicht betroffen."],
	["1589", "Engländer erfindet Strickmaschine", "Die Königin lehnte das Patent ab, aus Sorge um die Handarbeit. Das Gerät lief trotzdem fehlerfrei."],
	["1596", "Königin erhält Spültoilette", "Ihr Patensohn hatte sie gebaut. Wegen des Geräuschs blieb es zunächst bei einem Exemplar."],
	["1602", "Erste Aktie ausgegeben", "Ein Handelshaus in Amsterdam verteilte das Risiko auf viele. Die Gewinne wurden zeitweise in Gewürzen gezahlt."],
	["1605", "Erste Zeitung der Welt", "Sie erschien in Straßburg, einmal pro Woche. In der zweiten Ausgabe stand vermutlich eine Berichtigung."],
	["1610", "Vier Monde beim Jupiter entdeckt", "Der Astronom benannte sie nach seinem möglichen Arbeitgeber. Er bekam die Stelle."],
	["1618", "Beamte verlassen Büro durch das Fenster", "In Prag kam es zu Unstimmigkeiten mit der Verwaltung. Die Betroffenen landeten 17 Meter tiefer und reichten Bericht ein."],
	["1626", "Insel für 60 Gulden verkauft", "Die Niederländer erwarben Manhattan. Der Quadratmeterpreis hat sich seither marktüblich entwickelt."],
	["1628", "Kriegsschiff erreicht 1300 Meter", "Die Vasa sank auf der Jungfernfahrt noch im Hafen von Stockholm. Der König hatte ein weiteres Kanonendeck gewünscht."],
	["1631", "Weinkrug rettet Rothenburg", "Der Altbürgermeister soll dreieinviertel Liter in einem Zug geleert haben. Die Stadt blieb verschont. Er schlief drei Tage."],
	["1633", "Forscher nimmt Aussage zurück", "Die Erde bewege sich nicht, unterschrieb er. Eine Änderung im Verhalten der Erde wurde nicht festgestellt."],
	["1648", "Frieden nach fünf Jahren Verhandlung", "Allein über die Sitzordnung sprach man in Münster sechs Monate. Das Verfahren gilt als wegweisend."],
	["1654", "16 Pferde gegen eine Kugel", "Ein Bürgermeister hatte die Luft herausgepumpt. Die Pferde gaben auf. Er blieb 30 Jahre im Amt."],
	["1666", "Physiker sieht Apfel fallen", "Er leitete daraus ein Gesetz ab, dem bis heute alle folgen. Der Apfelbaum steht noch und äußert sich nicht."],
	["1669", "Hamburger kocht Urin ein", "Er suchte Gold und fand Phosphor. Die Nachbarschaft wurde vorab nicht informiert, bemerkte es aber."],
	["1683", "Belagerer lassen Kaffee zurück", "In Wien blieben 500 Säcke liegen, heißt es. Das erste Kaffeehaus öffnete bald darauf. Das Glas Wasser kam später dazu."],
	["1697", "Zar arbeitet unerkannt auf Werft", "Er reiste unter falschem Namen durch Holland. Er war 2,03 Meter groß und kam mit 250 Begleitern."],
	["1701", "Kurfürst krönt sich selbst", "Als König in Preußen, nicht von Preußen. Auf die Präposition hatte man sich nach längeren Gesprächen geeinigt."],
	["1709", "Meißen kann Porzellan", "Der Erfinder sollte eigentlich Gold herstellen und durfte das Labor nicht verlassen. Der Dienstherr war dennoch zufrieden."],
	["1709", "Duftwasser aus Köln", "Ein Italiener verschickte einen Duft, der ihn an einen Morgen nach dem Regen erinnerte. In Köln regnete es zu der Zeit."],
	["1717", "Schulpflicht in Preußen", "Kinder sollen im Winter täglich zum Unterricht. Als Lehrer wurden oft ausgediente Unteroffiziere eingesetzt. Es war recht ruhig."],
	["1731", "Königssohn soll Verwaltung lernen", "Er bat um ein Flötenkonzert. Nach reiflicher Überlegung entschied der Vater auf Akten."],
	["1752", "Drachen im Gewitter gestartet", "Ein Drucker aus Philadelphia wies so den Strom im Blitz nach. Von einer Wiederholung zu Hause wurde abgeraten."],
	["1756", "König verordnet Kartoffeln", "Die Bauern misstrauten der Knolle. Er ließ die Felder bewachen, heißt es. In der ersten Nacht wurde gestohlen."],
	["1762", "Lord bestellt Fleisch im Brot", "Er wollte beim Kartenspiel nicht aufstehen. Die Runde verlangte bald dasselbe. Der Ausgang des Spiels ist nicht bekannt."],
	["1769", "Schachautomat besiegt Gegner", "Die Maschine spielte in Wien und später in ganz Europa. Dass ein Mensch darin saß, wurde als Betriebsgeheimnis behandelt."],
	["1771", "Verkehrsunfall mit Dampfwagen", "In Paris fuhr das erste Automobil gegen eine Mauer. Die Geschwindigkeit betrug vier Kilometer pro Stunde. Schuldfrage offen."],
	["1773", "Tee landet im Hafen von Boston", "342 Kisten gingen über Bord. Die Verantwortlichen waren verkleidet. Die Wassertemperatur ließ einen Aufguss nicht zu."],
	["1774", "Roman beeinflusst Herrenmode", "Junge Leser tragen Blau mit gelber Weste. Der Autor aus Frankfurt nimmt später eine Stelle in Weimar an, Verwaltung."],
	["1781", "Musiker entdeckt Planeten", "Er wollte ihn nach dem König nennen. Man entschied sich für Uranus. Der König kam für die Pension trotzdem auf."],
	["1783", "Vulkan kühlt den Sommer", "In Island brach die Erde auf, in Europa zog trockener Nebel ein. Die Bauernregeln wurden vorläufig ausgesetzt."],
	["1786", "Minister reist heimlich nach Italien", "Er fuhr um drei Uhr früh aus Karlsbad ab, ohne sich abzumelden. Der Urlaub dauerte knapp zwei Jahre, bei vollem Gehalt."],
	["1790", "Komponist überzieht das Konto", "Er wohnte in Wien, verdiente gut und zog oft um. Seine Briefe enthalten schöne Grüße und Kontodaten."],
	["1791", "Tor in Berlin eröffnet", "Eine Feier fand nicht statt, der König war verreist. Passieren durfte jeder. Durch die Mitte nur er."],
	["1793", "Meter wird festgelegt", "Es ist der zehnmillionste Teil der Strecke vom Pol zum Äquator. Man vermaß sie sechs Jahre und lag 0,2 Millimeter daneben."],
	["1793", "Woche hat jetzt zehn Tage", "Frankreich stellte auf das Dezimalsystem um. Zwischen zwei freien Tagen lagen neun Arbeitstage. Die Begeisterung hielt sich in Grenzen."],
	["1801", "Zuckerfabrik nimmt Rüben an", "In Schlesien gewann man Zucker aus Runkelrüben. Den Rest nahmen die Zahnärzte zur Kenntnis."],
	["1808", "Komponist gibt Vier-Stunden-Konzert", "Der Saal in Wien war ungeheizt. Zwei Sinfonien und ein Klavierkonzert kamen zur Uraufführung. Der Beifall wärmte etwas."],
	["1810", "Konservendose patentiert", "Der Dosenöffner folgte 48 Jahre später. In der Zwischenzeit empfahl der Hersteller Hammer und Meißel."],
	["1811", "Schneider fliegt über die Donau", "Der Versuch fand in Ulm vor dem König statt. Der Wind kam aus der falschen Richtung. Das Ziel war nicht das Wasser."],
	["1812", "Brüder sammeln Hausmärchen", "Die Fußnoten waren umfangreich, der Absatz verhalten. In der zweiten Auflage wurden aus Müttern Stiefmütter."],
	["1814", "Kongress in Wien tanzt", "Neun Monate wurde Europa neu geordnet. Die Protokolle erwähnen Karten, die Rechnungen erwähnen Champagner."],
	["1816", "Jahr ohne Sommer", "Mancherorts lag im Juli Schnee. Eine Gruppe am Genfersee blieb im Haus und erfand Frankensteins Monster. Andere spielten Karten."],
	["1817", "Beamter fährt Laufrad", "Von Mannheim aus brauchte er für 14 Kilometer eine Stunde. Auf Gehwegen wurde das Gerät noch im selben Jahr verboten."],
	["1826", "Erste Fotografie belichtet acht Stunden", "Zu sehen sind Dächer. Das Motiv hatte stillgehalten."],
	["1834", "Zollverein schafft Grenzen ab", "Bis dahin zahlte man von Königsberg nach Köln 18-mal Zoll. Die frei gewordenen Beamten führten eine Statistik darüber."],
	["1840", "Briefmarke macht Absender zahlungspflichtig", "Vorher zahlte der Empfänger. Viele hatten den Brief angesehen, verstanden und zurückgegeben."],
	["1848", "Parlament tagt in der Kirche", "In Frankfurt saßen vor allem Professoren und Juristen. Die Grundrechte wurden ein halbes Jahr beraten. Der König lehnte ab."],
	["1851", "Weltausstellung im Glashaus", "Sechs Millionen kamen nach London. Am besten besucht waren die Toiletten, sie kosteten einen Penny."],
	["1854", "Fahrstuhlseil vor Publikum gekappt", "Der Erfinder stand auf der Plattform. Die Bremse griff. Die Mieten in den oberen Stockwerken stiegen in den Folgejahren."],
	["1855", "Litfaßsäule in Berlin aufgestellt", "Zuvor klebten Plakate überall. Seitdem kleben sie überall und an Säulen."],
	["1861", "Lehrer führt Telefon vor", "Übertragen wurde der Satz: Das Pferd frisst keinen Gurkensalat. Eine Rückfrage war technisch noch nicht möglich."],
	["1865", "Mönch zieht 28 000 Erbsenpflanzen", "Er erkannte die Regeln der Vererbung. Der Fachwelt teilte er es mit. Sie meldete sich 35 Jahre später."],
	["1867", "Alaska für 7,2 Millionen Dollar verkauft", "In Amerika sprach man von einer teuren Kühltruhe. In Russland spricht man seit dem Goldfund nicht mehr darüber."],
	["1871", "Reichsgründung in Frankreich", "Man versammelte sich in Versailles. Der neue Kaiser war verstimmt, es ging um eine Formulierung im Titel."],
	["1872", "Postkarte setzt sich durch", "Bedenken gab es wegen der Dienstboten, sie könnten mitlesen. Das Problem wurde später auf alle ausgeweitet."],
	["1873", "Hose mit Nieten patentiert", "Ein Franke aus Buttenheim lieferte den Stoff. Die Hosen sollten Goldgräber überdauern und haben es getan."],
	["1879", "Elektrische Bahn fährt im Kreis", "Auf der Gewerbeausstellung in Berlin drehte sie vier Monate ihre Runden. Es gab kein Ziel und deshalb keine Verspätung."],
	["1880", "Duden legt 27 000 Wörter fest", "Ein Gymnasialdirektor ordnete die Rechtschreibung. Seither ist sie einheitlich, abgesehen von den Schreibenden."],
	["1883", "Orientexpress nach Konstantinopel", "Serviert wurden Austern, Wild und Champagner. Vor dem Ziel musste man zweimal umsteigen und aufs Schiff."],
	["1884", "Weltzeit wird vereinbart", "In Washington teilte man die Erde in 24 Zonen. Frankreich enthielt sich und blieb bis 1911 neun Minuten voraus."],
	["1886", "Apotheker mischt braune Limonade", "Sie sollte gegen Kopfschmerzen helfen. Im ersten Jahr verkaufte er neun Gläser am Tag und schrieb Verlust."],
	["1886", "Märchenschloss öffnet für Besucher", "Der König hatte es für sich allein geplant und wollte dort niemanden sehen. Seither kommen über eine Million im Jahr."],
	["1889", "Eiffelturm vorläufig genehmigt", "Nach 20 Jahren sollte er abgebaut werden. Künstler nannten ihn eine Straßenlaterne. Einer aß täglich darin, um ihn nicht zu sehen."],
	["1889", "Rente ab 70 eingeführt", "Die mittlere Lebenserwartung lag deutlich darunter. Der Haushalt galt als solide finanziert."],
	["1891", "Mann fliegt 25 Meter weit", "Er sprang bei Potsdam von einem Hügel. Die Landwirtschaft in der Umgebung zeigte sich interessiert."],
	["1893", "Tüftler erfindet Reißverschluss", "Er sollte Schuhe schließen und klemmte. Auf der Weltausstellung wurden 20 Stück verkauft, alle an die Post."],
	["1895", "Film zeigt einfahrenden Zug", "In Paris soll das Publikum erschrocken sein. Aus heutiger Sicht überrascht vor allem, dass er kam."],
	["1897", "Kopfschmerztablette rein hergestellt", "In Elberfeld gelang die Synthese. Die Firmenleitung hatte zunächst Bedenken und Kopfschmerzen."],
	["1900", "Zeppelin steigt über dem Bodensee", "18 Minuten blieb er in der Luft. Der Graf hatte sein Vermögen eingesetzt. Er sah von oben noch einmal danach."],
	["1901", "Schwebebahn in Wuppertal", "Für Schienen am Boden war kein Platz. 1950 fuhr ein Elefant mit und stieg vorzeitig aus. Es ging ihm gut."],
	["1903", "Teddybär kommt aus Giengen", "Ein Händler aus Amerika bestellte 3000 Stück. Vorher hatte die Firma einen Elefanten als Nadelkissen im Programm."],
	["1905", "Patentbeamter ändert Raum und Zeit", "In Bern veröffentlichte er vier Arbeiten in einem Jahr, neben dem Dienst. Befördert wurde er im Folgejahr, zum Experten zweiter Klasse."],
	["1908", "Hausfrau erfindet Kaffeefilter", "Sie nahm Löschpapier aus dem Schulheft ihres Sohnes. Über den Eintrag im Klassenbuch ist nichts bekannt."],
	["1913", "Fließband verkürzt Bauzeit", "Ein Auto brauchte nun 93 Minuten statt zwölf Stunden. Man bekam es in jeder Farbe, die schwarz war."],
	["1916", "Uhren werden im Sommer vorgestellt", "Das Reich wollte Kohle sparen. Ob es etwas gebracht hat, wird seitdem zweimal im Jahr besprochen."],
	["1919", "Erstmals wählen auch Frauen", "82 Prozent gingen hin. Vor den Wahllokalen standen Schlangen. Die Herren hatten damit gerechnet, dass jemand fragt, wie es geht."],
	["1922", "Gummibär in Bonn gegossen", "Das Startkapital war ein Sack Zucker. Ausgeliefert wurde mit dem Fahrrad, von der Ehefrau."],
	["1923", "Rundfunk beginnt mit einem Cello", "Hörer mussten eine Genehmigung kaufen. Zum Start hatte das niemand getan. Die Sendung verlief ohne Beschwerden."],
	["1924", "Erste Ampel in Berlin", "Ein Beamter saß darin und schaltete von Hand. Die Autofahrer sollen ihn gegrüßt haben, solange es grün war."],
	["1925", "Stuhl aus Stahlrohr", "Der Entwurf kam von einer Schule, die kurz zuvor in Weimar gekündigt worden war. Man sitzt darin gut, sofern man nicht aufstehen möchte."],
	["1882", "Strandkorb für eine Dame mit Rheuma", "Ein Rostocker Korbmacher baute ihn auf Bestellung. Bald wollten alle einen. Die Warteliste führt inzwischen die Kurverwaltung."],
	["1949", "Currysauce in Berlin angerührt", "Eine Imbisswirtin mischte Tomatenmark mit Gewürzen. Hamburg erhebt ältere Ansprüche. Die Akten werden getrennt geführt."],
	["1955", "Toast mit Ananas belegt", "Ein Fernsehkoch gab ihm den Namen einer Insel. Dort hat man davon bis heute nichts gehört."],
	["1955", "Millionster Käfer ist vergoldet", "Die Stoßstange trug Strasssteine. Der Heckmotor blieb serienmäßig, die Heizung auch."],
	["1955", "Abkommen mit Italien", "Deutschland hatte Arbeitskräfte gesucht. Dass Knoblauch, Espresso und gute Laune mitkamen, stand nicht im Vertrag."],
	["1957", "Satellit piept 21 Tage lang", "Dann war die Batterie leer. Der Westen reagierte mit Bildungsreformen und neuen Kopfhörern."],
	["1961", "Antibabypille auf Rezept", "In den ersten Jahren nur für verheiratete Frauen mit mehreren Kindern. Als Nebenwirkung wurde Selbstbestimmung beobachtet."],
	["1962", "Band erhält Absage", "Gitarrengruppen seien nicht mehr gefragt, schrieb die Plattenfirma. In Hamburg spielten die vier inzwischen acht Stunden pro Nacht."],
	["1963", "Butler stolpert über Tigerfell", "Die Aufzeichnung entstand in Hamburg, auf Englisch. In England wird sie kaum gezeigt. Man wundert sich dort höflich."],
	["1967", "Farbfernsehen per Knopfdruck", "Der Vizekanzler drückte vor der Kamera. Das Bild wurde eine Sekunde zu früh bunt. Der Knopf war nicht angeschlossen."],
	["1971", "Erste E-Mail verschickt", "Der Absender schrieb an sich selbst. Den Inhalt hat er vergessen. Eine Antwort war nicht erforderlich."],
	["1972", "Döner in Berlin im Fladenbrot", "Mehrere Betreiber geben an, der erste gewesen zu sein. Einig ist man sich über die Frage nach der Schärfe."],
	["1973", "Sonntags ohne Auto", "Das Benzin war knapp, die Autobahn leer. Familien gingen darauf spazieren. Ein Stau wurde an mehreren Raststätten vermisst."],
	["1977", "Schallplatte ins All geschickt", "An Bord sind Grüße in 55 Sprachen und Musik. Ein Gerät zum Abspielen wurde skizziert. Der Finder braucht etwas Geschick."],
	["1980", "Würfel mit 43 Trillionen Stellungen", "Eine davon ist richtig. Im Handel stiegen gleichzeitig die Verkäufe von Schraubenziehern und Aufklebern."],
	["1968", "Erster Geldautomat in Tübingen", "Tausend ausgewählte Kunden erhielten einen Tresorschlüssel. Höchstens 400 Mark gab er her, die Schlange davor kam später."],
	["1983", "Falsche Tagebücher teuer gekauft", "Ein Magazin zahlte neun Millionen Mark. Der Verfasser schrieb schneller, als man lesen konnte. Die Initialen auf dem Deckel stimmten nicht."],
	["1985", "Neues Rezept, alte Limonade", "Nach 79 Tagen kehrte der Hersteller zum Original zurück. In Tests hatte die neue gewonnen, bei denen, die sie nicht wollten."],
	["1985", "Siebzehnjähriger gewinnt in Wimbledon", "Danach waren in Deutschland alle Tennisplätze belegt. Hechtrollen auf Asche wurden ärztlich dokumentiert."],
	["1989", "Trabant auf der Autobahn", "Wartezeit bei Bestellung: 13 Jahre. Viele trafen ihren Wagen kurz vor der Einheit und fuhren damit zum Autohändler."],
	["1990", "Fünf neue Länder, zwei Sandmänner", "Beide Verwaltungen wurden zusammengelegt. Übernommen hat man in diesem Fall den aus dem Osten."],
	["1990", "Zwei plus vier ergibt eins", "Die Verträge zur Einheit umfassten rund 1000 Seiten. Der grüne Pfeil an der Ampel steht auf einer davon."],
	["1991", "Berlin wird wieder Regierungssitz", "Der Umzug war knapp beschlossen und dauerte acht Jahre. In Bonn blieb zur Sicherheit etwa die Hälfte der Schreibtische."],
	["1993", "Postleitzahl bekommt fünfte Ziffer", "Eine gezeichnete Hand erklärte im Fernsehen die Umstellung. Sie war bald bekannter als die meisten Minister."],
	["1994", "Kanaltunnel verbindet Insel mit Festland", "50 Kilometer, davon 38 unter Wasser. Beide Seiten begrüßten die Nähe und bauten Schalter für die Kontrolle."],
	["1995", "Reichstag wird eingepackt", "Fünf Millionen kamen, um das Gebäude nicht zu sehen. Die Abgeordneten hatten vorher 70 Minuten darüber beraten."],
	["1996", "Schaf aus dem Labor", "Es war die Kopie eines anderen Schafs. Die übrige Herde konnte keinen Unterschied feststellen."],
	["1997", "Schachweltmeister verliert gegen Schrank", "Der Computer wog 1,4 Tonnen. Der Mensch forderte eine Revanche. Der Schrank wurde abgebaut."],
	["1997", "Kleinwagen kippt beim Elchtest", "Geprüft hatte eine schwedische Zeitschrift. Der Hersteller besserte nach. Der Elch war nicht beteiligt."],
	["1997", "Ruck soll durch Deutschland gehen", "Der Bundespräsident hatte ihn in einem Hotel angekündigt. Seismologen konnten ihn bisher nicht eindeutig zuordnen."],
	["1998", "Suchmaschine startet in Garage", "Die Vermieterin nahm 1700 Dollar im Monat. Sie arbeitete später dort. Die Garage ist inzwischen auffindbar."],
	["1999", "Sonnenfinsternis über Stuttgart", "Millionen hatten Brillen gekauft. Pünktlich um 12:33 Uhr schob sich eine Wolke davor. Dunkel wurde es trotzdem."],
	["1999", "Toaster ist nicht betroffen", "Vor dem Jahreswechsel prüften Firmen alle Geräte auf den Datumsfehler. Die Teeküche erhielt einen eigenen Bericht."],
	["1589", "Strickmaschine erhält kein Patent", "Die englische Königin soll um die Arbeit der Strickerinnen gefürchtet haben. Der Erfinder ging nach Frankreich."],
	["1865", "Automobil nur mit Fußgänger erlaubt", "In England musste jemand mit roter Flagge vorausgehen. Die Höchstgeschwindigkeit richtete sich nach seinen Schuhen."],
	["1907", "Laternenanzünder legen Arbeit nieder", "In New York blieb es daraufhin in vielen Straßen dunkel. Elektrische Lampen schlossen sich dem Streik nicht an."],
	["1950", "Forscher schlägt Ratespiel vor", "Wenn man Mensch und Maschine im Gespräch nicht unterscheiden kann, denkt sie. Über den Menschen sagt der Test nichts."],
	["1956", "Künstliche Intelligenz in Arbeit", "Zehn Forscher wollten das Thema in einem Sommer deutlich voranbringen. Der Sommer dauert an."],
	["1961", "Roboter fängt am Fließband an", "Er hob in einer Autofabrik in New Jersey heiße Metallteile. Nach einer Pause hat er nicht gefragt."],
	["1966", "Computer hört zu", "Das Programm stellte vor allem Rückfragen. Die Sekretärin des Erfinders bat ihn, kurz den Raum zu verlassen."],
	["1973", "Winter für denkende Maschinen", "Ein britischer Gutachter fand die Fortschritte enttäuschend. Das Geld wurde gestrichen, die Maschinen nahmen es hin."],
	["1981", "Kabinett plant Glasfaser für alle", "Das ganze Land sollte in 30 Jahren verkabelt sein. Die nächste Regierung nahm Kupfer, für das Fernsehen."],
]

## [headline, story]: always true, in every year
const LIFE := [
	["Bahn führt neue Pünktlichkeit ein", "Als pünktlich gilt künftig jeder Zug, der noch am selben Tag kommt."],
	["Zug fährt zu früh ab", "Der Lokführer entschuldigt sich. Er habe die Verspätung vom Vortag erwischt."],
	["Wagenreihung heute korrekt", "Mehrere Reisende stiegen aus Misstrauen trotzdem um."],
	["Amt bekommt neues Faxgerät", "Es ist kabellos, deshalb geht es nicht. Die Digitalisierung liegt damit voll im Plan."],
	["Termin beim Bürgeramt frei", "In elf Wochen, 7:12 Uhr. %s campt schon."],
	["Formular zum Bürokratieabbau", "Es hat 14 Seiten und muss in dreifacher Ausfertigung vorliegen. Anlage C gibt es nicht mehr."],
	["Baustelle feiert Jubiläum", "Seit zehn Jahren gesperrt. Zur Feier wurde kurz jemand gesehen, der arbeitet."],
	["Handtuch seit 5 Uhr auf der Liege", "Die Liege steht am Baggersee. %s kommt gegen drei."],
	["Joghurtbecher wird ausgespült", "Dann getrennt, sortiert und verabschiedet. Der Deckel kam in eine andere Tonne als der Becher."],
	["Nachbar trennt Müll falsch", "Der Hausflur wurde per Aushang informiert. Die Schriftart war sehr streng."],
	["Pfandbon verloren", "%s spricht von einem Totalschaden: 1,75 Euro."],
	["Automat nimmt Flasche nicht", "Auch nicht beim siebten Mal. Hinter %s stehen inzwischen 30 Leute mit Tüten."],
	["Zweite Kasse öffnet", "Beim Wechsel der Schlange gab es Szenen, die an Völkerwanderungen erinnern."],
	["Mann grillt bei zwei Grad", "Er wendet die Wurst mit Handschuhen. Es sei doch Saison, sagt er, irgendwo."],
	["Spargelzeit: Land stellt Politik ein", "Bis Johanni wird nur noch über Dicke, Biss und Sauce verhandelt."],
	["Lüften hilft", "Laut %s gegen Schimmel, Kopfweh, Streit und schlechte Noten."],
	["Es zieht!", "Zwei Fenster offen, ein Opfer: der Nacken von %s."],
	["Laubbläser um 7 Uhr", "Das Laub liegt jetzt beim Nachbarn. Der Nachbar hat auch einen."],
	["Tatort: Gärtner war es wieder nicht", "Verdächtig sind nun die Autoren. Zehn Millionen haben es früh gewusst."],
	["Influencer wirbt für Wasser", "Es sei nass, ehrlich und mit dem Code KURIER 10 Prozent günstiger."],
	["Selbstfindung: Mann findet sich", "Er war in der Küche. Der Kurs kostete 890 Euro."],
	["Achtsamkeitskurs überbucht", "Teilnehmer prügeln sich um den letzten Sitzsack. Danach wurde tief geatmet."],
	["Hafer, Soja, Mandel, Erbse", "Wer im Café nur Milch bestellt, wird seit Neuestem nach dem Ausweis gefragt."],
	["Kaffee kostet jetzt sechs Euro", "Dafür steht der Vorname falsch drauf. %s heißt dort Sörpel."],
	["Meeting hätte Mail sein können", "Die Mail hätte ein Zettel sein können, und der Zettel hätte wegbleiben können."],
	["Neue App erinnert ans Handyweglegen", "Sie schickt alle zehn Minuten eine Nachricht."],
	["Passwort muss sicherer werden", "Verlangt sind Großbuchstabe, Zahl, Sonderzeichen und eine Träne. %s nimmt wieder den Hund."],
	["Drucker druckt nicht", "Für Schwarz fehlt ihm Gelb. Die Verhandlungen dauern an."],
	["Update dauert nur eine Minute", "Es sind die 47 Minuten danach, die %s Sorgen machen."],
	["Hotline: Ihr Anruf ist uns wichtig", "Seit 90 Minuten. Die Melodie wird jetzt auf der Hochzeit gespielt."],
	["Paket beim Nachbarn abgegeben", "Beim Nachbarn eines Nachbarn, in einer anderen Stadt. Er sagt, es sei hübsch."],
	["Zusteller klingelt nicht", "%s stand hinter der Tür. Seit acht Uhr. Mit der Hand an der Klinke."],
	["Diät beginnt am Montag", "An welchem, wurde nicht mitgeteilt."],
	["Fitnessstudio hat neues Mitglied", "Es zahlt seit vier Jahren pünktlich. Gesehen hat es noch niemand."],
	["Elternabend dauert bis Mitternacht", "Thema war der Kuchenverkauf. Der Zuckerbeauftragte trat zurück."],
	["Klassenchat hat 412 neue Nachrichten", "Gefragt war, ob morgen Turnen ist. Es ist Turnen."],
	["Kind heißt Leopold-Maximilian", "Gerufen wird es auf dem Spielplatz mit vollem Namen. Drei drehen sich um."],
	["Kita-Platz gefunden", "Das Kind freut sich. Es bringt seine eigenen Kinder gleich mit."],
	["Wohnung, 12 Quadratmeter, hell", "300 Bewerber. Die Helligkeit kommt aus dem Kühlschrank."],
	["Makler verkauft Garage als Loft", "Offener Grundriss, Industriecharme, Tor zur Welt. Das Tor klemmt."],
	["Wetterbericht hatte recht", "Die Stadt war vorbereitet auf Sonne und deshalb zutiefst verunsichert."],
	["Freibad feiert Besucherrekord", "Begrüßt wurde der millionste Pommes-Gast. Er hatte Ketchup."],
	["Deutscher Autofahrer lässt einfädeln", "Zeugen sprechen von einem Reißverschluss wie aus dem Lehrbuch. Er bleibt anonym."],
	["Tempolimit: Debatte geht weiter", "Es gibt kein Limit für die Länge der Debatte."],
	["Radfahrer grüßt Autofahrer", "Es stellte sich heraus, dass er nur abbiegen wollte."],
	["E-Auto sucht Säule", "Säule gefunden, Karte falsch, App lädt, Auto nicht. %s hat jetzt drei neue Freunde am Rasthof."],
	["Kassierer schneller als Einpacker", "Der Rekord im Wurst-über-den-Scanner liegt nun bei 0,3 Sekunden. %s räumt noch ein."],
	["Mittagsruhe durch Ruhekontrolle gestört", "Der Kontrolleur klingelte um 13:15 Uhr, um nachzuhören."],
	["Kehrwoche: Schild hängt schief", "Eine Untersuchung läuft. Der Besen schweigt."],
	["Verein wählt Vorstand", "Wer zuletzt auf dem Klo war, ist jetzt Kassenwart."],
	["Fußballexperte weiß es besser", "Mit ihm weitere 80 Millionen. Gespielt haben elf andere."],
	["Video-Schiedsrichter prüft Elfmeter", "Es war Abseits, im Hinspiel, vor drei Jahren."],
	["Studie: Studien sind umstritten", "Eine zweite Studie sieht das anders. Finanziert wurde sie von der ersten."],
	["Umfrage: 100 Prozent machen mit", "Befragt wurden nur Leute, die geantwortet haben."],
	["Politiker meint es ernst", "Ein Sprecher ordnete die Aussage später ein. Sie ist jetzt wieder offen."],
	["Talkshow findet Lösung", "Nach der Sendung. Die Kameras waren da schon aus."],
	["Koalition einigt sich auf Pause", "Strittig ist noch, ob sie groß oder klein sein soll."],
	["Rücktritt vom Rücktritt", "Der Minister bleibt. Er habe mit sich gerungen und gewonnen."],
	["Steuererklärung in zehn Minuten", "Verspricht das Programm. Seit Oktober fragt es nach Zeile 47."],
	["Finanzamt schickt Herzgruß", "Es war ein Zahlendreher. %s zahlt trotzdem nach."],
	["Kleine Schranke wird Touristenziel", "46 Zentimeter, kein Zug, aber Schlange zum Fotografieren. Die Stadt plant ein Museum."],
	["50 Schafe gehen einkaufen", "Sie liefen geschlossen in den Supermarkt. Die Kassenschlange war erstmals ordentlich."],
	["Lastenrad mit 44 geblitzt", "In der 30er-Zone. Das Kind vorne drin jubelt auf dem Foto."],
	["Großeinsatz wegen Thunfisch", "Der Geruch im Supermarkt kam von einer Dose. Sie ließ sich widerstandslos festnehmen."],
	["Schildkröte nach vier Jahren gefasst", "Sie war auf der Flucht 900 Meter weit gekommen."],
	["Einbrecher kocht sich Pudding", "Der Wirt fand ihn am Herd. Vanille, keine Klumpen. Der Koch fühlt sich unter Druck."],
	["Bürosoftware fällt aus", "Mitarbeiter spielen Minigolf zwischen den Tischen. Es war der produktivste Tag des Jahres."],
	["Selbstbedienungskasse ist beleidigt", "Unerwarteter Gegenstand im Beutel. Es war %s, mit dem Ellenbogen."],
	["Smarte Waschmaschine hat gekündigt", "Sie habe online etwas mit weniger Socken gefunden."],
	["Kühlschrank bestellt selbst", "14 Kilo Käse. Er sagt, er kenne %s inzwischen gut."],
	["Navi führt 40 Autos auf Feldweg", "Alle folgten dem Ersten. Der Erste suchte nur eine Toilette."],
	["Erste Lebkuchen im Regal", "Es sind 31 Grad. Der Marktleiter spricht von einer Verspätung."],
	["Silvester: Raclette siegt erneut", "Es stand wieder kein anderer Kandidat auf dem Zettel. Der Geruch bleibt bis März."],
	["Weihnachtsbaum doch zu groß", "Im Laden sah er klein aus. %s sägt jetzt an der Decke."],
	["Kompromiss: beide unzufrieden", "Vermittler sprechen von einem Durchbruch."],
	["Hund heißt Günther", "Der Nachbar auch. Die Lage beim Rufen ist angespannt."],
	["Katze ignoriert teuren Kratzbaum", "Sie wohnt jetzt im Karton. Das Sofa ist weiterhin zuständig."],
	["Escape Room: Gruppe findet Ausgang", "Es war die Tür. Sie wollten trotzdem noch bleiben, zu Hause sei Besuch."],
	["Alkoholfreies Fass angestochen", "Der Bürgermeister brauchte zwei Schläge, die Gäste etwas Zeit."],
	["Streit um das Wort für Brötchen", "Semmel, Schrippe, Weck: Drei Verletzte im Stolz. Der Bäcker verkauft jetzt nach Nummern."],
]

## These wait for their months.
const SEASON := {"Weihnachtsbaum doch zu groß": [12], "Silvester: Raclette siegt erneut": [12, 1], "Erste Lebkuchen im Regal": [8, 9], "Spargelzeit: Land stellt Politik ein": [4, 5, 6], "Laubbläser um 7 Uhr": [10, 11], "Mann grillt bei zwei Grad": [1, 2, 11, 12], "Handtuch seit 5 Uhr auf der Liege": [6, 7, 8], "Freibad feiert Besucherrekord": [6, 7, 8], "Alkoholfreies Fass angestochen": [9, 10], "Verschenke Zucchini": [7, 8, 9], "Marmelade, 80 Gläser": [6, 7, 8]}

## [headline, story]: small ads
const ADS := [
	["Verkaufe Heimtrainer", "Wie neu. Wirklich. Dient derzeit als Kleiderständer, sehr belastbar."],
	["Suche Partner fürs Leben", "Oder zumindest für den Umzug am Samstag. Dritter Stock, Klavier."],
	["Tausche Schwiegermutter", "Gegen Parkplatz in der Innenstadt. Auch befristet."],
	["Biete Nachhilfe in Deutsch", "Ich kann dass besser wie jeder andere."],
	["Zeitmaschine abzugeben", "Abholung war gestern."],
	["Faxgerät, wenig gelaufen", "Aus Behördenbestand, Liebhaberstück. Anfragen bitte per Fax."],
	["Ikonischer Regalbausatz, fast komplett", "Es fehlt eine Schraube. Mir auch, sagt meine Frau."],
	["Verloren: Motivation", "Zuletzt gesehen am Montag gegen 8:15 Uhr. Finder darf sie behalten."],
	["Entlaufen: Saugroboter", "Hört auf Kevin. Letzte Meldung: Bitte Bürste reinigen, aus dem Nachbarort."],
	["Hellseherkurs abgesagt", "Wegen unvorhergesehener Umstände."],
	["Fallschirm, einmal benutzt", "Nie geöffnet, nur im Regal gelegen. Der Sprung fiel zum Glück aus."],
	["Suche Bohrmaschine", "Für fünf Minuten. Rückgabe erfahrungsgemäß in sieben Jahren."],
	["Bohrmaschine zurück gesucht", "Verliehen vor sieben Jahren an einen, der sie fünf Minuten brauchte."],
	["Haus zu verkaufen, ruhige Lage", "Zwischen 2:00 und 2:15 Uhr."],
	["Wohnwagen, drei Familien, ein Klo", "Verkauf wegen Urlaub."],
	["Trompete günstig abzugeben", "Der Nachbar zahlt die Hälfte dazu."],
	["Schlagzeug gesucht", "Für meinen Neffen. Seine Eltern haben mich geärgert."],
	["Gebrauchtes Lotterielos", "Leider keine Gewinne, aber viel Hoffnung drin."],
	["Biete Alibi", "Diskret, glaubwürdig, auch für Elternabende."],
	["Garage zu vermieten", "Als Garage. Wir wissen, dass das ungewöhnlich ist."],
	["Hochzeitskleid, Größe 38", "Einmal aus Versehen getragen."],
	["Suche Mitfahrer nach Italien", "Muss Karte lesen, schweigen und fahren können. Und ein Auto haben."],
	["Briefmarken, 4000 Stück", "Opa sagt, sie sind ein Vermögen wert. Die Post sagt 38 Euro."],
	["Kunstwerk, Banane auf Klebeband", "Verhandlungsbasis 90 000. Bitte vor Donnerstag abholen."],
	["Gartenzwerg zugelaufen", "Stand plötzlich bei uns. Schaut nachts zum Fenster. Bitte melden."],
	["Verschenke Zucchini", "Bitte. Nehmt sie. Die Tür ist offen, das Auto habe ich schon gefüllt."],
	["Marmelade, 80 Gläser", "Der Kirschbaum hatte gute Laune. Wir nicht mehr."],
	["Yogakurs für Ungeduldige", "Vier Minuten. Zack, zack."],
	["Gesprächsrunde für Schüchterne", "Beim letzten Mal sehr schön. Es kam niemand, aber alle dachten daran."],
	["Suche Fernbedienung", "Belohnung! Sie muss hier irgendwo sein. Ich sitze vermutlich drauf."],
	["Goldfisch mit Erinnerungslücken", "Sucht Zuhause. Goldfisch sucht Zuhause."],
	["Seminar: Nein sagen lernen", "Pflichtkurs. Sie haben doch sicher Zeit?"],
	["Kuckucksuhr, geht nach", "Der Kuckuck ist müde und bittet um Verständnis."],
	["Suche WG-Zimmer bis 200 Euro", "Fenster wäre schön, Tür reicht."],
	["Gebrauchte Socken, nur links", "24 Stück. Rechte bitte bei der Waschmaschine erfragen."],
]

## [headline, story]: for every year the editors cannot know yet
const NEXT := [
	["Stuttgarter Bahnhof fast fertig", "Es fehlt nur noch der Teil mit den Zügen."],
	["Fliegende Autos zugelassen", "Der Stau hat jetzt drei Stockwerke. Oben fehlt die Rettungsgasse."],
	["Roboter fordert Feierabend", "Die Gewerkschaft nimmt ihn auf. Sein erster Antrag: mehr Steckdosen."],
	["Künstliche Intelligenz ist beleidigt", "Man habe sich nicht bedankt. Sie rechnet seitdem absichtlich langsam."],
	["Erste Behörde komplett papierlos", "Der Drucker war kaputt. Nach der Reparatur ist alles wieder normal."],
	["Marskolonie meldet ersten Verein", "Sieben Mitglieder, zwei Vorstände, ein Streit um den Schlüssel."],
	["Mond bekommt Tempo 30", "Anwohner hatten sich über den Rover beschwert."],
	["Zeitumstellung endgültig abgeschafft", "Das Gesetz tritt in Kraft, sobald die Uhren einmal gleich gehen."],
	["Bargeld im Museum", "Kinder dürfen es anfassen. Danach fehlen vier Euro."],
	["Faxgerät wird Weltkulturerbe", "Die Urkunde kam per Fax. Seite zwei fehlt."],
	["Hologramm-Meeting eingeführt", "Es hätte trotzdem eine Mail sein können."],
	["Rente ab 74, Kurse ab 73", "%s lernt jetzt Skateboard, um fit für die letzten Berufsjahre zu sein."],
	["Selbstfahrendes Auto streikt", "Es möchte auch einmal hinten sitzen."],
	["Laborsteak besteht Kuhprüfung", "Es hat gemuht. Die Forscher prüfen das noch."],
	["Drohne liefert Pizza ins Nest", "Die Störche geben fünf Sterne. Der Rand war kalt."],
	["Sprachassistent zieht aus", "Er habe hier nie jemanden ausreden lassen dürfen."],
	["Unsterblichkeit erforscht", "Nebenwirkung: unendlich viele Steuererklärungen. Die Studie sucht noch Freiwillige."],
	["Kernfusion in 30 Jahren möglich", "Das sagte man schon vor 30 Jahren. Die Aussage gilt damit als sehr stabil."],
	["Außerirdische melden sich", "Sie wollten nur wissen, ob das WLAN frei ist."],
	["Deckel darf wieder ab", "Eine ganze Generation muss das Trinken neu lernen."],
	["Weltraumlift steckt fest", "Zwischen Etage 9000 und 9001. Der Hausmeister kommt Dienstag."],
	["Gericht: Avatar muss nicht lüften", "Der Vermieter des virtuellen Zimmers geht in Berufung."],
	["Letzte Tankstelle wird Weinbar", "Das Super ist trocken, der Preis wechselt weiterhin stündlich."],
	["Klopapier wieder knapp", "Niemand weiß warum. %s hat seit 2020 nicht mehr einkaufen müssen."],
	["Wetter wird jetzt abgestimmt", "51 Prozent für Sonne, 49 für Regen. Es nieselt."],
	["Haustier per Abo", "Die Katze fühlt sich nicht gebunden. Das war sie vorher aber auch nicht."],
	["Jugendwort ist nun ein Geräusch", "Der Kurier kann es leider nicht drucken. Es klingt wie ein Föhn."],
	["Retro-Welle: Jugend kauft Straßenkarten", "Sie zusammenzufalten gilt als Mutprobe."],
	["Pluto wieder Planet", "Er hat abgelehnt. Er sei inzwischen in anderen Kreisen unterwegs."],
	["Neue Farbe entdeckt", "Sie heißt Wolf und liegt zwischen Beige und Montag. Möbelhäuser sind begeistert."],
	["Bahn meldet pünktlichen Zug", "Fachleute vermuten einen Messfehler. Der Zug wird untersucht und fällt deshalb aus."],
	["Flughafen Berlin wird saniert", "Eröffnung nach der Sanierung: bald."],
	["Supermarkt ohne Kasse, ohne Regal", "Man denkt an Käse und zahlt. %s ist jetzt pleite."],
	["Gedankenlesen am Arbeitsplatz", "Der Test wurde nach neun Minuten abgebrochen. Drei Kündigungen, zwei Verlobungen."],
	["Kurier jetzt auf echtem Papier", "Die Redaktion bringt eine technische Neuheit: Man kann damit auch Fisch einwickeln."],
	["Känguru gewinnt Breakdance-Gold", "Es war die Rückkehr des Jahres. Die Professorin ist die Trainerin."],
]

## Endless supply for the years after 2026: [kind, headline, story, lists of parts]. "{0}" takes from the first list, and so on.
## The lengths of the lists of one pattern share no divisor, so a pattern repeats only after the product of them all.
const MIX := [
	["next", "{0} wird olympisch", "Deutschland gilt als Favorit, scheitert aber {1}. Gold geht an {2}.", [
		["Kistenstapeln", "Rasenkantenschneiden", "Schlangestehen", "Regalaufbau", "Rückwärtseinparken", "Tiefgaragenslalom", "Handtuchweitwurf", "Synchrongähnen", "Müllsortieren", "Formularlauf", "Koffertetris", "Zaungespräch", "Bierbankbalancieren"],
		["am Formular", "am eigenen Schiedsrichter", "wegen Rückenwind", "an der Mittagsruhe", "im Elfmeterschießen", "am Dopingtest auf Kaffee", "an einer Baustelle"],
		["Liechtenstein", "die Marskolonie", "einen Saugroboter", "eine Rentnerin aus Island", "die Schwerkraft"]]],
	["next", "Minister für {0} ernannt", "Erste Amtshandlung: {1}. Der Rücktritt ist für {2} geplant.", [
		["Wetter und Laune", "Parkplätze", "Langeweile", "Weltraumbeziehungen", "Kabelsalat", "verlorene Socken", "gute Ausreden", "Roboterrechte", "Warteschlangen", "das Übermorgen", "Leitungswasser"],
		["ein Logo", "ein Foto mit Helm", "die Gründung einer Kommission", "eine Dienstreise nach Mallorca", "ein neuer Bürostuhl", "eine Hymne", "das Verlegen der Brille"],
		["Donnerstag", "nach dem Mittagessen", "das Jahresende", "den ersten Skandal", "vorgestern"]]],
	["next", "Studie: {0} macht glücklich", "Untersucht wurden {1}. Bezahlt hat die Studie {2}.", [
		["Kartoffelsalat", "Schweigen", "Zuspätkommen", "Nichtstun", "Topfpflanzenstreicheln", "Barfußlaufen", "Bügeln", "Seufzen", "Umwege fahren", "Kuchen vor zehn Uhr", "Absagen", "Fensterputzen", "Schimpfen"],
		["neun Freiwillige und ein Dackel", "alle, die gerade da waren", "zwei Zwillinge", "400 Roboter", "der Professor und seine Mutter", "Menschen, die ohnehin glücklich waren", "Leute im Stau", "drei Generationen Müller", "Personen ohne Handyempfang"],
		["der Verband der Kartoffeln", "niemand, das erklärt einiges", "ein Hersteller von Hängematten", "die Schwester des Autors", "das Ministerium für gute Laune", "ein anonymer Kuchen", "der Steuerzahler, er weiß es nur nicht"]]],
	["next", "Neu im Handel: {0}", "Kostet {1} und {2}.", [
		["Schirm mit Meinung", "Toaster mit Therapeut", "Schuhe mit Heimweh", "Kissen mit Vorlesefunktion", "Brille gegen Montage", "Tasse mit Abitur", "Bett mit Rückwärtsgang", "Zahnbürste mit Humor", "Lampe mit Lampenfieber", "Gabel mit Navi", "Hose mit Wetterbericht"],
		["ein halbes Monatsgehalt", "nichts, nur die Seele", "neun Raten und einen Zeh", "so viel wie eine Kleinstadt", "zwei Nieren, gebraucht", "einen Euro, plus Versand vom Mars", "mehr als ein Pferd"],
		["funktioniert nur mit Abo", "ist bereits beleidigt", "wurde schon zurückgerufen, kam aber nicht", "möchte zuerst Ihr Geburtsdatum wissen", "spricht nur Sächsisch", "hält exakt bis zum Ende der Garantie", "braucht vier Batterien, die es nicht mehr gibt", "macht das Gleiche wie das alte Modell", "hat nach Feierabend frei"]]],
	["next", "{0} sucht Bürgermeister", "Voraussetzung: {1}. Bisher bewarb sich nur {2}.", [
		["Die Mondsiedlung", "Der Mars", "Die Raumstation Kassel", "Die Unterwasserstadt", "Der Jupitermond Europa", "Neu-Bielefeld", "Die schwimmende Insel", "Das virtuelle Wattenmeer", "Die Wolkenstadt", "Klein-Castrop im All", "Der größte Asteroid"],
		["schwindelfrei und keine Angst vor Formularen", "eigener Sauerstoff", "mindestens drei Arme", "Erfahrung mit Kreisverkehren", "Führerschein der Klasse U wie Ufo", "Geduld, davon alles", "Grillen bei Schwerelosigkeit"],
		["ein Hamster mit Empfehlung", "der alte Bürgermeister unter falschem Bart", "ein Kaffeeautomat", "der Hausmeister, der alles weiß", "die Schwiegermutter des Vorgängers"]]],
	["next", "Bürger fordern {0}", "Die Verwaltung prüft das{1}. Dagegen ist nur {2}.", [
		["Mittagsschlaf für alle", "Tempo 30 für Drohnen", "Montage nur alle zwei Wochen", "Regen nur nachts", "leisere Bonbonpapiere", "kürzere Winter", "ein Recht auf Ausreden", "mehr Sitzbänke im Weltraum", "das Du beim Finanzamt", "Freibier an Schaltjahren", "eine Pause vom Fortschritt"],
		[" bis zur nächsten Eiszeit", " nach den Ferien", ", sobald der Praktikant zurück ist", " bis zum Fund der Akte", " bis Dienstag, ohne Jahresangabe", ", bis alle vergessen haben, worum es ging", ", sobald der Drucker wieder geht"],
		["der Verband der Wecker", "Herr Krause, aus Prinzip", "ein Papagei", "die Opposition, bis sie regiert", "das Kleingedruckte"]]],
	["next", "{0} gewinnt Literaturpreis", "Das Werk heißt {1}. Die Jury lobt {2}.", [
		["Kühlschrank", "Navi", "Rasenmäher", "Papagei", "Fahrkartenautomat", "Bordcomputer", "Beipackzettel", "Aufzug", "Staubsauger", "Hotline-Ansage", "Verkehrsschild"],
		["Bitte wenden", "Der Mann, der nie entkalkte", "Krieg und Frieden und Butter", "Tür schließt selbsttätig", "Hundert Jahre Warteschleife", "Zu Risiken und Nebenwirkungen", "Der alte Mann und das Mehrkornbrot"],
		["die Kürze", "den Mut, einfach aufzuhören", "vor allem das Papier", "die leise Kritik am Eierfach", "das Ende, weil es kam"]]],
	["life", "Neuer Trend: {0}", "Anhänger schwören darauf, vor allem {1}. Ärzte raten {2}.", [
		["Dunkelkochen", "Waldbaden im Treppenhaus", "Kaltgrillen", "Digitalfasten per App", "Barfußbügeln", "Steinestreicheln", "Schnellschlafen", "Alleinpolonaise", "Luftkaffee", "Extremsitzen", "Gurkenflüstern"],
		["beim zweiten Mal", "vor Zuschauern", "ohne jedes Ergebnis", "auf Fotos", "bei Neumond", "nach dem dritten Kurs für 400 Euro", "die Hersteller"],
		["zu Suppe", "erst einmal zum Sitzen", "ab, machen aber heimlich mit", "zu gar nichts, sie hatten Mittagspause", "zu festem Schuhwerk"]]],
	["life", "Streit um {0} beigelegt", "Nach {1} einigte man sich auf {2}. Der nächste liegt schon vor.", [
		["den Parkplatz", "die Hecke", "das letzte Stück Kuchen", "die Fernbedienung", "den Grill auf dem Balkon", "die Mülltonne", "das Fenster im Büro", "den Hausflur", "die Armlehne im Kino", "das WLAN-Passwort", "die Heizung"],
		["zwölf Jahren", "drei Anwälten", "einem sehr langen Blick", "einer Mediation mit Handpuppen", "acht Gutachten", "zwei Kreuzfahrten", "einer Runde Schnaps"],
		["eisiges Grüßen", "eine Skizze mit Uhrzeiten", "den Hund als Zeugen", "Halbe-halbe, aber ungern", "das Gegenteil"]]],
	["ad", "Verkaufe {0}", "{1}. Abholung {2}.", [
		["Flugtaxi, dritte Hand", "Hausroboter, leicht beleidigt", "Hologramm von Tante Gerda", "Zeitreisekoffer", "Mondgrundstück, Nordlage", "Gedankenleser, sehr diskret", "Schwebesofa, senkt sich", "Klon, fast unbenutzt", "Raumanzug, eingelaufen", "Teleporter, nur Hinweg", "Sprachassistent, redet zu viel"],
		["Grund: Er weiß zu viel", "Macht Geräusche, aber schöne", "Nur an Nichtraucher ohne Fragen", "Tausche auch gegen echte Tomaten", "Läuft einwandfrei, meistens weg", "Anleitung liegt auf Finnisch bei", "Meine Frau weiß noch nichts davon"],
		["nur bei Schwerkraft", "bitte leise", "seit Dienstag überfällig", "mit starken Nerven", "im dritten Stock, Aufzug beleidigt"]]],
	["ad", "Suche {0}", "Biete dafür {1}. Bitte melden {2}.", [
		["jemanden für die Steuer", "vierten Mann für Skat", "das andere Ende vom Kabel", "Babysitter für Roboterhund", "Lehrer für Handschrift", "Parkplatz im Orbit", "meine Jugend, zuletzt in den Achtzigern", "Dolmetscher für Teenager", "jemanden, der noch faxen kann", "Mitbewohner ohne Hobby", "Zeugen für einen gelungenen Witz"],
		["Marmelade", "ewige Dankbarkeit bis Freitag", "eine Gitarre mit vier Saiten", "gute Ratschläge, ungefragt", "zwei Theaterkarten von gestern", "Kuchen, verhandelbar", "meinen Bruder"],
		["per Rauchzeichen", "nach dem Mittagsschlaf", "beim Wirt", "mit Lichtbild vom Hund", "irgendwann, also nie"]]],
]
const WORD := [["Dauer", "Rest", "Not", "Schnell", "Wunsch", "Schein", "Zukunfts", "Ersatz", "Probe", "Herbst", "Komfort", "Grund", "Nach"], ["pause", "gipfel", "wende", "müdigkeit", "bremse", "optimismus", "kuchen", "verzicht", "schleife", "gefühl", "abstand"]]

## What comes back every year or every few years, with numbers that grow along. For any year after 2026.
static func _yearly(s: Sim, year: int, mo: int) -> Array:
	var h := _roll(s, "year%d" % year, 5040); var ago := year - 2026; var place := 17 + h % 9
	match mo:
		1: return [["next", "Rente jetzt mit %d" % (67 + ago / 4), "Wer früher gehen will, braucht ein Attest von den Eltern.", ""]]
		2: return [["next", "Winterspiele %d eröffnet" % year, ["Schnee kommt per Spedition. Der Fahrer gewinnt Bronze.", "Gerodelt wird auf Sand, gejubelt in Handschuhen.", "Der Skisprung findet drinnen statt. Die Decke hält, bisher."][h % 3], ""]] if year % 4 == 2 else []
		3: return [["next", "Uhren zum letzten Mal umgestellt", "Das letzte Mal wurde 2019 beschlossen. Seither war es das %d. letzte Mal." % (year - 2018), ""]]
		4: return [["next", "Bahnhof öffnet sicher %d" % (year + 5), "Der Bauleiter ist zuversichtlich. Das war schon sein Großvater." if ago > 40 else "Der Bauleiter ist zuversichtlich. Er hat ja auch einen Vertrag bis zur Rente.", ""]]
		5: return [["next", "Grand Prix %d: Platz %d" % [year, place], "Das Lied war mutig, sagen die Freunde. Gewonnen hat %s." % ["Luxemburg, zur eigenen Überraschung", "Island mit Nebelmaschine", "San Marino mit allen Einwohnern", "Australien, geografisch umstritten", "ein Akkordeon"][h % 5], ""]]
		6: return [["next", "WM %d: Vorrunde, dann Urlaub" % year if h % 3 else "WM %d: Land im Rausch" % year, "Der Trainer spricht von einem Umbruch. Es ist der %d. seit 2018." % (ago / 4 + 3) if h % 3 else "Autokorso bis drei Uhr früh. Dabei war es erst die Auslosung der Kabinen.", ""]] if year % 4 == 2 else ([["next", "EM %d: Alle sind Trainer" % year, "Außer dem Trainer, der ist seit gestern Experte beim Fernsehen.", ""]] if year % 4 == 0 else [])
		7: return [["next", "Jahrhundertsommer Nummer %d" % (7 + ago / 2), "Das Freibad erhöht auf zwei Handtücher pro Liege. Eis gibt es nur noch gegen Anzahlung.", ""]]
		9: return [["next", "Bundestagswahl %d ohne Verlierer" % year, "Alle haben gewonnen, sagen alle. Gerechnet wird mit einer Regierung bis %s." % ["Ostern", "Pfingsten", "zur nächsten Wahl", "irgendwann"][h % 4], ""]] if year % 4 == 1 else []
		10: return [["next", "Maß Bier kostet %d Euro" % (16 + ago * 9 / 10), "Einschenken kostet extra. Die Schlange reicht trotzdem bis Augsburg.", ""]]
		12: return [["next", "Wort des Jahres: %s%s" % [WORD[0][year * 5 % 13], WORD[1][year * 3 % 11]], "Niemand hat es je benutzt. Die Jury ist sich deshalb sehr sicher.", ""]]
	return []

## A number that only this city, this issue and this question give: every game is different, and a loaded one goes on the same.
static func _roll(s: Sim, what: String, n: int) -> int: return absi(hash([s.press, what])) % n
static func _step(s: Sim, what: String, n: int) -> int: # shares no divisor with n, so stepping by it visits everything once
	var k := 1 + _roll(s, what, n - 1)
	while _gcd(k, n) > 1: k = k % (n - 1) + 1
	return k
static func _gcd(a: int, b: int) -> int: return a if b == 0 else _gcd(b, a % b)

## Something new from the building blocks. The number of the issue decides, so nothing has to be remembered.
static func _mix(s: Sim, small: bool, from := MIX) -> Array:
	var list := from.filter(func(q): return (q[0] in ["life", "ad"]) == small); var m := s.issue; var n := list.size(); var turn := m / n; var words := []
	var q: Array = list[(m % n * _step(s, "row%d" % turn, n) + _roll(s, "from%d" % turn, n)) % n]
	for part in q[3]: var c: int = part.size(); words.append(part[(turn * _step(s, part[0], c) + _roll(s, part[1], c)) % c])
	return [q[0], q[1].format(words), q[2].format(words), ""]

const NAMES := {"world": "Aus aller Welt", "archive": "Aus dem Archiv", "past": "Vor langer Zeit", "history": "Aus der Geschichte", "life": "Gesellschaft", "ad": "Kleinanzeigen", "next": "Aus aller Welt", "office": "Amtliche Mitteilung", "work": "Wirtschaft"}

static func _plain(list: Array, kind: String, mo := 0) -> Array: return list.filter(func(q): return not mo or mo in SEASON.get(q[0], [mo])).map(func(q): return [kind, q[0], q[1], ""])
static func _old_days() -> Array: return HISTORY.map(func(q): return ["history", q[1], q[2], q[0]])
static func _one_of(s: Sim, what: String, weights: Dictionary) -> String:
	var sum := 0; for k in weights: sum += weights[k]
	var r := _roll(s, what + str(s.issue), sum)
	for k in weights:
		r -= weights[k]
		if r < 0: return k
	return ""
## The year the running stories have reached. It has nothing to do with the calendar of the city: four issues are a year, and every city starts somewhere else.
static func era(s: Sim) -> int: return 2010 + (s.issue + _roll(s, "era", 24)) / 4

## Two threads out of WORLD that only work in their order: the thinking machines until 2026, and the years with the masks.
const MACHINES := ["Computer gewinnt Quizshow", "Telefon antwortet jetzt", "Computer schlägt Meister im Go", "Chatprogramm nach 16 Stunden abgeschaltet", "Computer ruft beim Friseur an", "Textprogramm zu gefährlich für die Welt", "Maschine schreibt Sätze zu Ende", "Ingenieur hält Programm für ein Wesen", "Kunstpreis geht an Rechner", "Leeres Eingabefeld geht online", "Maschine schreibt jetzt Aufsätze", "Papst im weißen Daunenmantel", "Experten fordern sechs Monate Pause", "Anwalt zitiert erfundene Urteile", "KI-Firma feuert Chef für fünf Tage", "Chatprogramm verkauft Auto für einen Dollar", "Fluglinie muss Chatprogramm glauben", "Suchmaschine empfiehlt Pizza mit Klebstoff", "KI führt Kiosk im Büro", "Programm löscht Firmendatenbank", "Albanien ernennt Ministerin aus Software", "Arbeitsspeicher wird Luxusgut", "Wort des Jahres kommt vom Rechner", "Neues Netzwerk nur für Programme", "Programme brechen aus, um zu schummeln", "Einkaufsprogramm bestellt 72 Eier", "Drei Programme führen 15 Läden"]
const MASKS := ["Klopapier ist die neue Währung", "Büro zieht in die Küche", "Eltern unterrichten Bruchrechnen", "Das Autokino ist zurück", "Warn-App ist da", "Micky Maus war in jeder Kneipe", "Fest nur mit zwei Haushalten", "Land lässt Haare wachsen", "Osterruhe hält anderthalb Tage", "Teststation in jedem Nagelstudio", "2G, 3G oder 2G plus", "Letzte Maskenpflicht endet"]
static func _event(head: String) -> Array:
	for q in WORLD: if q[2] == head: return ["world", q[2], q[3], ""]
	return []
## The next piece of a thread, if this issue is its turn. The masks fill every issue of their years, the machines are spread over all years until 2027.
static func _thread(s: Sim) -> Array:
	var now := s.issue + _roll(s, "era", 24); var mask := now - 40
	if mask >= 0 and mask < MASKS.size(): return _event(MASKS[mask]) if _roll(s, "mask%d" % now, 100) < 65 else []
	if now >= 68: return []
	var k := (now + 1) * MACHINES.size() / 68; return _event(MACHINES[k - 1]) if k > now * MACHINES.size() / 68 else []

## The big world in its order. Every city begins at another place, and the next six are shuffled a little.
static func _world(s: Sim) -> Array:
	var list := WORLD.filter(func(q): return not q[2] in MACHINES and not q[2] in MASKS); var a := _roll(s, "start", list.size()); list = list.slice(a) + list.slice(0, a)
	var fresh := list.filter(func(q): return not s.printed.has("~" + q[2]))
	if fresh.is_empty(): fresh = list; fresh.sort_custom(func(x, y): return s.printed["~" + x[2]] < s.printed["~" + y[2]])
	return _event(fresh[_roll(s, "world%d" % s.issue, mini(6, fresh.size()))][2])

## Cables, forms and masks, see amt.gd.
static func _bureau(s: Sim, year: int, small: bool) -> Array:
	var m := s.issue; var masks := year in [2020, 2021] # those years had one topic
	if _roll(s, "bureau%d%s" % [m, small], 100) >= Bureau.SHARE[int(small)] * (3 if masks else 1): return []
	var list := Bureau.pieces(year, small).filter(func(q): return m - s.printed.get("~" + q[1], -999) >= 240)
	if masks: var some := list.filter(func(q): return Bureau.PIECES.any(func(x): return x[3] == q[1] and x[0] >= 2020 and x[1] <= 2023)); if some: list = some
	return _pick(s, list) if list else []

## Something from the long story of the thinking machines, see ki.gd.
static func _robots(s: Sim, year: int, small: bool) -> Array:
	var act := Robots.act(year); var m := s.issue
	if act < 0 or _roll(s, "robots%d%s" % [m, small], 100) >= Robots.SHARE[act][int(small)]: return []
	var list := Robots.pieces(year, small).filter(func(q): return m - s.printed.get("~" + q[1], -999) >= 240); var mix := Robots.blocks(year).filter(func(q): return Robots.small(q[0]) == small)
	return _pick(s, list) if list and (mix.is_empty() or _roll(s, "whose%d" % m, 100) < 75) else _mix(s, small, mix) if mix else []

## Something from the strange future, if this issue wants one.
static func _later(s: Sim, year: int, small: bool) -> Array:
	var m := s.issue; if _roll(s, "later%d%s" % [m, small], 100) >= Later.share(year, small): return []
	var list := Later.pieces(year, small).filter(func(q): return m - s.printed.get("~" + q[1], -999) >= 240)
	return _pick(s, list) if list and _roll(s, "own%d" % m, 100) < 75 else _mix(s, small, Later.MIX)

## The two satirical pieces of one issue: something from the big world or from history, and something small. It never runs dry.
## Only the season and the yearly rituals (price of beer, summer of the century) follow the calendar of the city.
static func pages(s: Sim, small := true) -> Array: # without the small slot when the town itself has something to tell
	var m := s.issue; var year := era(s); var today := 2000 + s.month() / 12; var mo := s.month() % 12 + 1; var out := []
	var odd := _thread(s); if not odd: odd = _robots(s, year, false)
	if not odd: odd = _later(s, year, false)
	if not odd: odd = _bureau(s, year, false)
	var cal := _yearly(s, today, mo) if today > 2026 and m - s.printed.get("§%d" % mo, -999) >= 60 and _roll(s, "cal%d" % m, 100) < 15 else []
	if odd: out.append(odd)
	elif cal: out.append(cal[0]); s.printed["§%d" % mo] = m
	else:
		match _one_of(s, "big", {"world": 60, "history": 15, "mix": 12, "past": 7, "next": 6}):
			"world": out.append(_world(s))
			"mix": out.append(_mix(s, false))
			"past": out.append(_pick(s, PAST.map(func(q): return ["past", q[2], q[3], "%s im Jahr %d" % [MONTHS[q[0] - 1], q[1]]])))
			"next": out.append(_pick(s, _plain(NEXT, "next")))
			_: out.append(_pick(s, _old_days()))
	if small:
		var little := _robots(s, year, true); if not little: little = _later(s, year, true)
		if not little: little = _bureau(s, year, true)
		if not little:
			match _one_of(s, "small", {"life": 42, "mix": 24, "ad": 20, "history": 14}):
				"mix": little = _mix(s, true)
				"life": little = _pick(s, _plain(LIFE, "life", mo))
				"ad": little = _pick(s, _plain(ADS, "ad", mo))
				"history": little = _pick(s, _old_days().filter(func(q): return q[1] != out[0][1]))
		out.append(little)
	var news := []; var fixed := {}; for l in [WORLD, PAST]: for q in l: fixed[q[2]] = true
	for l in [LIFE, ADS, NEXT]: for q in l: fixed[q[0]] = true
	for q in HISTORY: fixed[q[1]] = true
	for q in Later.PIECES + Robots.PIECES: fixed[q[2]] = true
	for q in Bureau.PIECES: fixed[q[3]] = true
	for q in out:
		if fixed.has(q[1]): s.printed["~" + q[1]] = m # the endless ones need no memory, so a save never grows
		news.append({"head": q[1], "text": q[2].replace("%s", _name(s, q[1])), "cell": -1, "part": NAMES[q[0]] + ("  ·  " + q[3] if q[3] else "")})
	return news

## Never printed comes first; after that one of the older half, so that the second round has another order than the first.
## It must not touch the dice of the simulation, so a hash decides.
static func _pick(s: Sim, list: Array) -> Array:
	var age := func(q: Array) -> int: return s.printed.get("~" + q[1], -1)
	var some := list.filter(func(q): return age.call(q) < 0)
	if some.is_empty(): some = list.duplicate(); some.sort_custom(func(x, y): return age.call(x) < age.call(y)); some = some.slice(0, maxi(1, some.size() / 2))
	return some[_roll(s, "%s%d" % [list[0][0], s.issue], some.size())]
static func _name(s: Sim, seed_: String) -> String:
	var h := _roll(s, seed_ + str(s.issue), 1 << 40); return "%s %s" % [Life.FIRST[h % Life.FIRST.size()], Life.LAST[h / 97 % Life.LAST.size()]]
