# Integration eines Timers basierend auf der Ausgabe eines Sensors

(Katharina Hölzl)

## Herausforderung

Für den Hindernis-Parcours sollte ein Punktesystem entwickelt werden, das eine Gamification-Komponente integriert. Die Punkte sollten gemessen werden, indem die Drohne bestimmte Hindernisse passiert und dabei Sensoren auslöst, welche die Punkte zählen und auf einen Bildschirm übertragen. Eine logische Lösung wären LDRs (Light Dependent Resistors) oder Fototransistoren, da der Einsatz einer Kamera, welche die Punkte zählt, zusätzlichen Installationsaufwand bedeutete und latenzbehaftet wäre. Das Ziel war es, die Punkte möglichst in Echtzeit zu zählen.

## Recherche zu den Sensoren Fototransistor und LDR (Light Dependent Resistor)

Es stellte sich die Frage, welcher Sensor am effektivsten für die Messung von Punkten verwendet werden könnte.
Folgende Ergebnisse entstanden bei der Recherche zu Fototransistoren und LDR (Light Dependent Resistor):

Fototransistoren bieten eine höhere Empfindlichkeit als Photodioden, da sie gleichzeitig als Verstärker fungieren. Sie werden häufig verwendet, um Licht zu erkennen oder für Lichtübertragungen, wie bei Lichtschranken, Dämmerungsschaltern und Optokopplern. In Fernbedienungen werden hingegen Photodioden verwendet, da Fototransistoren dafür zu langsam sind. Diese Geräte, sowie Lichtschranken und Optokoppler, arbeiten mit Infrarotstrahlen und nicht mit sichtbarem Licht. Ein Fototransistor, reagiert auf Lichtintensität. In einer Lichtschranke bildet er das Gegenstück zur Linsenlampe.
Unzufrieden mit dem Ergebnis dieser Recherche und dem Einsatzbereich der beiden Sensoren, wurde auf Anraten von Laboringenieur Daniel Baer im Bereich Abstandssensor weiter recherchiert.

## Recherche zu einem Abstandssensor

Konkret wurde über den SR04-Ultraschallsensor recherchiert, welcher ein Modul zur Entfernungsmessung mit vielfältigen Anwendungsmöglichkeiten ist. Das Modul sendet einen Ultraschallimpuls aus und misst die Zeit, bis dieser zurückkehrt, um die Entfernung zu berechnen.

Die Vorteile des HC-SR04 bestehen in seiner hohen Genauigkeit und Zuverlässigkeit, das heißt er kann Entfernungen bis zu einer Genauigkeit von 3 mm messen.
Der Sensor punktet durch eine einfache Bedienung und einer programmierbaren Verzögerungszeit und einem einstellbaren Messbereich.
Er ist kompatibel mit verschiedenen Mikrocontrollern wie dem Raspberry Pi oder dem verwendetem Arduino MKR1000.
Zusätzlich ist er ideal durch seine geringe Größe von 45 mm x 20 mm x 15 mm und leichtem Gewicht von 9 Gramm. Der Sensor wird mit 5 V Spannung versorgt, hat eine Stromaufnahme von 15 mA und arbeitet in einem Messbereich von 2 cm bis 400 cm mit einer Frequenz von 40 kHz.

| ![[HC-SR04.png\|65%]] |
|---|
| Ultraschallsensor HC-SR04 |

<!-- seitenumbruch -->

## Ergebnis der Recherche

Aufgrund der durchgeführten Recherche und den Anforderungen wurde entschieden, dass der Abstandssensor HC-SR04 für das Projekt am sinnvollsten ist. Zudem hat sich die Gruppe darauf geeinigt, das Spiel nicht anhand von Punkten zu bewerten, sondern die Einzelzeiten der Spieler zu stoppen. Dadurch werden die Ergebnisse genauer, da bei einem Punktesystem mehrere Spieler dieselbe Punktzahl erreichen könnten. Mit dem zeitbasiertem System kann man die Leistung der Spieler besser bewerten und in die Top-10-Wertung einfließen lassen.

## Ultraschallsensor HC-SR04

Da man sich für den Abstandssensor entschied, wurde von der Hochschule ein Arduino Kit ausgeliehen mit einem SR04-Sensor, in dem Kit befindlich war auch ein Arduino MKR1000: Der Arduino MKR1000 ist ein Mikrocontroller-Board, das speziell für IoT-Anwendungen entwickelt wurde. Das Board bietet eine Vielzahl von Ein- und Ausgängen sowie Analog- und Digitalschnittstellen, die die Steuerung und Überwachung von Sensoren und Aktoren ermöglichen. Mit der kompakten Größe und geringen Stromaufnahme ist der Arduino MKR1000 ideal für das Projekt geeignet. Zudem unterstützt es die Arduino-IDE, was die Programmierung und Integration in bestehende Arduino-Projekte vereinfacht.

| ![[Sensor verbunden mit Arduino.jpeg\|65%]] |
|---|
| Der verbundene Sensor mit dem Arduino |

<!-- seitenumbruch -->

Folgender Code wurde verwendet, um den Arduino MKR1000 zu programmieren:

