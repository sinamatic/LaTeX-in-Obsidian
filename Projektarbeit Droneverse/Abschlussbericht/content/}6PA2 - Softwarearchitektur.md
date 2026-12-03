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
