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