```python
long duration;
int distance;

const int trigPin = 4;
const int echoPin = 5;
const int minDistance = 5;  # Minimale Distanz in cm, bei der der Timer gestartet werden soll
const int maxDistance = 45; # Maximale Distanz in cm, bei der der Timer gestoppt werden soll
```

: Definition von Variablen

Der Arduino-Code beginnt mit der Definition von Variablen und Konstanten für den Ultraschallsensor. `long duration` speichert die Dauer des Echosignals, `int distance` die berechnete Entfernung, und `trigPin` sowie `echoPin` sind auf die Pins 4 und 5 gesetzt. `minDistance` und `maxDistance` legen den Messbereich des Sensors fest.

```python
unsigned long startTime;
unsigned long stopTime; # Variable zur Zeitspeicherung, wenn der Timer gestoppt wird
bool timerRunning = false;
bool measurementStarted = false; # Flag, ob die Messung gestartet wurde
bool initialWaitDone = false; # Flag, um die initiale Wartezeit zu steuern
unsigned long waitStartTime;
```

: Definition von Variablen und Konstanten für den Ultraschallsensor

Der Code beginnt mit der Definition von Variablen und Konstanten für den Ultraschallsensor. `long duration` speichert die Dauer des Echosignals, `int distance` die berechnete Entfernung, und `trigPin` sowie `echoPin` sind auf die Pins 4 und 5 gesetzt. `minDistance` und `maxDistance` legen den Messbereich des Sensors fest.

<!-- seitenumbruch -->

```python
void loop() {
  if (Serial.available() > 0) {
    char input = Serial.read();
    if (input == 's' && !measurementStarted) {
      measurementStarted = true;
      initialWaitDone = false; # Reset initial wait
    }
    if (input == 'p' && timerRunning) {
      stopTimer();
      measurementStarted = false;
    }
  }
```

: Empfang von Daten der seriellen Schnittstelle

Die `loop()`-Funktion überprüft, ob Daten über die serielle Schnittstelle empfangen wurden. Bei Empfang des Zeichens “s“ wird die Messung gestartet, bei “p“ wird der Timer gestoppt, dies garantiert eine richtige Messung im Falle eines Absturzes der Drohnen. Ebenfalls wurde die Eingabe des “p“ dazu gedacht im Falle eines Notfalles oder Unfalles mit der Drohne, den Timer sofort zu stoppen. Wenn die Messung aktiv ist und der Timer nicht läuft, wird die Entfernung gemessen, indem der Trigger-Pin kurz auf HIGH gesetzt wird und das Echosignal gemessen wird. Liegt die Entfernung innerhalb des definierten Bereichs von 5 cm bis 45 cm, wird der Timer gestartet.

```python
  if (measurementStarted && !timerRunning) {
    // Abstand messen
    digitalWrite(trigPin, LOW);
    delayMicroseconds(2);
    digitalWrite(trigPin, HIGH);
    delayMicroseconds(10);
    digitalWrite(trigPin, LOW);

    duration = pulseIn(echoPin, HIGH);
    distance = duration * 0.034 / 2;

    if (distance >= minDistance && distance <= maxDistance) {
      startTimer();
      waitStartTime = millis(); # Start the wait time
    }
  }

  if (timerRunning) {
    // Zeit messen und anzeigen
    printElapsedTime();

    // Initiale 10 Sekunden Wartezeit
    if (!initialWaitDone && millis() - waitStartTime >= 20000) {
      initialWaitDone = true;
    }

    #Abstand messen, aber nur nach der initialen Wartezeit
    if (initialWaitDone) {
      digitalWrite(trigPin, LOW);
      delayMicroseconds(2);
      digitalWrite(trigPin, HIGH);
      delayMicroseconds(10);
      digitalWrite(trigPin, LOW);

      duration = pulseIn(echoPin, HIGH);
      distance = duration * 0.034 / 2;

      if (distance >= minDistance && distance <= maxDistance) {
        stopTimer();
        measurementStarted = false; 
      }
    }
  }

  delay(100); 
}
```

: Arduino Code für den Sensor

Während der Timer läuft, wird die verstrichene Zeit mit `printElapsedTime()` angezeigt. Nach einer Wartezeit von 20 Sekunden wird die Entfernung erneut gemessen. Wenn sie weiterhin im Bereich liegt, wird der Timer gestoppt und `measurementStarted` auf false gesetzt. Dies ermöglicht es, bei der Steurung der Drohnen, genügend Zeit zum starten zu haben, ohne dass der Timer zu früh stoppt.

```python

void startTimer() {
  startTime = millis();
  timerRunning = true;
}

void stopTimer() {
  stopTime = millis(); # Speichern der Zeit bei Timer-Stopp
  timerRunning = false;
  printElapsedTime(); # Zeit seit dem Timer-Start anzeigen
}

void printElapsedTime() {
  unsigned long currentTime = timerRunning ? millis() : stopTime;
  unsigned long elapsedTime = currentTime - startTime;

  unsigned long minutes = (elapsedTime / 60000) % 60;
  unsigned long seconds = (elapsedTime / 1000) % 60;
  unsigned long milliseconds = elapsedTime % 1000;

  Serial.print(minutes);
  Serial.print(":");
  Serial.print(seconds);
  Serial.print(".");
  Serial.println(milliseconds);
}
```

