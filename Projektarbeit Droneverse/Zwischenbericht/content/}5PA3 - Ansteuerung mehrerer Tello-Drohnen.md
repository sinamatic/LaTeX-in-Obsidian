# Ansteuerung mehrerer Tello-Drohnen

(Lisa Berbig)

Das Ziel am Ende dieser Projektarbeit ist es nicht nur eine, sondern mehrere Drohnen gleichzeitig fliegen zu lassen und steuern zu können. Um die Drohnen untereinander zu koordinieren, ist es notwendig, alle gemeinsam über einen Computer zu steuern.

Mehrere gleichzeitig in der Luft fliegende Drohnen werden im Folgenden auch als Drohnenschwarm bezeichnet.
## Problembeschreibung
Wie bereits im Kapitel [[}5PA3 - Technische Komponenten der Tello Drohne#Netzwerkchip]] erläutert, wird die Tello-Drohne über WLAN mit dem Computer, der sie steuert, verbunden. Jede Tello-Drohne baut dafür ihr eigenes WLAN-Netzwerk auf, mit dem man sich dann mit einem WLAN fähigem Gerät verbindet, um sie zu steuern. Da ein Computer sich jedoch normalerweise nur mit einem WLAN-Netzwerk gleichzeitig verbinden kann, können nicht einfach so zwei oder mehrere Drohnen mit einem Computer verbunden werden.

Es musste also eine Lösung gefunden werden, die es erlaubt, mehrere Drohnen über einen Computer zu steuern. Dazu wurden verschiedene Lösungsansätze betrachtet, welche im Folgenden genauer erläutert werden sollen.
## Lösungsansatz 1: Zusammenführen der WLAN-Netzwerke
Bereits zu Beginn der Recherche zu diesem Thema war klar, dass es sinnvoll wäre, alle Drohnen in einem gemeinsamen Netzwerk zu haben.

Da die Drohnen jedoch alle ihre eigenen Netzwerke aufbauen, müsste man diese auf irgendeine Weise in einem übergeordneten Netzwerk zusammenfassen. Dies führte zunächst einmal zu der Frage, ob das technisch überhaupt möglich ist. Dass im späteren Verlauf meiner Recherche eine viel einfachere Lösung gefunden werden würde, die es erlaubt, alle Drohnen in einem Netzwerk zu haben, war zu diesem Zeitpunkt noch nicht absehbar.

Zwischen Drohne und Computer muss in beide Richtungen kommuniziert werden können, also genügt es nicht nur die Netzwerke der Drohnen zusammenzufassen, sondern sie müssen auch verwaltet werden, um die Drohnen von diesem zentralen Netzwerk ausgehend auch einzeln ansteuern zu können. Die Recherche nach solch einer Lösung verlief nicht sehr erfolgreich, weshalb schon bald andere Möglichkeiten in Betracht gezogen wurden.

## Lösungsansatz 2: Promiscuous-Modus
Von Professor Hopf wurde im späteren Verlauf des Semesters vorgeschlagen, es mit dem Promiscuous-Modus zu versuchen.
Der Promiscuous-Modus ermöglicht es, sich mit mehreren WLAN-Netzwerken zeitgleich zu verbinden. So könnte also ein Computer mit den Netzwerken mehrere Drohnen auf einmal verbunden werden.
Da sich mit dieser Lösungsidee, wie bereits erwähnt, erst gegen Ende des Semesters beschäftigten und kurz darauf auch eine noch bessere Lösung gefunden wurde, wurde dieser Ansatz nicht lange weiter verfolgt.
## Lösungsansatz 3: ESP32
Die weitere Recherche nach einer Möglichkeit, mehrere Tello-Drohnen gleichzeitig zu steuern, führte zu einer Lösung, die die Drohnen mit mehreren ESP32 steuert.

Der ESP32, im Folgenden auch ESP genannt, ist ein Mikrocontroller, der für verschiedenste IoT-Anwendungen genutzt werden kann. Über USB an einen Computer angeschlossen, bietet er verschiedenste Peripherieschnittstellen, wie beispielsweise WLAN, Bluetooth und diverse Analog-digital-Umsetzer. Für unser Projekt stand uns das ESP32 NodeMCU Development Board auf Basis des ESP-WROOM-32 Chipsatzes zur Verfügung. [@ESP] [@ESPDatenblatt]

Um einen Drohnenschwarm zu steuern, benötigt man für jede Drohne einen ESP, welche man dann über USB an steuernden Computer anschließen kann. In dem Python-Programm zur Drohnensteuerung weißt man dann jeder Drohne einen ESP zu, über welchen man diese dann ansteuern kann.

Im Internet konnte ein GIT-Repository gefunden werden, welches das bereits implementierte. Also sollte dieses zunächst einmal ausprobiert werden. [@ESPDrohnensteuerung]

Um dieses Programm mit unserer Drohne und unserem ESP zu verwenden, muss in der ESPTelloCLI.py der serial port Name des ESP32 und die SSID der Tello-Drohne einzutragen werden.

Anschließend sollte es möglich sein, die Drohne über den ESP zu steuern. Bei der Ausführung des Programmes wurde jedoch die Exception „connect failed“ geworfen.
Durch Debugging des Codes konnte herausgefunden werden, dass dies in der swarm.py in Zeile 42 passiert, nachdem der connect-Befehl aus der tello.py aufgerufen wurde. Was genau der Grund dafür ist, konnte auch nach längerer Recherche nicht herausgefunden werden. Die Verbindung zwischen Computer und ESP funktioniert problemlos (der ESP blinkt beim Ausführen des Programmes kurz auf), jedoch scheitert es an der Verbindung zwischen dem ESP und der Drohne.

Nachdem zu diesem Zeitpunkt erfolglos einige Zeit in die Steuerung der Drohne mit dem ESP investiert wurde, wurde nach einem anderen Lösungsansatz gesucht.

## Lösungsansatz 4: Drohnen in ein externes Netzwerk aufnehmen
Nachdem sich der ESP als kein optimaler Ansatz herausstellte, konnte nach weiterer Recherche noch eine weitere Möglichkeit zur Lösung des Problems gefunden werden.

Die EDU-Version der Tello-Drohne, welche uns für unsere Projektarbeit zur Verfügung gestellt wurde, besitzt die Funktion, sich mit einem bereits vorhandenen Netzwerk zu verbinden, anstatt ihr eigenes Netzwerk aufzubauen.[@TelloDoc] Da dies ausschließlich bei der Tello EDU möglich ist, hatte ich diese Funktion zu Beginn der Recherche nicht gefunden.

Diese Funktion der Drohne ermöglicht es also, sowohl mehre Drohnen, also auch den Computer, der die Drohnen steuert, in unser eigenes Netzwerk aufzunehmen und somit alle Komponenten der Drohnensteuerung in einem gemeinsamen Netzwerk zu haben.

Das bietet nicht nur den Vorteil, dass nicht mehr mehrere verschiedene Netzwerke koordiniert werden müssen, sondern auch, dass die Drohnen selbst kein Netzwerk mehr aufbauen müssen. Denn dadurch, dass die Drohnen jetzt nur noch ein Client in einem anderen Netzwerk sind, anstatt selbst ein Netzwerk aufzubauen, sollte sich auch ihre Akkulaufzeit etwas verbessern.

Dieses Semester gab es außerdem das Problem, dass bei zu vielen WLAN-fähigen Geräten im Raum die 2,4 GHz Frequenz, auf der die Drohne kommuniziert, zu sehr ausgelastet ist und das Signal der Drohne dadurch zu schwach war (vgl. [[}5PA3 - Technische Komponenten der Tello Drohne#Netzwerkchip]]). Wenn zukünftig aber das Netzwerk nicht mehr über die Drohne, sondern über einen Router aufgebaut wird, kann durch die Wahl eines stärkeren Routers unser Netzwerk besser gegen andere Endgeräte im Raum ankommen.

## Fazit zur Steuerung mehrere Drohnen
Schließlich hat sich der 4. Lösungsansatz als der für dieses Projekt sinnvollste und am besten umsetzbare herausgestellt. Nicht nur ist dies die übersichtlichste und aufwandsärmste Lösung, sie bietet außerdem den Vorteil, dass eine leichte Verbesserung der Akkulaufzeit zu erwarten ist und das Problem der instabilen Verbindung zwischen Drohen und Computer durch einen stärkeren Router verhindert werden kann.

Für das nächste Semester ist also geplant, an dieser Lösungsidee weiterzuarbeiten, diese praktisch zu testen und zu optimieren.
