# Handyausrichtungserkennung (OSC)

(Sina Steinmüller)

Für die Steuerung der Drohne mittels eines iPhones wurde die App „Data OSC“ aus dem AppStore [@dataoscapp] verwendet. Diese App ermöglicht es, die Gyroskopdaten des Handys in Echtzeit an den Computer zu übertragen und je nach Bedarf zu verarbeiten. Damit dies funktioniert, müssen sich sowohl das Smartphone als auch der Computer im selben Netzwerk [[}6PA - Main#Netzwerkverbindung]] befinden und der korrekte Netzwerkport angegeben werden, auf dem der Computer die Daten empfängt. Um dies zu ermöglichen, wird ein Argument-Parser in Python konfiguriert, der zwei optionale Befehlszeilenargumente definiert: –ip für die IP-Adresse des Computers und –port für den Port, auf dem der OSC-Server auf die Daten hört.

```python
parser.add_argument(
        "--ip",
        default="192.168.50.152",  # Lisas Router in der TH
    )
    parser.add_argument(
        "--port",
        type=int,
        default=5005,
    )
    args = parser.parse_args()
```

: Definition der IP Adresse und des Ports

## Erstmaliges Empfangen von OSC Nachrichten
Anschließend wird auf der definierten IP-Adresse und dem dazugehörigen Port der OSC Server initialisiert und die Verarbeitung von OSC-Daten gestartet. Eine Herausforderung hierbei war es herauszufinden, wie der Pfad der gesendeten Daten konkret aussieht, da weder die iPhone App selbst, noch die zugehörige Dokumentation [@dataoscdoku] hier Aufschluss boten. Die Abbildung @fig:dataosc-1 zeigt Screenshots der iPhone App.

| ![[DataOSC_1.PNG\|30%]] | ![[DataOSC_2.PNG\|30%]] | ![[DataOSC_3.PNG\|30%]] |
|---|---|---|
| Screenshots der DataOSC iPhone App |  |  |

Anhand des rechten Screenshots @fig:dataosc-1 wird deutlich, dass man durchaus meinen könnte, der Datenpfad lautet lediglich „gyroscope / x“, was jedoch nicht funktionierte. Um den entsprechenden Datenpfad herauszufinden war es nötig, ein  Hilfsskript zu schreiben, das alle Daten der entsprechenden IP-Adresse auf dem Port anzeigt.

```python
from pythonosc import dispatcher
from pythonosc import osc_server

def print_message(address, *args):
    print(f"Received message: {address} {args}")

def main():
    disp = dispatcher.Dispatcher()
    disp.set_default_handler(print_message)

    server = osc_server.ThreadingOSCUDPServer(("192.168.178.44", 5005), disp)
    print("Serving on port 5005")

    server.serve_forever()

if __name__ == "__main__":
    main()
```

: Hilfsskript zum Herausfinden des OSC Datenpfades

Das Hilfsskript brachte Klarheit, in dem es den Eingang von Daten mit dem Pfad anzeigte, was in Abbildung @fig:oscmessages ersichtlich wird. Damit konnten die OSC Daten zwar empfangen werden, für die Verarbeitung und Interpretation jedoch waren noch einige Formatierungen nötig, um herauszufinden, welches Dreh- und Kippverhalten des iPhones welche Änderung der Daten bewirkt.

| ![[OSCMessages.png\|100%]] |
|---|
| OSC Nachrichten |

```python
osc_dispatcher = osc_dispatcher_module.Dispatcher()
osc_dispatcher.map("/data/motion/gyroscope/x", gyro_handler_x)
osc_dispatcher.map("/data/motion/gyroscope/y", gyro_handler_y)
osc_dispatcher.map("/data/motion/gyroscope/z", gyro_handler_z)
```

: Starten des OSC Servers

## Empfangen und Verarbeiten der OSC Werte

Nach dem Herausfinden des richtigen Datenpfades wurde dieser auch gleich in das Python-Skript *oscdetection.py* integriert, welches dafür sorgt, dass diese Gyroskopdaten vom OSC-Server empfangen werden und die Bewegungsrichtung des Smartphones bestimmt werden kann. Der obige Code zeigt die Initialisierung des OSC Servers.

Das Skript liest kontinuierlich die Gyroskopdaten in den drei Achsen (X, Y, Z) und speichert diese in einer Datenhistorie von jeweils 500 Werten. Um die Bewegungsrichtung des Smartphones zu berechnen, werden die Durchschnittswerte der letzten 500 Gyroskopdaten herangezogen und auf Basis dieser Durchschnittswerte dann die Richtung der Bewegung bestimmt.

In Python ist das ganze folgendermaßen umgesetzt.

```python
gyro_values = list(zip(gyro_x_values, gyro_y_values, gyro_z_values)) 
```

: Sammeln von Gyroskopdaten

Die Gyroskopdaten der letzten 500 Bewegungen werden als Tupel in der Liste *gyro_values* gespeichert. Anschließend werden die Summen der Werte jeder Achse (X, Y und Z) berechnet und durch die *HISTORY_SIZE*, also die Anzahl der gesammelten Werte, geteilt, um den Durchschnitt zu erhalten.

```python
sum_x, sum_y, sum_z = 0, 0, 0 #2
for x, y, z in gyro_values: #3
    sum_x += x
    sum_y += y
    sum_z += z
avg_x = sum_x / HISTORY_SIZE #4
avg_y = sum_y / HISTORY_SIZE #4
avg_z = sum_z / HISTORY_SIZE #4
max_value = max(abs(avg_x), abs(avg_y), abs(avg_z))
```

: Ermittlung der Durchschnittswerte

Schließlich findet aufgrund der vorausgehenden Berechnung die Richtungsbestimmung statt: Hierfür prüft die Funktion, welche der drei Achsen (X, Y oder Z) den größten Durchschnittswert hat und vergleicht diesen mit dem Schwellenwert *THRESHOLD*. Durch einen Vergleich der Werte wird nun die gewünschte Richtung ausgegeben.

```python

if max_value < THRESHOLD:
    return "stop"
if max_value == abs(avg_x):
    if avg_x > 0:
        return "right"
    else:
        return "left"
elif max_value == abs(avg_y):
    if avg_y > 0:
        return "down"
    else:
        return "up"
elif max_value == abs(avg_z):
    if avg_z > 0:
        return "forward"
    else:
        return "backward"
```

: Richtungsbestimmung mittels Schwellwert

Um die Richtung auch für den Spieler schön darzustellen, wurde mittels PyGame [@pygame] eine Benutzeroberfläche erstellt, bei der Informationen zur Haltung des iPhones mitgeteilt werden, wie auch die detektierte Richtung dargestellt wird.

Die Richtungsdetektion basiert auf der Ausrichtung und Bewegung des Smartphones. Hierbei muss das Display nach oben zeigen, die Kamera auf der linken und der Homebutton bzw. die Ladebuchsenseite auf der rechten Seite sein. Verharrt das iPhone nun in dieser Haltung, wird als Richtung zunächst „Stopp“ ausgegeben, bis ein gewisser Schwellwert überschritten ist.

## Nutzung des iPhones zur Richtungserkennung

Die beiden Richtungen vorwärts und Rückwärts werden durch das Kippen des Smartphones um die Z-Achse erkannt, wie die Abbildungen @fig:osc-up und @fig:osc-down zeigen.

| ![[OSC_up.jpeg\|50%]] | ![[OSC_down.jpeg\|50%]] |
|---|---|
| OSC Hoch | OSC Runter |

Eine Drehung um 45° nach rechts oder links führt zu einer Vorwärts- oder Rückwärtsbewegung, wie in den Abbildungen @fig:osc-forward und @fig:osc-backward gezeigt ist.

| ![[OSC_forward.jpeg\|50%]] | ![[OSC_backward.jpeg\|50%]] |
|---|---|
| OSC Vorwärts | OSC Rückwärts |

Durch das Kippen des Smartphones um die Y-Achse erkennt das Skript Bewegungen nach links oder rechts, wie man in den Abbildungen @fig:osc-right und @fig:osc-left sieht.

| ![[OSC_left.jpeg\|50%]] | ![[OSC_right.jpeg\|50%]] |
|---|---|
| OSC Links | OSC Rechts |

Auch hier wurde wie bei der Gestenerkennung (vgl. [[}6PA - Main#Gestenerkennung]]) eine Spielschleife implementiert, aus der man mit Drücken der Taste Q heraus und zum Hauptmenü zurückkehren kann, um die nächste Steuerungsmethode auszuprobieren.