: Timerfunktion

Die `startTimer()`-Funktion speichert die Startzeit und setzt `timerRunning()` auf true. Die `stopTimer()`-Funktion speichert die Endzeit, setzt `timerRunning` auf false und zeigt die verstrichene Zeit an. Die `printElapsedTime()`-Funktion berechnet und gibt die verstrichene Zeit in Minuten, Sekunden und Millisekunden aus.

## Konstruktion des Startblocks

Um den drohnenbegeisterten Besuchern eine Orientierungshilfe zu geben, wo sie die Drohne starten und landen dürfen, wurde ein Startblock entworfen.
Der Startblock besteht aus einer dünnen Spanplatte mit den folgenden Maßen:

- Breite: 44 cm
- Länge: 52,5 cm

Um das Projekt nachhaltiger zu gestalten, wurde die Spanplatte, aus dem Reste-Container der Labor-Ingenieure herausgesucht, sie hatte bereits passende Maße und musste daher nicht weiter zugeschnitten werden.
Die Platte wurde zunächst mit in der Mitte durchbohrt, um sie an einem Sockel zu befestigen. Anschließend mit weißem Sprühlack grundiert und Acryl-Farbe beschichtet. Die Kanten wurden mit Neon-Tape abgeklebt und der Schriftzug “Start Stop“ in schwarzer Acrylfarbe aufgetragen.
Seitlich der Platte wurde der Abstandssensor befestigt, und die Kabel, welche zum Laptop führen, wurden unter der Platte fixiert.

| ![[Spahnplatte.jpeg\|75%]] |
|---|
| Spanplatte |

| ![[Platte Beschriftung.jpeg\|75%]] |
|---|
| Beschriftung der Platte |

# Raumgestaltung

(Katharina Hölzl)

Für die Endpräsentation wurde der Projektgruppe der Raum BB.008 zur Verfügung gestellt. Dieser Raum wurde in drei Bereiche unterteilt: Parcours, Zuschauerbereich und technischer Bereich.

Der Raum bietet ausreichend Platz, um viele Zuschauer unterzubringen, unsere Technik aufzubauen und einen großen Parcours zu errichten. Außerdem verfügt der Raum über elektrische Rollläden, welche ihn verdunkeln und die gewünschte Atmosphäre schaffen. Die Atmosphäre erinnert an die Dunkelheit einer Höhle, während die Hindernisse im Parcours kunstvoll durch gezielt platzierte LEDs in Szene gesetzt werden.

Im Eingangsbereich wurde eine kleine Statue aus Ballons gebaut und ebenfalls mit blauen und pinken LED-Par-Scheinwerfern beleuchtet. Weiße Ballons waren an der Decken-Traverse befestigt und wurden ebenfalls mit LED-Par-Scheinwerfern beleuchtet, was einen tollen Effekt ergab. Die restlichen Ballons wurden für die Quadkopter-Konstruktion aufgehoben und verwendet.

Ein großer Bildschirm stand zur Verfügung, auf dem die Präsentation gezeigt wurde und später, während der Vorführung der Drohnen, das Spielinterface abläuft. Das Sicherheitsnetz ist in L-Form an der Traverse befestigt. Am kurzen Ende des Netzes stehen Tische mit Laptops für Gestenerkennung, Sensorsteuerung und die Akkuladestation. Dieses Netz besteht aus transparentem Monofilamentgarn, wodurch es leicht durchsichtig ist und den Blick auf die Drohnenshow kaum beeinträchtigt.

Der Raum war abgedunkelt, sodass die Hindernisse, die teilweise mit LEDs bestückt sind, besser zur Geltung kommen. Das Sicherheitsnetz wurde mit Tape auf dem Boden befestigt, was der Sicherheit dient und einen schnellen Auf- und Abbau garantiert. Schreibtische und Technik, welche nicht aus dem Raum entfernt werden durfte, wurde mit einem schwarzen Vorhangstoff abgehangen.

| ![[Skizze Parcours.jpg\|85%]] |
|---|
| Skizze der Projektraumgestaltung |

<!-- seitenumbruch -->

## Plakate

Um den Besuchern des Projekts die Einführung in die Steuerung der Drohnen zu erleichtern, wurden für jede Steuerungsmethode ein Plakate entworfen. Jedes Plakat zeigt die einzelnen Steuerbefehle auf und die dazugehörigen Aktionen, welche erforderlich sind, um die Drohnen zu steuern.
Am Präsentationstag wurden die Plakate gut sichtbar ausgelegt.

| ![[Handgestensteuerung Plakat.png\|75%]] |
|---|
| Plakat für die Handgestensteuerung [[ |

| ![[OSC Steuerung Plakat.png\|75%]] |
|---|
| Plakat für die OSC Steuerung per Smartphone [[ |

| ![[Tastatursteurung Plakat.png\|75%]] |
|---|
| Plakat für die Tastatursteuerung [[ |
