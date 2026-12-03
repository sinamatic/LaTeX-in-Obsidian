# Steuerung der Tello Drohne

(Maximilian Richter)

Vorerst wurde die Ansteuerung der Tello Drohne über Methoden, die aus der `DJITelloPy`-Bibliothek importiert wurden, umgesetzt. Hierbei ist die Drohne nach dem Erkennen eines Steuerungsbefehls um einen Wert `x` in die entsprechende Richtung geflogen (z.B.: `drone.move_up(x)` – Drohne fliegt um `x` cm nach oben).

Mit dieser Steuerungsmethode ist eine auf Gesten basierte Echtzeitsteuerung, wie wir unter anderem bei der Zwischenpräsentation festgestellt haben, eher schwierig zu bedienen.

Aus diesem Grund wurde für das folgende Semester eine Methode verwendet, bei der vier verschiedene Geschwindigkeiten an die Drohne übergeben werden, welche vorgeben, in welche Richtung die Drohne fliegt.
