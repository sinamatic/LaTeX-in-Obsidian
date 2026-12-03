# Steuerung der Tello Drohne

Nachdem die technischen Spezifikationen der Drohne geklärt und für gut befunden wurden, konnten nur erste Ansätze zur Steuerung gemacht werden.<br>Vorerst haben wir die Stabilität des Flugverhaltens über eine für Handys programmierte App zur Steuerung der Drohne getestet. Hierbei gab es keine Argumente, die gegen eine Verwendung des Modells sprachen.<br>Eine weitere Steuermethode ist die Verwendung der Programmiersprache Scratch. Da diese jedoch für Schüler konzipiert ist und daher über sehr begrenzte Möglichkeiten verfügt, wird für das Projekt zur Steuerung der Drohne die Programmiersprache Python verwendet.

## Bibliothek

Wie schon im vorherigen Kapitel erwähnt, gibt es für die Tello-Drohne weitreichende Python Bibliotheken.
Verwendet wird für das Projekt die Open-Source Bibliothek „DJITelloPy“ von Damià Fuentes Escoté [@DjiTelloPy].<br>
Installiert wird diese Bibliothek über den Kommandozeilenbefehl:

- pip install djitellopy

Für eine Installation, bei der die Bibliothek nach den eigenen Wünschen anpassbar sein soll, benötigt man die Kommandozeilenbefehle:

- git clone https://github.com/damiafuentes/DJITelloPy.git
- cd DJITelloPy
- pip install -e .

<!-- seitenumbruch -->

## Gängige Methoden

Durch die DJITelloPy Bibliothek werden viele Methoden bereitgestellt.<br>
Die wichtigsten sind im Folgenden zusammen mit ihrer Funktion aufgelistet [@TelloDoc].

- DroneVerse = tello.Tello():<br> Instanziierung der Tello Klasse mit dem Namen „DroneVerse“.
- DroneVerse.connect():<br> Wechseln in den SDK Modus - muss vor Steuerbefehlen einmalig aufgerufen werden.
- DroneVerse.takeoff():<br> Zum Starten der Drohne - Drohne fliegt nach oben und hält die Position.
- DroneVerse.move_up(x): Drohne fliegt um „x“ cm nach oben.
- DroneVerse.move_down(x): Drohne fliegt um „x“ cm nach unten.
- DroneVerse.move_forward(x): Drohne fliegt um „x“ cm nach vorne.
- DroneVerse.move_back(x): Drohne fliegt um „x“ cm nach hinten.
- DroneVerse.move_right(x): Drohne fliegt um „x“ cm nach rechts.
- DroneVerse.move_left(x): Drohne fliegt um „x“ cm nach links.
- DroneVerse.rotate_clockwise(x):<br> Drohne rotiert „x“ Grad im Uhrzeigersinn.
- Droneverse.rotate_counter_clockwise(x):<br> Drohne rotiert „x“ Grad gegen den Uhrzeigersinn
- DroneVerse.land():<br> Drohne landet
- DroneVerse.get_battery():<br> Gibt den Akkustand der Drohne als Int in % zurück
- DroneVerse.get_height():<br> Gibt die Höhe als Int in cm zurück

## Tastatur-Steuerung

Nachdem eine funktionierende Gestenerkennung programmiert wurde, bei der für erkannte Gesten ein Tastendruck simuliert wird (siehe Kapitel [[}5PA3 - Interaktive Drohnensteuerung durch Gestenerkennung#Interprozesskommunikation]]), galt es eine Steuerung für die Drohne, basierend auf dem Tastatur-Input, zu realisieren.<br>
Verwendet wurde dafür die Open-Source Bibliothek „pygame“ [@pygame][@pygameWeb].<br>
Benötigt wurden zwei Module:

- TastenErkennung.py
- DrohnenSteuerung.py

```python
import pygame
#Pygame Initialisierung bzw. Tastenerkennung
def init ():
    pygame.init()
    win = pygame.display.set_mode((400,400))

def getKey(keyName):
    ans = False
    for eve in pygame.event.get(): pass
    keyInput = pygame.key.get_pressed()
    myKey = getattr(pygame, 'K_{}'.format(keyName))
    if keyInput[myKey]:
        ans = True
    pygame.display.update()
    return ans
#Ausgabe zur Ueberpruefung der Funktionalitaet
def main():
    if getKey("w"):
        print("Taste w gedrueckt")
    if getKey("s"):
        print("Taste s gedrueckt")

if __name__ == '__main__':
    init()
    while True:
        main()
```

: Modul zur Tastenerkennung - TastenErkennung.py

```python
from djitellopy import tello
from time import sleep
import Tastenerkennung as te

# Initiieren der Tastenerkennung
te.init()
# Instanziierung der Drohne, Verbinden der Drohne und Ausgabe des Batteriestands
droneverse = tello.Tello()
droneverse.connect()
print(droneverse.get_battery)

# Tastenzuweisung
def getKeyboardInput():
    lr, fb, ud, yv = 0, 0, 0, 0
    speed = 50

    if te.getKey("w"):
        ud = speed #hoch
    if te.getKey("s"):
        ud = -speed #runter
    #Platz fuer weitere Tastenzuweisungen
        
    return [lr, fb, ud, yv]

# "Gameloop"
while True:
    vals = getKeyboardInput()
    droneverse.send_rc_control(vals[0], vals[1], vals[2], vals[3])
    sleep(0.05)
```

: Modul zur Steuerung der Drohne - DrohnenSteuerung.py

Damit der repräsentative Code-Ausschnitt übersichtlich bleibt, wurden die Tastenzuweisungen für links und rechts (lr), vorwärts und zurück (fb) und die beiden Rotationsrichtungen (yv) absichtlich weggelassen.<br>
Mithilfe dieser Module lässt sich die Drohne nun über den Tastatur-Input steuern, allerdings galt es noch, den in der Gestenerkennung simulierten Tastendruck an dieses Python Programm zu übergeben. (siehe Kapitel [[}5PA3 - Interaktive Drohnensteuerung durch Gestenerkennung#Interprozesskommunikation]])

<!-- seitenumbruch -->

## Steuerungs-Ablauf

| ![[Flowchart_Drohnensteuerung.png\|scale=0.29]] |
|---|
| Flowchart Ablauf Drohnensteuerung |
