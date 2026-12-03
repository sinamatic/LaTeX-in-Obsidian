# Kollisionsverhinderung

(Lisa Berbig)

Drohnen sind Objekte, welche sich eigenständig in der Luft bewegen und stellen dadurch prinzipiell erst einmal eine Gefahr dar. Um diese möglichst gering zu halten, ist es wichtig, mögliche Kollisionen einer Drohne mit ihrer Umgebung oder einer anderen Drohne frühzeitig zu erkennen und somit verhindern zu können.
## Kollisionsverhinderung mit der Umwelt
Um sicherzustellen, dass die Drohnen nicht mit den Besuchern unserer Installation zusammenstoßen, wird der Flugbereich der Drohnen zunächst einmal mit einem Netz abgegrenzt.
Dadurch ist dann auch der Flugbereich der Drohnen begrenzt, was auch eine Kollisionsverhinderung mit der restlichen Umwelt erleichtert.

Durch das Festlegen eines festen Startpunktes für jede Drohne kann nachvollzogen werden, wo im Raum sich die Drohne befindet. Mit Hilfe des Protokolls der Gestensteuerung kann man dann berechnen, wo sich die Drohne im Raum befindet.

Außerdem hat die Tello-Drohne einen eingebauten Höhensensor, durch den zusätzlich auch noch die Höhe der Drohnen bekannt ist (vgl. [[}5PA3 - Technische Komponenten der Tello Drohne#Barometer]]).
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
