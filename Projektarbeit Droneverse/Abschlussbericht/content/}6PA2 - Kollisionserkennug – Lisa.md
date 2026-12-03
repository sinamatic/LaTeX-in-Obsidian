# Kollisionserkennug

(Lisa Berbig)

## Notwendigkeit einer Kollisionserkennung
Da die Steuerung einer Drohne über Gesten ([[}6PA - Main#Gestenerkennung]]) für die meisten Menschen neu und ungewohnt ist, wird die Drohne anfangs noch nicht ganz sicher gesteuert. Dadurch kann es leicht passieren, dass die Drohne nicht genauso fliegt wie gewollt und aus dem Flugbereich hinausfliegt.
Um zu verhindern, dass die Drohne deshalb außerhalb der Flugzone Schaden anrichten kann, wurde eine Kollisionserkennung in das Projekt integriert. Diese sorgt dafür, dass die Drohne nicht aus dem Bereich des Parcours hinausfliegen kann. Somit soll in unserem Fall eine Kollision mit der Wand oder dem Netz, das die Zuschauer zusätzlich vor der Drohne schützt, verhindert werden.

## Differenzbild zur Positionsbestimmung der Drohne
Für die ursprüngliche Idee, die Position der Drohne anhand der Farbe ihres Ballons zu erkennen, konnte dieses Semester eine bessere Lösung gefunden werden. Da es mit nur einer Drohne gleichzeitig im Parcours nicht mehr notwendig ist, zwischen mehreren Drohnen unterscheiden zu können, stellte sich die Verwendung von Differenzbildern als eine bessere Lösung heraus.

Die Kollisionserkennung ist, wie auch der Rest des Projekts in Python implementiert und verwendet OpenCV als Bibliothek zur Bildverarbeitung.

Der Parcour wird mit einer Kamera von unten gefilmt und der Videostream in das Python-Programm eingelesen. In einer While-Schleife werden die Frames nacheinander in Graustufen umgewandelt, mit dem vorherigen Frame verglichen, daraus ein Differenzbild erzeugt und dieses schließlich in ein Binärbild umgewandelt. Dadurch entsteht ein schwarzes Bild mit weißen Pixeln an den Stellen, an denen sich etwas im Bild bewegt.
Da der Parcour statisch ist und sich nur die Drohne darin bewegt, zeigen die weißen Pixel die Position der Drohne an.

```python
gray = cv2.cvtColor(cropped_frame, cv2.COLOR_BGR2GRAY)
if old_frame is not None:
    diff = cv2.absdiff(old_frame, gray)
    _, bin_diff = cv2.threshold(diff, 100, 255, cv2.THRESH_BINARY)
    cv2.imshow("diff_frame", bin_diff)
```

: Berechnung eines binären Differenzbildes 

## Erkennung der Drohne in den Randbereichen
Anhand der weißen Pixel im Bild kann also nun erkannt werden, wo sich die Drohne befindet. Durch einen Margin kann die Breite des Randbereiches festgelegt werden. Wenn sich nun weiße Pixel in diesem Bereich befinden, wird dies erkannt. Dabei kann auch unterschieden werden, ob sich die Drohne oben, unten, rechts oder links im Bild in einem Gefahrenbereich befindet.

```python
top_margin = bin_diff[:margin_size, :]
bottom_margin = bin_diff[-margin_size:, :]
left_margin = bin_diff[:, :margin_size]
right_margin = bin_diff[:, -margin_size:]

top_has_white = np.any(top_margin == 255)
bottom_has_white = np.any(bottom_margin == 255)
left_has_white = np.any(left_margin == 255)
right_has_white = np.any(right_margin == 255)
```

: Erkennung von weißen Pixeln in den Randbereichen

## Eingreifen in die Drohnensteuerung
Um nun auch verhindern zu können, dass die Drohne dann auch nicht weiter in die Richtung fliegt, muss die Kollisionserkennung in die Drohnensteuerung eingreifen. Dafür sollte eine Variable an die Drohnensteuerung übergeben werden, die über die Gefahrensituation informiert. Diese Variable sollte mitteilen, wo sich die Drohne in einem Randbereich befindet und die Bewegung der Drohne in diese Richtung blockieren.

## Problem bei der Integration in der Drohnensteuerung
Es stellte sich jedoch als Problem heraus, dass die Gestenerkennung ([[}6PA - Main#Gestenerkennung]]) und die Kollisionserkennung nicht gleichzeitig auf einem Computer laufen können. Denn beide greifen auf Kameras zu – die Gestenerkennung auf die Webcam und die Kollisionserkennung auf einen über USB angeschlossene Kamera. Es konnte jedoch nicht auf beide Kameras gleichzeitig zugegriffen werden. Die Kollisionserkennung wurde erst dann aktiv, wenn die Gestenerkennung beendet wurde.

## Lösungsansätze zur Integration in die Drohnensteuerung
Um dieses Problem zu lösen, wurden verschiedene Ansätze verfolgt. Der erste Versuch bestand darin, mithilfe von Threading, Kollisionserkennung und Gestenerkennung parallel laufen zu lassen. Dies funktionierte jedoch aufgrund des Global Interpreter Locks von Python nicht [@interpreterlock]. Dieser verhindert, dass in Python mehrere Threads gleichzeitig ausgeführt werden. Ein weiterer Versuch, das Problem mithilfe von Multiprocessing zu lösen, schlug ebenfalls fehl. Das Betriebssystem scheint die Verwendung von zwei Kameras zu blockieren.

Schließlich wurde sich dafür entschieden, Kollisionserkennung und Drohnensteuerung auf zwei unterschiedlichen Computern laufen zu lassen und die Gefahrenmeldungen der Kollisionserkennung mit OSC über unser Netzwerk an den Computer mit der Drohnensteuerung zu übermitteln.

Hierfür wurden mit `sendCollision.py` und `receiveCollision.py` ein OSC-Client und OSC-Server implementiert, welche die Kollisionsinformationen übermitteln sollen. Befindet sich die Drohne nun zum Beispiel auf der linken Seite des Bildes im Gefahrenbereich, wird `runSendCollision(„left“)` aus `sendCollision.py` aufgerufen, welches nun eine Warnung an den Computer der Drohnensteuerung schickt, mit der Information wo der Gefahrenbereich ist, also in diesem Fall links.

```python
if top_has_white:
    print("Gefahrbereich vorne")
    sendCollision.run_send_collsion('forward')

elif bottom_has_white:
    print("Gefahrbereich hinten")
    sendCollision.run_send_collsion('backward')

elif left_has_white:
    print("Gefahrbereich links")
    sendCollision.run_send_collsion('left')

elif right_has_white:
    print("Gefahrbereich rechts")
    sendCollision.run_send_collsion('right')
```

: Aufruf von sendCollision.py in CollisionDetection.py

## Verwendung einer 360° Kamera als 180° Kamera
Die Kamera für die Kollisionserkennung muss den gesamten Bereich des Parcours aufnehmen können. Um etwas mehr Abstand zwischen der Kamera und dem Parcours zu erzeugen und somit möglichst viel vom Parcours ins Bild zu bekommen, filmt die Kamera diesen von unten. Trotzdem reichte die Brennweite der Handykamera, welche anfangs dafür verwendet wurde, nicht aus.

Um ein weitwinkligeres Bild zu erhalten, das den kompletten Parcours abbildet, wurden Weitwinkellinsen für das Handy verwendet. Damit war schon ein größerer Teil des Parcours im Bild, die Brennweite war jedoch immer noch nicht weitwinklig genug.

Dieses Problem konnte schließlich durch eine 360° Kamera gelöst werden. In diesem Projekt wurde die Ricoh Theta V verwendet. Diese kann per USB mit dem Computer verbunden werden. Wichtig ist hierbei, dass auch ein Kabel verwendet wird, das Daten übertragen kann. Das mitgelieferte Kabel der Kamera konnte das nicht und sorgte deshalb anfangs für Probleme.

Das Bild der 360° Kamera besteht aus einem quadratischen Bild der einen Linse, an dessen Rand rechts und links jeweils die Hälfte des Bildes der anderen Linse angehängt werden (vgl. @fig:360kamera-ganz). Für die Kollisionserkennung soll die 360° Kamera als 180° Kamera verwendet werden. Dafür genügt es, nur das Bild Linse zu verwenden, die das ganze quadratische Bild aufnimmt, zu verwenden. Die Kamera wurde also mit dieser Linse nach oben zeigend auf den Boden in die Mitte des Parcours gelegt und mit dem Computer verbunden.

| ![[360Kamera_ganz.jpg\|100%]] |
|---|
| Bild der 360° Kamera |

Im Programmcode wird nun das 360° Bild an den Seiten zugeschnitten, sodass nur noch das quadratische Bild der nach oben zeigenden Linse übrig bleibt. Dadurch erhält man ein 180° Bild, welches den gesamten Raum abbildet.

Da allerdings nur der Parcours und nicht auch die Zuschauer außerhalb davon auf dem Bild der Kamera sein und als Bewegung erkannt werden sollen, wurde das 180° Bild schließlich noch auf den Bereich des Parcours zugeschnitten.

## Kollision bei der Projektpräsentation
Am Projekttag trat das Problem auf, dass die Drohne nur schwer ihre Position in der Luft halten konnte. Das hat dazu geführt, dass die Drohne mehrmals in das Netz geflogen ist. Das kann durch die Kollisionserkennung jedoch nicht verhindert werden. Die Kollisionserkennung verhindert nur, dass die Drohne, wenn sie zu nahe an einem Rand des Parcours ist, nicht weiter in diese Richtung fliegen kann.

Um die Kollision mit dem Netz am Projekttag zu verhindern, hätte die Drohne aktiv in die entgegengesetzte Richtung gesteuert werden müssen, sobald sie zu nahe am Rand ist. Das wäre jedoch mit den Tello Drohen nicht umsetzbar gewesen, da man dafür wissen müsste, wie schnell die Drohne unvorhergesehen in Richtung des Netzes steuert. Da die Tellos jedoch keine Beschleunigungs- und Richtungssensoren haben, welche so etwas messen könnten, und auch die Latenz, diese Daten zu übermitteln, zu verarbeiten und die entsprechenden Steuerungsbefehle wieder an die Drohne zu schicken, zu groß wäre, konnte das im Rahmen dieses Projekts leider nicht verhindert werden.

## Fazit zur Kollisionserkennung
Mit den Differenzbildern konnte eine effiziente Lösung gefunden werden um die Position der Drohne zu bestimmen. Die Verwendung der 360° Kamera als 180° Kamera ermöglichte es, den kompletten Parcours zu überwachen und wird bestimmt auch in weiteren studentischen Projekten Verwendung finden.

Insgesamt konnte die Kollisionserkennung maßgeblich zur Sicherheit bei der Präsentation beitragen. Sie stellte nicht nur sicher, dass das Publikum vor der Drohne geschützt wird, sondern konnte den Besuchern, welche die Drohne steuerten, Angst vor anfänglichen Fehlern nehmen.
