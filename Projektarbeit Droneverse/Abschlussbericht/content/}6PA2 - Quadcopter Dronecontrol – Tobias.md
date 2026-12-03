# Quadcopter Dronecontrol

(Tobias Schwarz)

Als weitere Option neben den Tello Drohnen kann man mithilfe des Quadcoptermoduls auch die Luftschiffe steuern. Im letzten Semester war die Steuerung eben jener nur per mitgelieferten Controller möglich, doch nun wurde die Steuerung des ESP mit in die Softwarearchitektur aufgenommen.
Hierbei verlief die Implementierung parallel zu den Tello Drohnen, mit einem einzigen Unterschied in der Richtungsmethode und der Verwendung der „Telnetlib“-Bibliothek.
Es werden hier per Telnet Verbindung die einzelnen Buchstaben bzw. Befehle an das Luftschiff gesendet. In folgenden Beispiel wird beim Befehl für „rechts“ der String „d“ versendet, bei „vorwärts“ ein „w“ – basierend auf der verbreiteten WASD-Steuerung für Tastatur ([[}6PA - Main#Keyboard Erkennung]]). Die Verarbeitung der empfangenen Befehle erfolgt auf dem ESP ([[}6PA2 - Quadcopter Dronecontrol – Tobias#ESP32-Versuche]]).

```python
def right(self):                
        tn.write("d".encode('ascii') + b"\n") 
        print("Quad: Right")

    def forward(self):
        tn.write("w".encode('ascii') + b"\n") 
        print("Quad: Forward")
```

: Telnet Richtungsanweisung

Die Telnet-Verbindung muss anfangs initialisiert werden. Dabei werden Host-Netzwerk und Port angegeben und damit ein Verbindungsversuch mit dem Telnet-Server auf dem ESP gestartet.

```python
import telnetlib

HOST = "192.168.43.133" 
PORT = 23  
print("Connecting to Telnet server...")
tn = telnetlib.Telnet(HOST, PORT) # Verbindung zum Telnet-Server herstellen
if not telnetlib.Telnet: print("Telnet-Verbindung konnte nicht hergestellt werden.")
```

: Telnet Initialisierung

# Quadcopter Hardware

(Tobias Schwarz)

Die Quadcopter wurden nicht nur als Steuermethode eingefügt, sondern mussten auch Hardwareseitig umgebaut werden (was bei den Tello Drohnen nicht der Fall war). Die ursprüngliche Aufgabe war es die Quadcopter per Laptop ansteuern zu können. Sollte dies funktionieren, kann gezeigt werden, dass das System zur interaktiven Steuerung auch auf unterschiedlicher Hardware angewandt werden kann.

Im Folgenden werden die Herangehensweise, Probleme, Lösungen und Kompromisse innerhalb des Projektjahres dargestellt.

## Erste Ideen
Zu Beginn ging es darum mit den Quadcoptern zu arbeiten. Diese wurden von Prof. Lano gestellt und waren nur 4,5 x 4,5 cm groß. Sie waren lange Zeit die kleinsten Drohnen der Welt, wurden jedoch von der Skeye Pico Drohne (2,2 x 2,2 cm) abgelöst. Die Cheerson-Drohnen sind in verschiedenen Farben erhältlich, wiegen rund 90 Gramm und kosten – je nach Verkäufer – pro Stück ca. 20 €. Die Recherche zeigte, dass es zwei Versionen von ihnen gibt: die einen haben eine rote, die anderen eine blaue Platine, die sich nur im Aufbau und in der Anordnung der einzelnen Komponenten unterscheiden – der Grund hierfür ist bislang nicht bekannt. Auch wenn das zu Beginn nicht wichtig erscheint, so hat sich dieser Unterschied im weiteren Verlauf doch auf einzelne Ideen bzw. Herangehensweisen ausgewirkt. Die Kommunikation zwischen Controller und der Drohne basiert auf dem 2.4 GHz Frequenzband und findet erst nach einem manuellen Verbindungsaufbau statt. Falls (wie es hier der Fall war) mehrere Cheerson Quadcopter der gleichen Bauart vorliegen, ist es egal welchen Controller man zum Steuern verwendet, da vor jedem Start der Drohne die beiden Parteien erst synchronisiert und verbunden werden müssen. Wenn die Drohne verbunden ist, hält der Akku für ca. 3-4 Minuten im Dauerbetrieb, bis er wieder geladen werden muss.

Um die Aufgabenstellung des Steuerns per Laptop anzugehen, war die erste Idee die Drohnen zu flashen, also den internen Speicher zu löschen und einen eigenen Code darauf zu laden. Dies hätte jedoch zu Folge, dass die Drohnen für weitere Projekte unbrauchbar wären, weshalb dieser Ansatz schnell verworfen wurde. Daraufhin kam die Idee auf, Transceiver-Module zu verwenden, genauer die gut dokumentierten [nRF24](https://wolles-elektronikkiste.de/nrf24l01-2-4-ghz-funkmodule) Module. Diese können sehr einfach via Arduino und ähnlichen Plattformen angesprochen werden. Ziel hierbei war es die Verbindung zwischen Controller und Quadcopter zu analysieren, kopieren und dadurch selbstständig nachbauen zu können. Doch schon der erste Schritt, dem Analysieren, ist gescheitert. Das Frequenzband ließ sich zwar auslesen, jedoch konnten keinen inhaltlichen Daten daraus entnommen werden, da die Interpretation der einzelnen Bits nicht ohne weitere Hilfe möglich war. Die letzte Möglichkeit wäre Reverse Engineering, bei dem man versucht aus bestehenden Systemen Informationen zu extrahieren oder Rückschlüsse auf einzelne Teile zu ziehen. Das hätte jedoch den (zeitlichen) Rahmen gesprengt.

Es wurde daraufhin beschlossen, zunächst den originalen Controller als Steuerungsinstrument zu verwenden und ein anderes wichtiges Ziel wurde verfolgt: den Bau eines kleinen interaktiven Luftschiffs.

## Das Luftschiff

| ![[_attachments/droneverse_abschlussbericht/instapost_mediaEngierring.jpeg\|7cm]] |
|---|
| Luftschiff bei Zwischenpräsentationen |

Anfangs gab Prof. Lano verschiedene Inspirationen für das Projekt in Form von Bildern und Videos. Hierbei kam vor allem das Luftschiff (zu engl. Blimp) des Channels „[FliteTest](https://www.youtube.com/watch?v=NXb11NqYD-s)“ zur Geltung. Dann ging es darum auch etwas Ähnliches zu kreieren: Der Cheerson Quadcopter wurde auseinandergebaut, die Kabel der Motoren verlängert, um diese neu zu positionieren, ein Gehäuse aus MakerFoam wurde gebaut und das ganze an mehrere Heliumballons gehangen, damit genug Auftrieb entsteht. Der Auftrieb war ein elementarer Bestandteil dieses Luftschiffs: Es sollte nämlich nicht selbstständig nach oben fliegen, sondern von alleine langsam aber stetig zu Boden sinken. Was im ersten Moment vielleicht unlogisch erschient, ist aber vor dem Hintergrund entstanden, dass man dadurch eine vereinfachte Steuerung hat. Das „hoch“ fliegen konnte man nun durch Einschalten der Rotoren, welche nach oben gerichtet waren, erlangen - das „runter“ fliegen durch einfaches Ausschalten dieser.

Damit bestand ein Proof-of-Concept: Es war ein voll flugfähiges Luftschiff, das nach vorn, hoch und runter fliegen und sich nach links und rechts drehen konnte. Das Ganze war, wie eingangs erwähnt, noch mit dem originalen Controller verwendbar, doch darauf konnte nun weiter aufgebaut werden.

## ESP32-Versuche

Nun ging es vorrangig darum eine Verbindung zwischen Drohne und Laptop herzustellen. Die Idee den Funkverkehr zwischen Drohne und Controller zu kopieren und damit selbstständig zu nutzen wurde schon früh verworfen, doch es wurde schnell eine praktikable Lösung gefunden: ein ESP32.

Der ESP32 (folgend auch kurz „ESP“ genannt) der Firma Espressif ist ein Mikrocontroller ähnlich dem Arduino. Er ist der Nachfolger des ESP8266 und ist durch den geringen Stromverbrauch und Kosten, seine große Kompatibilität und eingebauten Systemen wie Wi-Fi und Bluetooth ideal für eine breite Palette an Projekten. Es gibt verschiedenste Ausführungen der Boards, je nach Modell haben sie unterschiedliche Pin-Outs, Größen, Optimierungen und verschiedene (zusätzliche) Bauteile.

| ![[espwrrom32.jpeg\|5cm]] | ![[esp Burning Fixture Tool.jpg\|5cm]] |
|---|---|
| ESP32 WROOM (links) und Burning Fixture Tool (rechts) |  |

Damit der ESP32 eigenständig laufen kann muss dieser zunächst programmiert werden. Ein Vorteil des in diesem Projekt verwendeten ESP32 Modells „WROOM“ ist, dass dieser sehr leicht und klein ist. Doch durch die kleine Bauform muss der Chip auf ein sog. „Burning Fixture Tool“, also eine Platine die jeden der kleinen Kontakte auf GPIO-Header übersetzt und per USB Kabel betrieben und programmiert werden kann. Danach kann dieser aus der Vorrichtung entfernt und beispielsweise per Akku betrieben werden, jedoch müssen alle Kabel dann festgelötet werden. Somit muss man zuerst alles programmieren und kann als aller letzten Schritt erst den ESP herausnehmen und verkabeln.

Während der Entwicklung wurde jedoch mit einem standardmäßigen Dev-Kit eines ESP32 getestet. Die unterschiedet sich vom WROOM nur darin, dass der Chip auf einer kleinen Platine mit fest installierten IO-Pins und eingebauten Spannungsregler sitzt, durch welchen man den Chip per USB-Kabel betreiben und programmieren kann. Zusätzlich lassen sich hiermit schnell verschiedenste Schaltungen und Bauteile austauschen und ausprobieren. Nach Beenden der Testphase kann der Code ganz einfach auf den WROOM übertragen und synchron zum „Test-ESP“ verwendet werden.

Um nun die Verbindung zum Laptop herzustellen gab es mehrere Herangehensweisen. Anfangs wurde die generelle technische Verbindung getestet, indem auf dem ESP ein Web-Server eingerichtet wurde. Dabei kam das Beispiel der <ESPAsyncWebServer.h> Library zum Einsatz. Es benötigt die Zugangsdaten des zu verwendenden Netzwerks und kann sich darauf hin damit verbinden. Als nächstes wird ein Web-Server mit einer vom Router zugewiesenen IP-Adresse aufgebaut. Im Code kann nun die Internetseite programmiert werden. Hier bestand sie aus einfachen Links, welche je einen bestimmten Befehl triggern. Beispielsweise wurde hier den Link „Turn ON 1“, welcher die LED 1 anschalten soll und dementsprechend den Befehl „/led1/on“ ausführt, erstellt:

```c
  html += "<a href='/led1/on'>Turn ON_1</a>";
  html += "<br><br>";
  html += "<a href='/led1/off'>Turn OFF_1</a>";
  html += "</html>";
```

: HMTL Code auf ESP32

 Im Gegenzug wird im weiteren Verlauf des Codes der Befehl erkannt und schaltet die entsprechenden, vorher definierten, GPIO-Pins an oder aus:

```c
  server.on("/led1/on", HTTP_GET, [](AsyncWebServerRequest *request) {
    Serial.println("ESP32 Web Server: New request received:");
    Serial.println("GET /led1/on");
    LED_state = HIGH;
    digitalWrite(LED_PIN_1, LED_state);
    request->send(200, "text/html", getHTML());
  });
  server.on("/led1/off", HTTP_GET, [](AsyncWebServerRequest *request) {
    Serial.println("ESP32 Web Server: New request received:");
    Serial.println("GET /led1/off");
    LED_state = LOW;
    digitalWrite(LED_PIN_1, LED_state);
    request->send(200, "text/html", getHTML());
  });
 ```

: Ausführung der HTML Befehle auf ESP

 Nach Fertigstellung des Codes wird dieser via der ArduinoIDE auf den ESP geschrieben.

 Die Herangehensweise mit dem Webserver war zwar schnell erfolgreich, erwies sich aber nach kurzer Zeit als recht ineffektiv. Die Befehle wurden nur dann ausgeführt, wenn der Link angeklickt bzw. die Internetseite mit dem bestimmten Tag aufgerufen wurde. Zusätzlich musste sich die Website dann noch im Hintergrund mit aufbauen, auch wenn sie am Ende nicht mehr angezeigt werden sollte. Das alles hat die erstrebte Echtzeitanwendung verlangsamt und unnötig verkompliziert.

## Programmierung des ESP

Eine neue Idee musste her und nach einiger Recherche wurde sich für das etwas veraltete, aber hierfür doch gut passende, Telnet Protokoll entschieden. Luber [@telnet] beschreibt das Protokoll folgendermaßen: „Über eine Client-Server-Verbindung mit dem Telnet-Protokoll ist der Remote-Zugriff auf einen entfernten Rechner per IP-Netz möglich. Mit textbasierten Kommandos lassen sich auf dem entfernten Rechner Funktionen ausführen. Ein geeigneter Client ist in fast allen Betriebssystemen integriert.“

Eine Client-Server-Verbindung beschreibt also einen Teilnehmer der als Server agiert und auf den Befehl bzw. eine Anfrage eines Clients (der zweite Teilnehmer) wartet. Dabei sendet der Client einfachen Text als String an den Server, welcher diesen interpretiert und je nach Programmierung darauf reagiert. In unserem Fall sollte die Drohne als Server und den Laptop als Client genutzt werden, so kann der Laptop der Drohne Befehle schicken und diese steuern.

Das wurde mit den <TelnetStream.h> und <WiFi.h> Bibliotheken für die ArduinoIDE bzw. den ESP erzielt. Der grobe Aufbau des finalen Codes sah wie folgt aus: Zuerst wurde eine Verbindung mit dem selbst vorgegebenen Netzwerk aufgebaut, dann startete der Server bzw. der sog. TelnetStream. In einer Loop-Schleife wurde ständig überprüft ob und welche Zeichen beim Server ankamen und bei Übereinstimmung mit den festgelegten Zeichen wurden die bestimmten GPIO-Pins angeschalten, um die Motoren zu starten.

Die festgelegten Befehle waren 'w', 'a', 's', 'd', 'x' zum Steuern und 't' zum Testen mit einfachem Print-Befehl. Bei Aufruf der Steuerbefehle werden alle Motoren gestoppt, dann nur die benötigten eingeschaltet und eine halbe Sekunde verzögert. In der Stop() Funktion werden alle Pins via digitalWrite(x,LOW) ausgeschaltet.

```c
    case 'w':
        stop();
        Serial.println(incomingChar);
        digitalWrite(12,HIGH);
        digitalWrite(27,HIGH);        
        TelnetStream.println("Test erfolgreich: w");
        delay(500);
        break;
```

: Erkennung Taste 'W' auf ESP32

Die Steuerung basierte auf der weitverbreiteten WASD-Steuerung per Tastatur. Die Taste 'w' steht für „vorne“, also Gas geben und nach vorne fliegen. Die Tasten 'a' und 'd' für „links“ und „rechts“ und 's' steht für „nach oben“, damit konnten alle Tasten eng beieinander und einfach erreichbar für den Piloten sein.

Nur der ESP-Code alleine reicht nicht, es müssen auch die Befehle des Clients dort ankommen. Dafür kann man sich mit einem Telnet Client auf den ESP-Server verbinden. Die einfachste Methode um das ganze zuerst technisch auszuprobieren war mithilfe des Programms PuTTY.

| ![[putty_screenshot.png\|50%]] |
|---|
| Screenshot des PuTTY Clients |

[PuTTY](https://putty.org/) ist ein kostenloser open-source SSH und Telnet Client für Windows. Er wurde ursprünglich von Simon Tatham erstellt und wird nun von Freiwilligen mit unterstützt. Bei erfolgreicher Verbindung kann man wie mit der gewohnten Kommandozeile Befehle bzw. Text an den Telnet Server senden.

Nach erfolgreichen Tests mit PuTTY konnte die Funktionalität des ESP-Codes bewiesen werden, jedoch hatte das Programm noch keine wirklich flüssige Anwendung. Jeder Befehl musste mit der Eingabe-Taste bestätigt werden, was bei einer möglichst schnellen und präzisen Steuerung hinderlich ist. Optimal wäre ein Programm, das jeden Tastenanschlag direkt an den Telnet Server sendet ohne vorher noch eine Bestätigung zu benötigen. Leider war dies mit dem PuTTY Programm nicht möglich, weshalb dafür ein eigenes Python Skript erstellt wurde. Dies hatte zusätzlich den Vorteil, dass es zu späteren Zeitpunkt noch in die Softwarearchitektur mit eingearbeitet werden konnte.

## Tastatursteuerung

Zu Beginn der Versuche wurde die einfache Python-Bibliothek „keyboard“ verwendetet, diese hatte jedoch nur eine Funktion für die Aktion Drücken UND Loslassen einer Taste. Es wurde aber je Aktion ein eigener Befehl benötigt, weshalb diese Bibliothek schnell ausschied und verworfen wurde. Doch die Bibliothek „pygame“ hatte alles Nötigen, auch wenn sie weit mehr Funktionen beinhaltete als im Rahmen des Projekts benutzt werden konnte.

Pygame [@pygame] ist eine Sammlung von Python-Modulen, die für die Entwicklung von Spielen konzipiert wurden. Sie basiert auf der leistungsstarken SDL-Bibliothek und ermöglicht die Erstellung von voll funktionsfähigen Spielen und Multimedia-Programmen für Python. Sie zeichnet sich durch eine hohe Portabilität aus und läuft auf nahezu allen Plattformen und Betriebssystemen.

Im Code wird jede Sekunde einmal abgefragt, welche vorher festgelegte Taste gedrückt wird. Falls eine erkannt wird, wird per Telnet Verbindung (tn.write) das entsprechende Zeichen übertragen.

```python
    clock.tick(1)
    for event in pygame.event.get():
        if event.type == pygame.QUIT:
           [...]
        elif event.type == pygame.KEYDOWN:
            if event.key == pygame.K_a:
                print("left")
                tn.write("a".encode('ascii') + b"\n") 
        [...]
         elif event.type == pygame.KEYUP:
            tn.write("x".encode('ascii') + b"\n") 
            print("stop")
```

: pygame Code Ausschnitt

Die Idee war es immer wenn eine Taste gedrückt wurde, soll diese und bei Loslassen ein Stop-Befehl übertragen werden. Die reine Übertragung der Zeichen war schnell eingerichtet und konnte einfach realisiert werden. Jedoch die Menge der übertragenen Zeichen war ein Problem, da diese sowohl Hunderte Male in der Sekunde erkannt wurden, als auch in einer internen Liste gespeichert und nach und nach an den ESP gesendet wurden. Es kam daraufhin zu einer nicht verwendbaren Flut an Befehlen: Ein Zeichenanschlag führte demnach zu extrem langen Ausführen eines Befehls, auch wenn die Taste nicht mehr gedrückt wurde. Um dem entgegenzuwirken wurde die Clock-Rate auf eine Sekunde gesetzt. Das war keine optimale Lösung, da nun auch eine leichte Verzögerung zwischen den einzelnen Befehlen auftrat, aber um ein Vielfaches besser als die ursprüngliche Version.

## Bau des neuen Luftschiffs

Zu Beginn wurde die Schaltung mit dem ESP32 auf einem Breadboard realisiert. Zunächst wurde anstatt der Motoren, die am Ende verbaut werden, nur mit kleinen roten LEDs gearbeitet. Diese werden direkt mit den GPIO-Pins verbunden und dienen somit als einfache optische Indikatoren, ob die gewünschten Pins geschallten werden oder nicht.

Der Aufbau blieb einige Zeit bestehen, um die verschiedenen Code Versionen zu überprüfen und kleine Fehler, wie vertauschte IO Nummern, zu korrigieren. Nachdem alles funktionierte war der nächste Schritt den ESP nicht mehr per USB Kabel an den Laptop anzuschließen, um den Serial Monitor auszulesen, sondern per Akku. Es standen einige RC-Akkus zur Verfügung. Sie hatten alle eine Spannung von 3.7V aber verschiedene mAh (sie reichten von 160mAh bis 600mAh, was sehr das Gewicht beeinflusste). Die Akkus konnten ohne Probleme mit dem 3.3V durchgeschliffenen Anschluss und Ground des ESP Dev-Kits verbunden werden, da dieser einen eigenen Spannungsregler eingebaut hatte. Das hat zunächst ohne weitere Komplikationen funktioniert und damit konnte das Ganze eigenständig und ohne direkte Verbindung zum Laptop verwendet werden (im späteren Verlauf gab es dabei mit dem ESP WROOM Probleme; vgl. Kapitel [[}6PA2 - Quadcopter Dronecontrol – Tobias#Aussicht]]).

Im nächsten Schritt wurden die Transistoren eingeführt. Diese agieren als Schalter und können bei einer geringen Spannung an der Basis einen größeren Stromkreis schließen. Der Plan war, dass die GPIO-Pins die Transistoren und am Ende dadurch die Motoren schalten. Nach anfänglichen logischen Schwierigkeiten konnten diese aber schnell eingebaut werden. Auch hier wurde zunächst mit den LEDs gearbeitet, um ein optisches Feedback der geschalteten Transistoren zu bekommen. Hier wurde daraufhin der zweite Akku eingeführt, da der Stromverbrauch durch die Motoren enorm angestiegen ist und man so die Flugdauer verlängern konnte.

<!-- seitenumbruch -->

| ![[esp_tr_brdbd.JPG\|80%]] |
|---|
| ESP mit Transistoren und Akkus auf Breadboard |

Schlussendlich konnten die Motoren des Luftschiffs aus der Zwischenpräsentation verbaut werden. Diese wurden an die Transistoren und den gemeinsamen Ground angeschlossen und konnten nun per Laptop über den Telnet Stream und das Schalten der GPIO-Pins gestartet und gestoppt werden.

Da nun alles funktionierte wurde die gesamte Schaltung auf eine Lochplatine übertragen (vgl. Abbildung @fig:esp-tr-brdbd). Dabei konnte einiges an Gewicht eingespart werden, da das Luftschiff am Ende auch möglichst leicht sein sollte.

Im letzten Schritt wurde alles in der schon vorhandenen Form aus MakerFoam verbaut und konnte mit einigen Ballons final präsentiert werden.

| ![[Lochplatine.JPG\|60%]] |
|---|
| Lochplatine mit Motoren und grüne Kabel für ESP |

## Aussicht

Zusammenfassend kann gesagt werden, dass das Projekt der Quadcopter erfolgreich war. Anfangs wurde mit einer fertigen kleinen Drohne begonnen worden und schließlich endete es mit einem komplett selbst gebauten Luftschiff, das an Heliumballons hängt. Falls das Projekt weitergeführt werden sollte, gibt es dennoch noch einige Verbesserungs- und Optimierungsansätze.

| ![[Blimp_Abschluss.png\|40%]] |
|---|
| Luftschiff bei Abschlusspräsentation |

Zu aller erst das Gewicht. Durch die zwei Akkus ist extrem viel Gewicht im Gegensatz zum ursprünglichen leichten Quadcopter dazugekommen. Dazu kommen noch die vier Feldeffekttransistoren, die zusammen auch noch einiges an Gewicht hinzufügen. Um dem Ganzen entgegenzuwirken könnte man auf nur einen (ggf. etwas größeren) Akku zurückgreifen, um insgesamt vielleicht etwas weniger mAh zur Vergnügung zu haben aber dennoch genug um lange genug zu fliegen - das müsste man ausprobieren. Die Feldeffekttransistoren können ggf. durch sehr kleine SMD-Bausteine ausgetauscht werden und im gleichen Zug wäre eine extra dafür bestückte Platine mit ebenjenen SMD-Bauteilen eine enorme Gewichtsreduzierung. Es war auch im Raum gestanden eine Platine ätzen und bestücken zu lassen, doch der Aufwand und die Mindeststückzahl für etwas, von dem man nicht weiß ob es genau in dem Zustand bliebt, war einfach eine zu große Hürde. Für weitere Versuche ist dies aber eine legitime Herangehensweise.

Ein Punkt der theoretisch noch mit zu den Bauteilen gehört ist der ESP WROOM. Dieser sollte kurz vor der Abschlusspräsentation in die Schaltung integriert werden und das ESP Dev-Kit ablösen. Im Burning Fixture Tool hat alles funktioniert (Code, Serial Monitor und Verkabelung). Doch als der ESP im letzten Schritt verlötet werden sollte, hat es nicht mehr funktioniert. Die Kabel waren alle verbunden, es gab keine Kurzschlüsse oder Brücken aber es konnte kein Telnet Server aufgebaut werden, die Vermutung war das intern etwas zu Schden gekommen ist, aber das wurde nicht mehr herausgefunden. Daraufhin wurde kurzfristig auf das ESP Dev-Kit gewechselt, welches jedoch sperriger und schwerer war. Somit besteht hier auch noch Optimierungspotenzial.

Aber sowohl die Bauteile, als auch die Optik kann noch verbessert werden. So war es am Ende des letzten Semesters schon ein Ziel ein Gehäuse für das Luftschiff zu gestalten und bsp. mit dem 3D-Drucker zu drucken. Dieses Ziel ist aber leider zeitlich nicht mehr erreichbar gewesen und hätte dem Luftschiff den letzten optischen Schliff verpasst.

Trotz dieser Punkte war das Quadcopter-Projekt ein voller Erfolg und bietet eine gute Basis für zukünftige Weiterentwicklungen durch andere Studentengruppen oder für neue innovative Ideen.
