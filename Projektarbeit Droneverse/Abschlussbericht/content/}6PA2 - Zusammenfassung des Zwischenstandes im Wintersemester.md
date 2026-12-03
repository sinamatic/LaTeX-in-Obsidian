# Zusammenfassung des Zwischenstandes im Wintersemester

(Sina Steinmüller)

Im Zwischenprojektbericht wurde sich intensiv mit der Corporate Identity von DRONEVERSE beschäftigt. Dabei ging es um die Markenidentität, die Definition unserer Zielgruppe und Gestaltungselemente wie Logo, Farben und Typografie. Auch die Marketingstrategien, insbesondere im Bereich Social Media, sowie die Pläne für die Zukunft wurden erläutert.

Auf technischer Seite wurde das Projektmanagement mit Obsidian und die Entwicklung einer interaktiven Drohnensteuerung mithilfe von Gestenerkennung vorangetrieben. Es wurden die Tello-Drohne und ihre technischen Komponenten näher untersucht, verschiedene Steuerungsmöglichkeiten für mehrere Drohnen ausprobiert. Außerdem haben wir uns mit der Vermeidung  von Kollissionen befasst. Auch externe Komponenten wie LED-Module und Heliumballons wurden in die Überlegungen miteinbezogen.

Zum Abschluss wurde der aktuelle Stand der Technik in den Bereichen Gestenerkennung und Drohnenschwärme betrachtet, viele Paper gelesen und einbezogen und einen Ausblick auf die nächsten Schritte gegeben, wie z. B. der Hindernisparcours oder das Drohnenmultiplayergame. Auch die Raumgestaltung für unsere Präsentation stand auf der Agenda, damit wir unsere Fortschritte für die Abschlusspräsentation bestmöglich präsentieren konnten.

## Gestenerkennung
(Sina Steinmüller)

Für die Zwischenpräsentation lag der Schwerpunkt der interaktiven Steuerung auf dem Testen verschiedener Ansätze und deren Bewertung. Nach sorgfältiger Abwägung wurde die Gestenerkennung anderen Methoden wie Sprach-, Gesichts- und Körpererkennung vorgezogen. Verschiedene Programmieransätze wurden ausprobiert, darunter die Nutzung von C++ in einer virtuellen Ubuntu-Umgebung. Diese erwies sich jedoch als zu langsam. Eine Echtzeit-Gestenerkennung mit React.js und Tensorflow.js zeigte gute Ergebnisse, scheiterte jedoch an der dauerhaft notwendigen Internetverbindung, die aufgrund der Netzwerksicherheit an der TH Ohm nicht realisierbar war. Nach einigen Rückschlägen fiel schließlich die Entscheidung auf Python und MediaPipe Handpose, was sich als der vielversprechendste Ansatz herausstellte, der letztlich die Grundlage für DRONEVERSE bildete.

## Steuerung der Tello Drohne
(Maximilian Richter)

Vorerst wurde die Ansteuerung der Tello Drohne über Methoden, die aus der `DJITelloPy`-Bibliothek importiert wurden, umgesetzt. Hierbei ist die Drohne nach dem Erkennen eines Steuerungsbefehls um einen Wert `x` in die entsprechende Richtung geflogen (z.B.: `drone.move_up(x)` – Drohne fliegt um `x` cm nach oben).

Mit dieser Steuerungsmethode ist eine auf Gesten basierte Echtzeitsteuerung, wie wir unter anderem bei der Zwischenpräsentation festgestellt haben, eher schwierig zu bedienen.

Aus diesem Grund wurde für das folgende Semester eine Methode verwendet, bei der vier verschiedene Geschwindigkeiten an die Drohne übergeben werden, welche vorgeben, in welche Richtung die Drohne fliegt.

## Netzwerkverbindung
(Lisa Berbig)

Die Verbindung zwischen der Tello Drohne und dem Computer erfolgt normalerweise über ein Netzwerk, das die Drohne selbst aufbaut. Mit diesem kann sich dann mit einem Endgerät verbunden und der Drohne die Steuerungsbefehle übermittelt werden.

Dies führte im letzten Semester zu dem Problem, dass von einem Computer nur eine Drohne auf einmal angesteuert werden konnte, da sich der Computer nicht mit mehreren Netzwerken gleichzeitig verbinden kann.

Um trotzdem mehrere Drohnen gleichzeitig ansteuern zu können, wurde im letzten Semester an verschiedenen Lösungen gearbeitet. Es wurde versucht, eine Verbindung zwischen der Drohne und einem ESP32 herzustellen, der dann über USB an den Computer angeschlossen werden kann. Des Weiteren gab es Versuche mit dem Promiscuous-Mode, der es ermöglichen sollte, sich mit mehreren Netzwerken gleichzeitig zu verbinden.

Schließlich konnte eine gute Lösung darin gefunden werden, die Tello Edus in ein externes Netzwerk einzubinden. Dies ist zwar leider nur eine Eigenschaft der Edu Version der Tello Drohnen, ermöglicht es aber mit dem Aufruf eines kurzen Python-Programmes, die Drohne in ein Netzwerk einzubinden. Mit diesem Netzwerk bleibt die Drohne auch verbunden, wenn sie aus- und wieder eingeschalten wird. Wenn die Drohne doch wieder über ihr eigenes Netzwerk gesteuert werden soll, kann sie durch langes Drücken des Einschalteknopfes wieder auf Werkseinstellungen zurückgesetzt werden.

Ende letzten Semesters war es also möglich, Drohnen in ein externes Netzwerk einzubinden, was zunächst über einen kleinen, älteren Router getestet wurde.

## Kollisionserkennung
(Lisa Berbig)

Im letzten Semester wurden bereits erste Ideen zur Kollisionserkennung entwickelt. Damals wurde noch mit mehreren gleichzeitig fliegenden Drohnen geplant, die sowohl vor einer Kollision miteinander, also auch einer Kollision mit den Rändern des Flugbereiches, also Wand oder Netz, geschützt werden müssen.

Es wurde geplant, die Position der Drohnen auf der horizontalen Ebene anhand der Farbe des leuchtenden Ballons, der an den Drohnen befestigt werden sollte, zu ermitteln und ihre Höhe auf der vertikalen Achse anhand des Barometers der Drohne zu bestimmen.

Durch das Anfang diesen Semesters erstellte Konzept eines Hindernis-Parcours war es nicht mehr nötig, eine Kollision von zwei Drohnen zu erkennen und zu verhindern, da nur eine Drohne gleichzeitig durch den Parcours fliegen sollte. Anstatt über die Farbe des Ballons wird die Position der Drohne nun durch Differenzbilder bestimmt, da nicht mehr zwischen mehreren Drohnen unterschieden werden muss.

## Quadkopter
(Tobias Schwarz)

Bei den Zwischenpräsentationen im Wintersemester konnte ein „Poof of concept“ vorgezeigt werden. Dabei handelte es sich um ein flugfähiges Luftschiff, basierend auf einem Cheerson Quadcopter und mehreren Heliumballons. Die auseinander gebaute Drohne diente als Steuerung des Luftschiffs. Das Helium brachte dem Ganzen den benötigten Auftrieb. Dieser wurde so gewählt, dass das gesamte Konstrukt langsam von selbst zu Boden sinkt, damit das „hochfliegen“ möglichst wenig Leistung benötigt.

Im darauf folgenden Semester war vor allem die Steuerung via Laptop im Fokus, diese wird in Kapitel [[}6PA - Main#Quadcopter Dronecontrol]] näher erläutert.
