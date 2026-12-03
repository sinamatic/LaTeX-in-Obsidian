# Keyboard Erkennung

(Maximilian Richter)

Neben der Verwendung von Gesten ([[}6PA - Main#Gestenerkennung]]) und OSC-Signalen ([[}6PA - Main#Handyausrichtungserkennung (OSC)]]) um die Drohne zu steuern, galt es auch eine Steuerung über die Tastatur zu realisieren.<br>
Aufgrund der häufigen Verwendung von „W, A, S, D“ als Steuerungmethode bei Videospielen, wurde auch bei der Drohnensteuerung von DRONEVERSE darauf zurückgegriffen.
Es ergab sich die folgende Tastaturbelegung:

- W: Richtung - Forward
- A: Richtung - Left
- S: Richtung - Backward
- D: Richtung - Right
- Q: Abbruch der Erkennungssoftware
- Pfeiltaste Hoch: Richtung - Up
- Pfeiltaste Runter: Richtung - Down

<br>
Weil schon im vorherigen Semester eine unabhängig von anderen Modulen funktionierende Tastatursteuerung umgesetzt wurde, bei der die Bibliothek „PyGame“ [@pygame] als Basis diente, entschieden wir uns auch bei der Implementierung in die Softwarearchitektur ([[}6PA - Main#Softwarearchitektur]]) für dieses Open-Source Modul.
<br>
Im Vergleich zum vorherigen Semester galt es also, der Steuerungseinheit eine Richtung zu übergeben, anstatt direkt einen Steuerungsbefehl auszuführen.<br>
Hierfür wurde die Methode *run_keyboard_detection(direction_callback)* ins Leben gerufen.

<!-- seitenumbruch -->

## Initialisierung
Zunächst wird in dieser Funktion PyGame initialisiert (#1) und verschiedene Anpassungen am Design des Spielfensters werden vorgenommen.<br>
Beispielsweise wird der einheitliche DRONEVERSE Hintergrund geladen und skaliert (#2).<br>
Es werden die Parameter „running “ und „direction“ initialisiert. Running wird dem Boolschen Wert „true“ (#3) zugeordnet, dieser dient als Bedingung für die while-Schleife (Game-Loop).
Die Direction wird zu Beginn auf „none“ gesetzt.
Außerdem wird das Dictionary „keys_pressed“ definiert. Die Schlüssel repräsentatieren die verschiedenen Richtungen und jedem Schlüssel kann der Wert „true“ und „false“ zugeordnet werden.<br>
Vorerst wird der Wert jeder Richtung jedoch auf false gesetzt.

```python
            PyGame.init()     #1
    screen = PyGame.display.set_mode((1792, 1120))
    PyGame.display.set_caption("Keyboard Detection")
    clock = PyGame.time.Clock()
    background_image = PyGame.image.load("images/DSC01497.jpg")      #2
    background_image = PyGame.transform.scale(background_image, (1792, 1120))       #2
    font_large = PyGame.font.SysFont("Arial", 80, bold=True)
    font_small = PyGame.font.SysFont("Arial", 48)
    font_textblock = PyGame.font.SysFont("Arial", 24)

    running = True              #3
    direction = "none"          #4
    keys_pressed = {            #5
        "forward": False,
        "backward": False,
        "left": False,
        "right": False,
        "up": False,
        "down": False
    }
```

: Initialisierung Tastaturerkennung

<!-- seitenumbruch -->

## Handling der KeyDown-Events
Um bei Tastendruck eine Richtung an die Drohne zu übergeben, werden die KeyDown-Events der PyGame Bibliothek verwendet.
In der folgenden while-Schleife wird bei KeyDown-Events (Taste wurde gedrückt) die entsprechende Richtungsvariable auf true gesetzt(#1), danach wird diese Richtungsvariable als Direction festgelegt(#2).
Beim Aufruf des „PyGame.QUIT-Events“ (Standardmäßig Taste „Q“) wird die Tastaturerkennung beendet(#3).
Zum Schluss findet ein Direction-Callback statt, der die Richtung der TelloDroneControl Klasse übergibt(#4).

```python

    while running:
        for event in PyGame.event.get():
            if event.type == PyGame.QUIT:               #3
                PyGame.quit()
                sys.exit()
            if event.type == PyGame.KEYDOWN:
                if event.key == PyGame.K_w:
                    keys_pressed["forward"] = True      #1
                    direction = "forward"               #2
                elif event.key == PyGame.K_s:
                    keys_pressed["backward"] = True     #1
                    direction = "backward"              #2
                direction_callback(direction)           #4
```

: Initialisierung Tastaturerkennung

<!-- seitenumbruch -->

## Handling der KeyUp-Events
Damit die Drohne nicht endlos weiterfliegt muss in der Tastaturerkennung die stop-Methode der TelloDroneControl ([[}6PA - Main#Tello Dronecontrol]]) Klasse aufgerufen werden.
Hierfür wurden die KeyUp-Events (Taste losgelassen) die logischerweise zwangsläufig nach dem Drücken einer Taste auftreten, verwendet.<br>
Sobald eine Taste losgelassen wurde, wird die entsprechende Richtungsvariable auf „false“ gesetzt (#1) und die direction auf „stop“ (#2).<br>
Am Ende findet wieder der Direction- Callback statt, der die Richtung an den Drone-Controller weitergibt (#3).

```python
            if event.type == PyGame.KEYUP:
                if event.key == PyGame.K_w:
                    keys_pressed["forward"] = False     #1
                    direction = "stop"                  #2
                elif event.key == PyGame.K_s:
                    keys_pressed["backward"] = False    #1
                    direction = "stop"                  #2
                direction_callback(direction)           #3
```

: Initialisierung Tastaturerkennung
