# Tello Dronecontrol

(Maximilian Richter)

Auch dieses Semester wurde für die Steuerung der Tello Drohne die Bibliothek „DJITelloPy“ von Damià Fuentes Escoté verwendet [@DjiTelloPy].<br>
Diese wird über den Kommandozeilenbefehl, *pip install djitellopy* installiert.
<br>
<br>
Wie schon im Zwischenstand des Wintersemesters erwähnt, war es das Ziel eine geschwindigkeitsbasierte Steuerung zu entwickeln.<br>
Daher konnte auf die „move-Methoden“ aus dem letzten Semester nicht mehr zurückgegriffen werden.<br>
Die folgenden Funktionen aus der Tello-Bibliothek wurden für die finale Version von DRONEVERSE verwendet [@TelloDoc].

- Drone = tello.Tello():<br> Instanziierung der Tello Klasse mit dem Namen „Drone“.
- Drone.connect():<br> Wechseln in den SDK Modus - muss vor Steuerbefehlen einmalig aufgerufen werden.
- Drone.takeoff():<br> Die Drohne hebt ab und hält die Position
- Drone.send_rc_control(x, y, z, t)<br> Beschleunigt die Drohne in/um vier Achsen:
    - x = Geschwindigkeit nach links|rechts
    - y = Geschwindigkeit nach vorne|zurück
    - z = Geschwindigkeit nach oben|unten
    - t = Geschwindigkeit der Drehung um die Eigene Achse
- Drone.land():<br> Die Drohne landet.

<!-- seitenumbruch -->

Um das Steuerungsmodul in die Softwarearchitektur einzugliedern, wurde eine Klasse „TelloDroneController“ erstellt, über dessen Methoden Steuerungsbefehle an die Tello Drohne übergeben werden.
## Initialisierung
Zunächst wird in der Klasse eine Methode zur Initialisierung der Drohnensteuerung benötigt.<br>
In dieser Methode wird eine Instanz der importierten Tello-Klasse aus der DJITelloPy-Bibliothek erstellt (#1).<br>
Anschließend werden die Variablen für die 4 gerichteten Geschwindigkeiten deklariert und auf 0 gesetzt (#2), die Drohne wird mit dem Computer, der das Programm verwendet verbunden (#3) und bekommt danach den Befehl abzuheben (#4).<br>
Außerdem wird noch eine übergeordnete Geschwindigkeitsvariable deklariert (#5), welche an die vier gerichteten Geschwindigkeiten übergeben werden soll, um für ein Umstellen der Drohnengeschwindigkeit nur eine Variable ändern zu müssen.

```python
def __init__(self):
    self.drone = Tello()            #1
    print("Drone initialized.")

    self.speed_left_right = 0       #2
    self.speed_up_down = 0  
    self.speed_forward_back = 0  
    self.yaw_speed = 0  

    self.drone.connect()            #3
    print("Drone connected.")

    self.takeoff()                  #4

    self.speed = 30                 #5
```

: Initialisierung TelloDroneControl

<!-- seitenumbruch -->

## Übergabe-Methode

Für das Senden der Steuerungsbefehle, anhand der 4 gerichteten Geschwindigkeiten wird die oben erwähnte Methode send_rc_control(x,y,z,t) benötigt.

```python
def update_movement(self): 
        self.drone.send_rc_control(
            self.speed_left_right,
            self.speed_forward_back,
            self.speed_up_down,
            self.yaw_speed,
        )
```

: TelloDroneControl Übergabe-Methode

Um potenzielle Verwirrung bei der Steuerung per Gesten ([[}6PA - Main#Gestenerkennung]]) in einem dunklen Raum zu vermeiden entschieden wir uns dafür die Drehung bei den verschiedenen Erkennungsmodulen wegzulassen. In der Steuerung ist die Drehung der Vollständigkeit halber trotzdem implementiert, der Wert wird jedoch nicht verändert.

## Richtungs-Methoden

Um den verschiedenen Geschwindigkeitswerten Richtungen zuzuordnen, wurden entsprechende Methoden implementiert.<br>
In diesen wird die jeweils betroffene Geschwindigkeit auf den zuvor in der Initialisierung festgelegten Wert der übergeordneten Geschwindigkeitsvariable festgesetzt, wobei
ein Umdrehen der Vorzeichen dabei eine Richtungsänderung um 180° auf der zugehörigen Achse bewirkt.<br>
Anschließend wird die Übergabe Methode aufgerufen, woraufhin die Drohne in die entsprechende Richtung fliegt.

<!-- seitenumbruch -->

```python
    def up(self):
        self.speed_up_down = self.speed
        self.update_movement()
        print("Tello: Up")

    def down(self):
        self.speed_up_down = -self.speed
        self.update_movement()
        print("Tello: Down")
```

: TelloDroneControl Richtungs-Methoden

Neben den Funktionen für die verschiendenen Richtungen gibt es zusätzlich noch eine stop-Funktion, in der alle Geschwindigkeitswerte auf 0 gesetzt werden.
Sie wird an bestimmten Stellen aufgerufen damit die Drohne nicht endlos weiterfliegt:

- Gestenerkennung: Aufruf wenn keine Geste erkannt wird
- Tastaturerkennung: Aufruf beim KeyUp-Event (Taste wird losgelassen)
- OSC-Erkennung: Aufruf wenn kein OSC Steuerungssignal empfangen wird

Außerdem besitzt die Klasse TelloDroneController noch eine Methode zum landen der Drohne, welche aufgerufen wird sobald die Erkennungssoftware beendet wird.

```python
    def land(self):
        self.drone.land()
        print("Tello: landing")
```

: TelloDroneControl Lande-Methode
