# Ansteuerung mehrerer Tello-Drohnen

(Lisa Berbig)

Das Ziel am Ende dieser Projektarbeit ist es nicht nur eine, sondern mehrere Drohnen gleichzeitig fliegen zu lassen und steuern zu können. Um die Drohnen untereinander zu koordinieren, ist es notwendig, alle gemeinsam über einen Computer zu steuern.

Mehrere gleichzeitig in der Luft fliegende Drohnen werden im Folgenden auch als Drohnenschwarm bezeichnet.
## Problembeschreibung
Wie bereits im Kapitel [[}5PA3 - Projektbeschreibung – Sina#Netzwerkchip]] erläutert, wird die Tello-Drohne über WLAN mit dem Computer, der sie steuert, verbunden. Jede Tello-Drohne baut dafür ihr eigenes WLAN-Netzwerk auf, mit dem man sich dann mit einem WLAN fähigem Gerät verbindet, um sie zu steuern. Da ein Computer sich jedoch normalerweise nur mit einem WLAN-Netzwerk gleichzeitig verbinden kann, können nicht einfach so zwei oder mehrere Drohnen mit einem Computer verbunden werden.

Es musste also eine Lösung gefunden werden, die es erlaubt, mehrere Drohnen über einen Computer zu steuern. Dazu wurden verschiedene Lösungsansätze betrachtet, welche im Folgenden genauer erläutert werden sollen.
## Lösungsansatz 1: Zusammenführen der WLAN-Netzwerke
Bereits zu Beginn der Recherche zu diesem Thema war klar, dass es sinnvoll wäre, alle Drohnen in einem gemeinsamen Netzwerk zu haben.

Da die Drohnen jedoch alle ihre eigenen Netzwerke aufbauen, müsste man diese auf irgendeine Weise in einem übergeordneten Netzwerk zusammenfassen. Dies führte zunächst einmal zu der Frage, ob das technisch überhaupt möglich ist. Dass im späteren Verlauf meiner Recherche eine viel einfachere Lösung gefunden werden würde, die es erlaubt, alle Drohnen in einem Netzwerk zu haben, war zu diesem Zeitpunkt noch nicht absehbar.

Zwischen Drohne und Computer muss in beide Richtungen kommuniziert werden können, also genügt es nicht nur die Netzwerke der Drohnen zusammenzufassen, sondern sie müssen auch verwaltet werden, um die Drohnen von diesem zentralen Netzwerk ausgehend auch einzeln ansteuern zu können. Die Recherche nach solch einer Lösung verlief nicht sehr erfolgreich, weshalb schon bald andere Möglichkeiten in Betracht gezogen wurden.

## Lösungsansatz 2: Promiscuous-Modus
Von Professor Hopf wurde im späteren Verlauf des Semesters vorgeschlagen, es mit dem Promiscuous-Modus zu versuchen.
Der Promiscuous-Modus ermöglicht es, sich mit mehreren WLAN-Netzwerken zeitgleich zu verbinden. So könnte also ein Computer mit den Netzwerken mehrere Drohnen auf einmal verbunden werden.
Da sich mit dieser Lösungsidee, wie bereits erwähnt, erst gegen Ende des Semesters beschäftigten und kurz darauf auch eine noch bessere Lösung gefunden wurde, wurde dieser Ansatz nicht lange weiter verfolgt.
## Lösungsansatz 3: ESP32
Die weitere Recherche nach einer Möglichkeit, mehrere Tello-Drohnen gleichzeitig zu steuern, führte zu einer Lösung, die die Drohnen mit mehreren ESP32 steuert.

Der ESP32, im Folgenden auch ESP genannt, ist ein Mikrocontroller, der für verschiedenste IoT-Anwendungen genutzt werden kann. Über USB an einen Computer angeschlossen, bietet er verschiedenste Peripherieschnittstellen, wie beispielsweise WLAN, Bluetooth und diverse Analog-digital-Umsetzer. Für unser Projekt stand uns das ESP32 NodeMCU Development Board auf Basis des ESP-WROOM-32 Chipsatzes zur Verfügung. [@ESP] [@ESPDatenblatt]

Um einen Drohnenschwarm zu steuern, benötigt man für jede Drohne einen ESP, welche man dann über USB an steuernden Computer anschließen kann. In dem Python-Programm zur Drohnensteuerung weißt man dann jeder Drohne einen ESP zu, über welchen man diese dann ansteuern kann.

Im Internet konnte ein GIT-Repository gefunden werden, welches das bereits implementierte. Also sollte dieses zunächst einmal ausprobiert werden. [@ESPDrohnensteuerung]

Um dieses Programm mit unserer Drohne und unserem ESP zu verwenden, muss in der ESPTelloCLI.py der serial port Name des ESP32 und die SSID der Tello-Drohne einzutragen werden.

Anschließend sollte es möglich sein, die Drohne über den ESP zu steuern. Bei der Ausführung des Programmes wurde jedoch die Exception „connect failed“ geworfen.
Durch Debugging des Codes konnte herausgefunden werden, dass dies in der swarm.py in Zeile 42 passiert, nachdem der connect-Befehl aus der tello.py aufgerufen wurde. Was genau der Grund dafür ist, konnte auch nach längerer Recherche nicht herausgefunden werden. Die Verbindung zwischen Computer und ESP funktioniert problemlos (der ESP blinkt beim Ausführen des Programmes kurz auf), jedoch scheitert es an der Verbindung zwischen dem ESP und der Drohne.

Nachdem zu diesem Zeitpunkt erfolglos einige Zeit in die Steuerung der Drohne mit dem ESP investiert wurde, wurde nach einem anderen Lösungsansatz gesucht.

## Lösungsansatz 4: Drohnen in ein externes Netzwerk aufnehmen
Nachdem sich der ESP als kein optimaler Ansatz herausstellte, konnte nach weiterer Recherche noch eine weitere Möglichkeit zur Lösung des Problems gefunden werden.

Die EDU-Version der Tello-Drohne, welche uns für unsere Projektarbeit zur Verfügung gestellt wurde, besitzt die Funktion, sich mit einem bereits vorhandenen Netzwerk zu verbinden, anstatt ihr eigenes Netzwerk aufzubauen.[@TelloDoc] Da dies ausschließlich bei der Tello EDU möglich ist, hatte ich diese Funktion zu Beginn der Recherche nicht gefunden.

Diese Funktion der Drohne ermöglicht es also, sowohl mehre Drohnen, also auch den Computer, der die Drohnen steuert, in unser eigenes Netzwerk aufzunehmen und somit alle Komponenten der Drohnensteuerung in einem gemeinsamen Netzwerk zu haben.

Das bietet nicht nur den Vorteil, dass nicht mehr mehrere verschiedene Netzwerke koordiniert werden müssen, sondern auch, dass die Drohnen selbst kein Netzwerk mehr aufbauen müssen. Denn dadurch, dass die Drohnen jetzt nur noch ein Client in einem anderen Netzwerk sind, anstatt selbst ein Netzwerk aufzubauen, sollte sich auch ihre Akkulaufzeit etwas verbessern.

Dieses Semester gab es außerdem das Problem, dass bei zu vielen WLAN-fähigen Geräten im Raum die 2,4 GHz Frequenz, auf der die Drohne kommuniziert, zu sehr ausgelastet ist und das Signal der Drohne dadurch zu schwach war (vgl. [[}5PA3 - Projektbeschreibung – Sina#Netzwerkchip]]). Wenn zukünftig aber das Netzwerk nicht mehr über die Drohne, sondern über einen Router aufgebaut wird, kann durch die Wahl eines stärkeren Routers unser Netzwerk besser gegen andere Endgeräte im Raum ankommen.

## Fazit zur Steuerung mehrere Drohnen
Schließlich hat sich der 4. Lösungsansatz als der für dieses Projekt sinnvollste und am besten umsetzbare herausgestellt. Nicht nur ist dies die übersichtlichste und aufwandsärmste Lösung, sie bietet außerdem den Vorteil, dass eine leichte Verbesserung der Akkulaufzeit zu erwarten ist und das Problem der instabilen Verbindung zwischen Drohen und Computer durch einen stärkeren Router verhindert werden kann.

Für das nächste Semester ist also geplant, an dieser Lösungsidee weiterzuarbeiten, diese praktisch zu testen und zu optimieren.

# Kollisionsverhinderung

(Lisa Berbig)

Drohnen sind Objekte, welche sich eigenständig in der Luft bewegen und stellen dadurch prinzipiell erst einmal eine Gefahr dar. Um diese möglichst gering zu halten, ist es wichtig, mögliche Kollisionen einer Drohne mit ihrer Umgebung oder einer anderen Drohne frühzeitig zu erkennen und somit verhindern zu können.
## Kollisionsverhinderung mit der Umwelt
Um sicherzustellen, dass die Drohnen nicht mit den Besuchern unserer Installation zusammenstoßen, wird der Flugbereich der Drohnen zunächst einmal mit einem Netz abgegrenzt.
Dadurch ist dann auch der Flugbereich der Drohnen begrenzt, was auch eine Kollisionsverhinderung mit der restlichen Umwelt erleichtert.

Durch das Festlegen eines festen Startpunktes für jede Drohne kann nachvollzogen werden, wo im Raum sich die Drohne befindet. Mit Hilfe des Protokolls der Gestensteuerung kann man dann berechnen, wo sich die Drohne im Raum befindet.

Außerdem hat die Tello-Drohne einen eingebauten Höhensensor, durch den zusätzlich auch noch die Höhe der Drohnen bekannt ist (vgl. [[}5PA3 - Projektbeschreibung – Sina#Barometer]]).
Bevor die Drohne sich also in eine Richtung bewegt, wird zuvor geprüft, ob sie mit dieser Bewegung über den vorher festgelegten Bereich hinausfliegen würde. Wenn dies der Fall wäre, kann die Bewegung der Drohne verhindert werden.
## Kollisionsverhinderung der Drohnen untereinander
Ein Schwarm an Drohnen in der Luft birgt immer auch die Gefahr, dass die Drohnen untereinander zusammenstoßen können, besonders wenn die Drohnen unabhängig voneinander durch Gesten gesteuert werden. Deshalb ist es wichtig zu wissen, wo im Raum sich die einzelnen Drohnen befinden, um erkennen zu können, wenn sich zwei oder mehrere Drohnen auf Kollisionskurs befinden.

Die Kollisionsverhinderung der Drohnen untereinander ist deutlich komplexer als die Kollisionsverhinderung mit der Umwelt, da man es hier mit mehreren sich im dreidimensionalen Raum bewegenden Objekte zu tun hat.

Um dies umzusetzen, kann man den Raum, in dem sich die Drohnen bewegen, in eine vertikale Achse und eine horizontale Ebene aufteilen.

| ![[SkizzeRaumaufteilungZurKollisionserkennung.png]] |
|---|
| Skizze zur Raumaufteilung für die Kollisionserkennung |

Die vertikale Achse beschreibt, auf welcher Höhe sich die Drohne befindet, während die horizontale Ebene Auskunft über die Position der Drohnen parallel zum Boden gibt.
### Positionserkennung auf der vertikalen Achse
Bei der Positionserkennung auf der vertikalen Achse wird überprüft, auf welcher Höhe sich die Drohnen befinden. Das ist bei der Tello-Drohne relativ einfach. Dank des eingebauten Höhensensors weiß die Drohne jederzeit, auf welcher Höhe sie sich befindet.

Diese Angabe ist zwar nicht zentimetergenau, doch mit Einberechnung einer Toleranz ausreichend genau. Wie hoch genau diese Toleranz sein muss, werden wir im Laufe des nächsten Semesters testen. Dabei muss auch beachtet werden, ab welcher Distanz sich zwei Drohnen das Flugverhalten der jeweils anderen Drohne durch den Luftstrom ihrer Propeller beeinflussen.

Die Höhendaten der Drohnen können dann zur vertikalen Positionserkennung miteinander verglichen werden. Stellt sich dabei heraus, dass zwei Drohnen sich in etwa auf derselben Höhe befinden, überprüft man deren Position auf der horizontalen Ebene.
### Positionserkennung auf der horizontalen Ebene
Wenn sich nun also zwei Drohnen in etwa auf der gleichen vertikalen Ebene befinden, muss nun überprüft werden, ob sie sich auch auf der horizontalen Ebene zu nahe kommen. Hierfür kann auf Methoden der Bildverarbeitung zurückgreifen, welche wir im 3. Semester in Interaktion kennengelernt haben.

Dafür wird mit einer Kamera gearbeitet, die den Bereich, in dem die Drohnen fliegen, von oben filmt.

Um an dieser Stelle noch einmal kurz daran zu erinnern: Das Ganze soll in einem relativ dunklen Raum stattfinden und auf den Drohnen werden sich Luftballons befinden, welche in verschiedenen Farben leuchten.

Die Dunkelheit des Raumes und die farbig leuchtenden Ballons kann man sich nun bei der Positionserkennung in der horizontalen Ebene zu Nutzen machen.

Mit Hilfe von OpenCV kann man Algorithmen der Bildverarbeitung auf die Videoausgabe der Kamera anwenden. Dafür wird der Farbraum zunächst von RGB in den HSV-Farbraum umgewandelt. HSV beschreibt eine Farbe durch ihren Winkel im Farbkreis, ihrer Sättigung und ihrer Helligkeit. Das erleichtert es uns, die Farbwerte festzulegen, die aus dem Bild extrahiert werden sollen. Für die Erkennung eines blauen Ballons würde man sich also beispielsweise die Farbwerte von HSV(100, 50, 50) bis HSV(130, 255, 255) herausnehmen. Diese Werte werden als untere bzw. obere Grenze festgelegt. Mit diesen Informationen kann nun eine Maske erstellt werden, welche nur die Bildpunkte im Bereich der vorher festgelegten Farbwerte durchlässt. Schließlich wird auf das Bild eine Bitweise UND Operation ausgeführt. Dadurch sind nur noch die sich im blauen Farbbereich befindenden Pixel sichtbar. Da es sich hier um ein Videobild handelt, muss dieser Algorithmus natürlich für jedes Bild wiederholt werden. Hierfür wird eine While-Schleife mit der Bedingung „True“ verwendet. Dabei ist es wichtig, auch eine Abbruchbedingung für die Schleife, zum Beispiel in Form eines Tastendrucks, zu implementieren.

Auf diese Weise kann dann also bestimmt werden, wo sich die Drohnen auf der horizontalen Ebene befinden. Durch die unterschiedlichen Farben der Ballons kann außerdem zugeordnet werden, wo im Bild welche Drohne ist.

Im Folgendem ist beispielhaft zu erkennen, wie das für einen blauen Ballon aussehen würde:

```python
import numpy as np
import cv2

cap = cv2.VideoCapture(0)

while True:
    ret, frame = cap.read()
    width = int(cap.get(3))
    height = int(cap.get(4))

    hsv = cv2.cvtColor(frame, cv2.COLOR_BGR2HSV)
    lower_blue = np.array([100, 50, 50])
    upper_blue = np.array([130, 255, 255])

    mask = cv2.inRange(hsv, lower_blue, upper_blue)

    result = cv2.bitwise_and(frame, frame, mask=mask)

    cv2.imshow('frame', result)

    if cv2.waitKey(1) == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()
```

: Programm zur Erkennung blauer Farbbereiche in einem Video

| ![[FarbwerterkennungBlau_Ausgabe.png]] |
|---|
| Ausgabe des Programms zur Erkennung blauer Farbbereiche |

Dieses kurze Programm zur Farbwerterkennung wurde mit Hilfe eines Youtube-Tutorials implementiert.[@FarbwerterkennungTutorial] Hiervon ausgehend wird dann im nächsten Semester weitergearbeitet. Das Programm wird noch mit den Höhendaten der Drohne zusammengefügt, damit daraus ein Programm zur Kollisionserkennung im dreidimensionalen Raum entsteht. Dieses wird dann noch mit der Drohnensteuerung verbunden, sodass Kollisionen nicht nur erkannt, sondern auch verhindern werden können.

Somit werden wir dann in der Lage sein, unseren Besuchern nicht nur ein beeindruckendes, sondern vor allem auch sicheres Erlebnis zu bieten.
