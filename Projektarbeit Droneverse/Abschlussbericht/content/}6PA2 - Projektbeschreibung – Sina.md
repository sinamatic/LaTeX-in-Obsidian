# Projektbeschreibung

(Sina Steinmüller)

Im Rahmen des Projekts DRONEVERSE wurde im vergangenen Jahr ein einzigartiges Spiel entwickelt, das zum Ziel hat, Drohnen mit Hilfe verschiedener Steuerungsarten durch einen Hindernis-Parcours zu navigieren und dabei den Highscore zu knacken. Zur Steuerung der Drohnen können Spieler zwischen verschiedenen Optionen wählen: Gestenerkennung ([[}6PA - Main#Gestenerkennung]]), Handyausrichtungserkennung (OSC, [[}6PA - Main#Handyausrichtungserkennung (OSC)]]) oder Tastatureingabeerkennung ([[}6PA - Main#Keyboard Erkennung]]). Zusätzlich standen zwei Drohnentypen zur Verfügung: einer DJI Tello-Drohne ([[}6PA - Main#Tello Dronecontrol]]) oder einem Quadkopter ([[}6PA - Main#Quadcopter Hardware]]), der mit Heliumluftballons ausgestattet war.

Nach Auswahl der Steuerungsmethode und Art der Drohne über das User Interface ([[}6PA - Main#Softwarearchitektur]]) startet das Spiel und die Drohne musste nun den Parcours ([[}6PA - Main#Hindernis-Parcours]]) durchfliegen, der aus drei Haupthindernissen bestand: Durchfliegen von drei Ringen, das Navigieren in Schlangenlinien um LED-Säulen und ein Salto durch ein Hindernis mit zwei Öffnungen. Während des gesamten Spiels wurde die Zeit gemessen ([[}6PA2 - Integration eines Timers basierend auf der Ausgabe eines Sensors – Katharina#Herausforderung]]), und bei erfolgreicher Landung wurde die Bestzeit ([[}6PA - Main#Entwicklung der Highscore-Anzeige]]) notiert.

Das Projekt DRONEVERSE setzt sich aus drei wesentlichen Teilen zusammen:

1. Forschung und Recherche: Im ersten Semester erfolgte eine umfassende Recherche, die zur genauen Aufgabenstellung führte und das Fundament für das DRONEVERSE-Projekt legte. Diese Phase umfasste die Untersuchung von Erkennungsmethoden, die Wahl der Programmiersprache, die Vor- und Nachteile der verschiedenen Drohnenmodelle und die Entscheidung für den Hindernis-Parcours.
2. Praktische Umsetzung: Im zweiten Teil wurde das Spiel entwickelt, wobei sowohl Hardware- ([[}6PA - Main#Quadcopter Hardware]]) als auch Softwarekomponenten ([[}6PA - Main#Softwarearchitektur]]) integriert wurden. Die Software des Projekts ist auf [Github](https://github.com/sinamatic/DroneVerse3) verfügbar.
3. Design und Marketing: Der dritte Teil des Projekts widmete sich der Designintegration ([[}6PA - Main#Design Integration]]), einschließlich der Marketingstrategie, des Social Media Marketings sowie der Erstellung von Foto- und Videomaterial ([[}6PA - Main#Produktion von Foto- und Videomaterialien]]). Weitere Informationen hierzu sind im Kapitel [[}6PA - Main#Werbematerial]] zu finden. Alle Medien können in der [FAUbox](https://faubox.rrze.uni-erlangen.de/getlink/fiRL1DiZmdD7DsQrgofr74/) heruntergeladen werden.

Eine detaillierte Darstellung der zugrunde liegenden Forschung und die wichtigsten Erkenntnisse bis zur Zwischenpräsentation sind im [Zwischenbericht](https://faubox.rrze.uni-erlangen.de/getlink/fiJ8Wcy4WdxeJfvtx5ejk2/1_Zwischenbericht_DroneVerse.pdf) zu finden. Eine Zusammenfassung dieser Ergebnisse folgt im nächsten Kapitel ([[}6PA - Main#Zusammenfassung des Zwischenstandes im Wintersemester]]).

# Zusammenfassung des Zwischenstandes im Wintersemester

(Sina Steinmüller)

Im Zwischenprojektbericht wurde sich intensiv mit der Corporate Identity von DRONEVERSE beschäftigt. Dabei ging es um die Markenidentität, die Definition unserer Zielgruppe und Gestaltungselemente wie Logo, Farben und Typografie. Auch die Marketingstrategien, insbesondere im Bereich Social Media, sowie die Pläne für die Zukunft wurden erläutert.

Auf technischer Seite wurde das Projektmanagement mit Obsidian und die Entwicklung einer interaktiven Drohnensteuerung mithilfe von Gestenerkennung vorangetrieben. Es wurden die Tello-Drohne und ihre technischen Komponenten näher untersucht, verschiedene Steuerungsmöglichkeiten für mehrere Drohnen ausprobiert. Außerdem haben wir uns mit der Vermeidung  von Kollissionen befasst. Auch externe Komponenten wie LED-Module und Heliumballons wurden in die Überlegungen miteinbezogen.

Zum Abschluss wurde der aktuelle Stand der Technik in den Bereichen Gestenerkennung und Drohnenschwärme betrachtet, viele Paper gelesen und einbezogen und einen Ausblick auf die nächsten Schritte gegeben, wie z. B. der Hindernisparcours oder das Drohnenmultiplayergame. Auch die Raumgestaltung für unsere Präsentation stand auf der Agenda, damit wir unsere Fortschritte für die Abschlusspräsentation bestmöglich präsentieren konnten.

# Gestenerkennung

(Sina Steinmüller)

Für die Zwischenpräsentation lag der Schwerpunkt der interaktiven Steuerung auf dem Testen verschiedener Ansätze und deren Bewertung. Nach sorgfältiger Abwägung wurde die Gestenerkennung anderen Methoden wie Sprach-, Gesichts- und Körpererkennung vorgezogen. Verschiedene Programmieransätze wurden ausprobiert, darunter die Nutzung von C++ in einer virtuellen Ubuntu-Umgebung. Diese erwies sich jedoch als zu langsam. Eine Echtzeit-Gestenerkennung mit React.js und Tensorflow.js zeigte gute Ergebnisse, scheiterte jedoch an der dauerhaft notwendigen Internetverbindung, die aufgrund der Netzwerksicherheit an der TH Ohm nicht realisierbar war. Nach einigen Rückschlägen fiel schließlich die Entscheidung auf Python und MediaPipe Handpose, was sich als der vielversprechendste Ansatz herausstellte, der letztlich die Grundlage für DRONEVERSE bildete.
