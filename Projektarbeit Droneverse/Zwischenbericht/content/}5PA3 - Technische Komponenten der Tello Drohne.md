# Technische Komponenten der Tello Drohne

(Maximilian Richter)<br>
Am Anfang des Projekts wurden uns von Professor Lano neben den in Kapitel [[}5PA - Main#Quadcopter]] erwähnten Quadcoptern auch zwei Tello-Drohnen vom Hersteller DJI zur Verfügung gestellt.
Diese eignen sich aufgrund ihrer weit entwickelten Open Source Bibliotheken, der Robustheit und nicht zuletzt ihres vergleichsweise geringen Preises hervorragend für studentische Projekte [@TelloDroneEducation].

Zunächst galt es aber, die Spezifikationen der Drohne mit den Anforderungen für das Projekt zu vergleichen.

Folgende Komponenten sind in der Tello Drohne verbaut [@TelloTechSpecs]:

- HD-Kamera
- Barometer
- Ultraschallsensor
- Netzwerk-Chip (802.11n Wi-Fi, 2,4 GHz)
- Status LED
- Akku

Im Folgenden wird auf die einzelnen Bauteile in Bezug auf unser Projekt eingegangen.

## HD Kamera
Die Kamera der Tello-Drohne nimmt Fotos mit 5 Megapixel auf, hat ein Sichtfeld von 82,6° und überträgt Videos in HD 720p [@TelloTechSpecs].
Aufgrund des Ziels, mit der Drohne zu interagieren, ist diese integrierte Kamera für das Projekt unabdingbar.<br>
Weil zunächst ein Proof of Concept für die erfolgreiche Gestensteuerung wichtig war, verzichteten wir jedoch vorerst darauf, die Videodaten der Drohne für die Gestenerkennung zu analysieren.<br>
Als vereinfachte Alternative wurde die Webcam des steuernden Laptops verwendet.

## Barometer
Das Barometer wird verwendet, um die Höhe der Drohne im Raum festzustellen.<br>
Dafür misst der Luftdrucksensor den sich verändernden Luftdruck, stellt einen Bezug zwischen Luftdruck und Höhe her und übermittelt den resultierenden Höhenunterschied an die Drohne.

## Ultraschallsensor
Der Ultraschallsensor ist an der Unterseite der Drohne angebracht und findet seine Anwendung in der Abstandsmessung.<br>
Das ist wichtig, um den Abstand der Drohne zu Gegenständen unter ihr feststellen zu können.
Dafür sendet der Sensor einen hochfrequenten Schallimpuls aus, welcher von Oberflächen reflektiert wird. Anschließend wird anhand der Zeit, die der Schall benötigt, um wieder zum Sensor zu gelangen, der Abstand berechnet.

## Netzwerkchip
Die Verbindung zwischen Tello-Drohne und PC erfolgt per WLAN auf dem 2,4 GHz Frequenzband [@TelloTechSpecs].<br>
Schon früh war klar, dass dieses Detail zu Problemen führen könnte.<br>
Die meisten Geräte (Handys, Laptops usw.) benutzen nämlich eben jenes Frequenzband für ihre WLAN-Verbindung. Wenn nun bei einer Präsentation der Drohne viele Personen mit eingeschaltetem WLAN anwesend wären, könnte dies durch Überlastung des Frequenzbands zu Latenzen bei der Steuerung der Drohne führen.<br>
Lösen lässt sich dieses Problem dennoch recht einfach, indem wir Besucher unserer Präsentation bitten, ihre mobilen Geräte in den Flug-Modus bzw. auszuschalten.
<br>
<br>
<br>
<br>
## Status LED
Frontal an der Drohne ist eine Status LED angebracht.<br>
Obwohl sie für das Projekt nicht zwingend notwendig ist, bietet uns diese LED Möglichkeiten, das Ausführen von Befehlen transparenter zu gestalten.<br>
Es ist geplant, bestimmte Farben spezifischen Steuerungsbefehlen der Drohne zuzuordnen.
So bekommen Anwender von der Drohne Echtzeit-Feedback, welche Geste im Moment erkannt wird bzw. welcher Befehl ausgeführt wird.<br>
Eine mögliche intuitive Farbzuordnung der Standardkommandos wäre beispielsweise:

- Blau (Himmel) - Drohne fliegt nach oben
- Grün (Boden) - Drohne fliegt nach unten
- Rot (Anfangsbuchstabe R) - Drohne fliegt nach rechts
- Lila (Anfangsbuchstabe L) - Drohne fliegt nach links

## Akku
Die Tello-Drohne verfügt über einen Akku mit einer Kapazität von 1,1 Ah bei 3,8V Spannung. Aufgeladen wird dieser über einen Micro-USB Anschluss.<br> Laut Hersteller reicht die Kapazität für eine durchgehende Flugzeit von 13 Minuten.<br> Glücklicherweise ist der Akku herausnehmbar, weshalb auch längere Präsentationen unseres Projekts mit mehreren Akkus durchführbar sind [@TelloTechSpecs].
