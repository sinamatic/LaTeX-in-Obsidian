# Softwarearchitektur

(Sina Steinmüller)

Die Softwarearchitektur von DRONEVERSE besteht aus mehreren modularen Komponenten, die es ermöglichen, aus drei verschiedenen Erkennungsmethoden und drei verschiedenen Steuerungsmethoden jeweils eine zu wählen. Die erste Erkennungsmethode ist die auf Mediapipe und mp_hands [@mp_hands] basierende Gestenerkennung, bei der, je nach dem, wo und wie man seine Hand im Webcambild bewegt, eine Richtung ausgegeben wird ([[}6PA - Main#Gestenerkennung]]). Weiterhin gibt es die Handyausrichtungs- oder OSC-Erkennung ([[}6PA - Main#Handyausrichtungserkennung (OSC)]]), bei der man mittels heruntergeladener iPhone App aus dem AppStore [@dataoscapp] auf das Gyroskop im iPhone zugreifen kann und mittels kippen des iPhones die Richtung erkennen kann ([[}6PA - Main#Handyausrichtungserkennung (OSC)]]). Zu guter letzt gibt es die Möglichkeit, die Drohne über die Tastatureingabeerkennung auf dem Laptop zu steuern ( [[}6PA - Main#Keyboard Erkennung]]). All diese Erkennungsmethoden wie auch die Kollisionserkennung ([[}6PA - Main#Kollisionserkennug]]) werden im Hauptmodul main.py verarbeitet und schließlich wird die erkannte Richtung, wenn sie zu keiner Kollision führt, an den jeweiligen Drohnencontroller gesendet und die Drohne fliegt in die gewünschte Richtung. Das Zusammenspiel aller Module wird in der folgenden Grafik deutlich.

| ![[Klassendiagramm_final.png]] |
|---|
| Softwarearchitektur Abbildung |

Um für den Nutzer ein bestmögliches Spielerlebnis zu gewährleisten, wurden alle Auswahlmöglichkeiten in einem User Interface dargestellt, in dem der Spieler über Radiobuttons seine bevorzugte Erkennungs- und Steuerungsmethode auswählen kann.

| ![[user_interface.png]] |
|---|
| User Interface |

Alle Erkennungsmodule haben den gleichen Aufbau, in dem der sogenannte Callback eine zentrale Rolle spielt. In den Modulen wird die Methode *run_xy_detection* implementiert (wobei xy für Gesten, OSC oder Tastatur steht) die eine Richtung über den *direction_callback* an die main.py übergibt. Ein Callback ist eine Funktion, die als Argument an eine andere Funktion übergeben wird, um später im Programmablauf aufgerufen zu werden.

```python
def run_xy_detection(direction_callback):
# (...)
    direction_callback(direction)

if __name__ == "__main__":
    run_xy_detection(lambda direction: print(f"xy.py {direction}"))
```

: Vereinfachter Aufbau aller Detection Module

In der main.py werden die zuvor erkannten Richtungen weiterverarbeitet. Zunächst wird ein Filter angewendet, um die Anzahl der Signale, die an die Drohne gesendet werden, zu begrenzen. Dies geschieht durch die *filter_direction-Funktion*, die aus einer Liste von erkannten Richtungen die am häufigsten vorkommende auswählt und diese dann weiterleitet. Die gefilterte Richtung wird anschließend über eine der spezifischen Callback-Funktionen, wie *direction_from_gestures*, *direction_from_osc* oder *direction_from_keyboard*, verarbeitet. Diese Funktionen rufen dann die zentrale Funktion *send_direction_to_drone* auf, die die Steuerbefehle an den gewählten Drohnencontroller übergibt.

In *send_direction_to_drone* werden die Steuerparameter der Drohne initialisiert, bevor überprüft wird, ob eine Kollision droht. Wenn keine Kollision erkannt wird und die Richtung sicher befliegbar ist, wird die Drohne in die entsprechende Richtung gesteuert. Die Wahl der Erkennungs- und Steuerungsmethode erfolgt dynamisch zur Laufzeit und wird durch die jeweiligen Aufrufe in der main.py gesteuert.

```python
# (...)
from gesturedetection import run_gesture_detection
from oscdetection import run_osc_detection
from keyboarddetection import run_keyboard_detection
# (...)

def filter_direction(directions, max_size):
    if len(directions) >= max_size:
        counter = Counter(directions)
        most_common_direction = counter.most_common(1)[0][0]
        directions.clear()
        return most_common_direction
    return None

def direction_from_gestures(direction):
# (...)
        send_direction_to_drone(filtered_direction)
# (...)

def direction_from_osc(direction):
    # (...)

def direction_from_keyboard(direction):
    # (...)

def send_direction_to_drone(filtered_direction):
    global drone_controller
    # (...)
    
   if filtered_direction == "left" and not get_collison() == "left"
    ):  
        drone_controller.left()
    # (...)

if __name__ == "__main__":
# (...)
        if chosen_control == "tello":
            drone_controller = TelloDroneController()
         # (...)

        if chosen_detection == "keyboard":
            run_keyboard_detection(direction_from_keyboard)
         # (...)

```

: Verkürzter Auszug aus der main.py

Bevor detaillierter auf die einzelnen Softwaremodule eingegangen wird, sei erwähnt, dass in allen Modulen eine Spielschleife implementiert wurde. Diese Schleife ermöglicht es, während der Ausführung des Programms zwischen verschiedenen Zuständen zu wechseln. Beispielsweise kann man durch Drücken der Taste Q zurück zum Auswahlmenü gelangen und die gewählte Erkennungsmethode oder Steuerung ändern. Um das Programm vollständig zu beenden, muss im Auswahlmenü die Schaltfläche „Quit Program“ ausgewählt werden.

# Gestenerkennung

(Sina Steinmüller)

Das Python-Modul *gesture_detection.py* ist für die Erkennung von Handgesten in Echtzeit konzipiert und nutzt dafür die Bibliotheken OpenCV und Mediapipe durch *mp_hands = mp.solutions.hands*[@mp_hands]. Anschließend wird Mediapipe mitgeteilt, dass es keine statischen Bilder verwenden soll sondern auf die Webcam zugreifen und nur eine Hand detektiert werden soll. Danach wird die Hauptfunktion des Moduls *run_gesture_detection*  definiert, welche die tatsächliche Gestenerkennung startet und mittels des bereits erwähnten *direction_callback* die erkannte Richtung an das main-Modul übergibt.

Innerhalb dieser Hauptfunktion wird zunächst einmal das Webcambild abgerufen und ein Querformat Vollbildfenster geöffnet. Damit der Spieler nicht durch sein eigenes Webcambild irritiert wird, wird statt dem Kamerabild ein statisches Hintergrundbild angezeigt mit Informationen zur Steuerung und zu den zu verwendenden Gesten. Lediglich ein Handskelett wird angezeigt, damit der Nutzer sehen kann, wo im Bild die Hand erfasst wurde. Dieses Handskelett besteht aus 20 Gelenkpunkten, jeweils 4 Gelenkpunkte pro Finger. Für die geplante interaktive Drohnensteuerung sind 6 Gesten für 6 Richtungen nötig. Die Richtungen hierbei sind vorwärts, rückwärts, hoch, runter, rechts und links. Auf Drehungen im bzw. gegen den Uhrzeigersinn haben wir bewusst verzichtet, einerseits weil es schon schwierig genug war, 6 Gesten sicher voneinander unterscheiden zu können, andererseits weil sich der Nutzer so auch keine Gedanken zur Orientierung der Drohne im Raum machen muss.

Um mit dem Mediapipe mp_hands Modell Gesten erkennen zu können, muss man detektierte Gelenkpunkte in Abhängigkeit zu anderen Gelenkpunkten setzen. Die Herausforderung bei der Umsetzung der Handgestenerkennung liegt in der sicheren Unterscheidung zwischen sechs verschiedenen Gesten, was dadurch bedingt ist, dass jeder Mensch Abweichungen darin hat, wie die Gesten gemacht werden. Daher war es notwendig, mehrere Erkennungsmethoden zu kombinieren, um eine zuverlässige und präzise Erkennung zu gewährleisten. Diese Kombination von Methoden stellt sicher, dass die Gestenerkennung unter verschiedenen Bedingungen konsistent und genau bleibt.

## Erkennung von oben und unten durch Regionen

Die Erkennung der Richtungen „Oben“ und „Unten“ wird durch die Definition spezifischer Bereiche (Regions of Interest, ROIs) auf dem Bildschirm realisiert. Hierbei werden das obere und untere Viertel des Bildes als entscheidende Zonen festgelegt. Diese Zonen sind durch weiße Linien in den Abbildungen (@fig:gestures-up, @fig:gestures-down) gekennzeichnet. Wenn die Spitze des Zeigefingers in eine dieser Zonen eintritt, wird die entsprechende Richtung erkannt, unabhängig von der Ausrichtung des Fingers.

| ![[gestures_up.jpeg\|50%]] | ![[gestures_down.jpeg\|50%]] |
|---|---|
| Geste Hoch | Geste Runter |

Die Bestimmung der Position des Fingers erfolgt durch die y-Koordinate des Gelenkpunktes an der Spitze des Zeigefingers. Befindet sich dieser Punkt oberhalb der oberen weißen Linie, also in der Region „roi_top“, wird die Bewegung nach „Oben“ erkannt. Umgekehrt wird eine Bewegung nach „Unten“ erkannt, wenn der Punkt unterhalb der unteren weißen Linie liegt. Diese einfache Regel sorgt dafür, dass „Oben“ und „Unten“ mit höchster Priorität erkannt werden.

```python
# Finger oben
if finger_y < roi_top:
    direction = "up"

# Finger unten
elif finger_y > roi_bottom:
    direction = "down"
```

: Erkennung von oben und unten mittels Regionen

## Vorwärts- und Rückwärtserkennung durch Distanzberechnungen
Die Erkennung der Richtungen „Vorwärts“ und „Rückwärts“ basiert auf spezifischen Handgesten, die durch die relative Position und den Abstand zwischen Daumen- und Zeigefingerspitze bestimmt werden. Diese Gesten haben nach der Erkennung von „Oben“ und „Unten“ die nächsthöhere Priorität.

Für die Richtung „Vorwärts“  wird eine Geste verwendet, bei der die Hand flach nach vorne ausgestreckt wird, mit gespreizten Fingern (auch bekannt als „Stopp“-Geste, @fig:gestures-forward). Diese Bewegung symbolisiert, dass sich die Drohne vom Benutzer wegbewegen, also vorwärts fliegen, soll. Um die Richtung „Rückwärts“ zu signalisieren, wird die Hand zur Faust geballt und direkt neben dem Kopf positioniert, was bedeutet, dass die Drohne zum Benutzer zurückkehren soll (@fig:gestures-backward)

| ![[gestures_forward.jpeg\|50%]] | ![[gestures_backward.jpeg\|50%]] |
|---|---|
| Geste Vorwärts | Geste Rückwärts |

Die technische Umsetzung erfolgt durch die Messung der Distanz zwischen der Daumenspitze und der Spitze des Zeigefingers. Ein Schwellwert für diesen Abstand wird verwendet, um zwischen den beiden Bewegungsrichtungen zu unterscheiden. Wenn der gemessene Abstand unterhalb eines definierten Werts (*treshold_backward*) liegt, wird „Rückwärts“ erkannt und wenn der Abstand hingegen größer als ein anderer definierter Schwellenwert (*treshold_forward*) ist, wird „Vorwärts“ erkannt. Um die Unterschiedung optimal zu gewährleisten war es auch nötig, die Hand bei „Vorwärts“ näher zum Bildschirm hin zu bewegen, um die Distanz zwischen Zeigefingerspitze und Daumen zu vergrößern und für „Rückwärts“ weiter vom Bildschirm weg zu halten, um besagte Distanz zu verringern.

```python
else:
    thumb_tip = hand_landmarks.landmark[mp_hands.HandLandmark.THUMB_TIP]
    
    # Schwellwerte definieren
    treshold_backward = 0.06
    treshold_forward = 0.2

    # Berechne die Distanz zwischen Daumen und Zeigefinger
    distance = math.sqrt(
        (index_finger_tip.x - thumb_tip.x) ** 2 + (index_finger_tip.y - thumb_tip.y) ** 2)

    if distance < treshold_backward:
        direction = "backward"
    elif distance > treshold_forward:
        direction = "forward"
```

: Erkennung von vorwärts und Rückwärts durch Distanzmessung

## Erkennung von rechts und links

Wenn die Zeigefingerspitze weder in den für „Oben“ und „Unten“ definierten Regionen liegt, noch die Distanz zwischen Daumen- und Zeigefingerspitze außerhalb der festgelegten Schwellenwerte für „Vorwärts“ und „Rückwärts“ ist, bleibt als letzte Möglichkeit die Erkennung der horizontalen Richtungen „Rechts“ und „Links“.

| ![[gestures_left.jpeg\|50%]] | ![[gestures_right.jpeg\|50%]] |
|---|---|
| Geste Links | Geste Rechts |

In diesem Fall wird die horizontale Position (X-Koordinate) der Zeigefingerspitze mit der Daumenspitze verglichen. Wenn die Zeigefingerspitze links von der Daumenspitze liegt (@fig:gestures-left), wird die Richtung „Links“ erkannt. Befindet sich die Zeigefingerspitze hingegen rechts von der Daumenspitze (@fig:gestures-right), wird die Richtung „Rechts“ ausgegeben. Diese Logik stellt sicher, dass die Bewegungen nach links und rechts zuverlässig erkannt werden, wenn keine andere vorrangige Bewegung detektiert wurde.

```python
else:
    if index_finger_tip.x < thumb_tip.x:
        direction = "left"
    elif index_finger_tip.x > thumb_tip.x:
        direction = "right"
    else:
        direction = "stop"
```

: Erkennung von rechts und links durch Zeigefinderspitzenposition

Wenn keine Richtung erkannt wird, gibt das System die Richtung „Stopp“ aus, was der Drohne signalisiert, dass es keine Richtungsänderung gab. Die Drohne verharrt daraufhin in der Luft und bewegt sich nicht weiter. Alle diese Richtungserkennungen werden über die Callback-Funktion an die Hauptanwendung weitergeleitet. Dies geschieht etwa 940 Mal pro Minute, also zwischen 14 und 19 Mal pro Sekunde. Dabei spielt es keine Rolle, welche Geste erkannt wird oder wie oft sich eine Erkennung ändert. Um die Drohne vor einer Überlastung durch zu viele Befehle zu schützen, werden die entsprechenden Gestenerkennungen mit einem Filterfaktor von 15 verarbeitet. Das bedeutet, dass von den 15 Erkennungen pro Sekunde die am häufigsten erkannte Richtung an die Drohne gesendet wird.

Schließlich wird die erkannte Richtung ungefiltert als Text auf dem Bildschirm angezeigt, damit der Spieler eine Rückmeldung erhält und seine Gesten entsprechend anpassen kann, um die Drohne in die gewünschte Richtung zu lenken. Möchte man zurück ins Hauptmenü und eine andere Art der Steuerung wählen, so sorgt das Drücken der Taste „q“ für eine Abbruchbedingung, bei der die Gestenerkennungsschleife unterbrochen wird und man zurück ins Auswahlmenü gelangt.

## Praxiserfahrung
Bei der Abschlusspräsentation zeigte sich, dass die Gestenerkennung nicht nur wie geplant funktionierte, sondern auch für viel Spaß sorgte. Von den etwa zehn Personen, die die Drohne durch den Hindernisparcours steuerten, konnten alle mindestens ein Hindernis erfolgreich überwinden. Für einige war die Steuerung so intuitiv, dass sie den gesamten Parcours schnell meisterten. Andere hingegen hatten Schwierigkeiten, da sie instinktiv den Daumen statt des Zeigefingers verwenden wollten, was auch nach wiederholten Hinweisen nicht besser wurde. Die Erkennung von Rechts, Links, Oben und Unten funktionierte jedoch einwandfrei. Lediglich der Schwellwert für Vorwärts und Rückwärts bereitete gelegentlich Probleme, abhängig von der Handgröße der jeweiligen Person und dem Abstand zum Bildschirm. Hier könnte in Zukunft eine Funktion implementiert werden, die die Handgröße der Nutzer erfasst und die Schwellwerte dynamisch anpasst. Nach ein paar Minuten Übung konnten die entsprechenden Gesten jedoch korrekt ausgeführt werden, weshalb diese Anpassung nicht zwingend erforderlich wäre. Ein weiterer Punkt, der auffiel, war, dass die Geste für „Rechts“, also mit dem rechten Zeigefinger nach rechts zu zeigen, auf Dauer sehr anstrengend wurde. Diese Geste könnte überarbeitet werden, wenn man die Drohne häufiger gestengesteuert fliegen möchte. Insgesamt war die Gestenerkennung die bevorzugte Steuerungsmethode, die allen Anwendern viel Spaß bereitete und das Publikum zum Mitfiebern und Helfen anregte.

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
