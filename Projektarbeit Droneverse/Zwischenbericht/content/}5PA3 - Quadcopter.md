# Quadcopter

(Tobias Schwarz)

Neben den Tello Drohnen (Kapitel [[}5PA - Main#Technische Komponenten der Tello Drohne]]) standen uns noch zwei Cheerson CX-10 Mini Quadcopter (im Folgenden kurz *Quadcopter* oder *Drohne* genannt) zur Verfügung. Die grundsätzliche Aufgabenstellung war es, die Quadcopter am Ende via Laptop ansteuern zu können, ein Proof-of-Concept zu erstellen und festzustellen ob die Drohnen weiterverwendet werden können.

Im folgenden werden die Herangehensweise, Probleme, Lösungen und Ergebnisse dieses Semesters – der ersten Hälfte des Projekts – dargestellt und erläutert.

## Cheerson CX-100
Bevor weiter auf die Details eingegangen wird, werden zunächst die Quadcopter genauer beschrieben: Die Quadcopter sind kleine 4,5 x 4,5 cm Drohnen, die mit einem Controller bedient werden. Sie waren lange Zeit die kleinsten Drohnen der Welt, wurden jedoch von der Skeye Pico Drohne (2,2 x 2,2 cm) abgelöst. Die Cheerson Drohnen sind in verschiedenen Farben erhältlich, wiegen rund 90 Gramm und kosten – je nach Verkäufer – pro Stück ca. 20€. Die Recherche zeigte, dass es zwei Versionen von ihnen gibt: die einen haben eine rote, die anderen eine blaue Platine, die sich nur im Aufbau und in der Anordnung der einzelnen Komponenten unterscheiden – der Grund hierfür ist bislang nicht bekannt. Auch wenn das zu Beginn nicht wichtig erscheint, so hat sich dieser Unterschied im weiteren Verlauf doch auf einzelne Ideen bzw. Herangehensweisen ausgewirkt (Kapitel [[}5PA3 - Quadcopter#Erste Versuche]]). Die Kommunikation zwischen Controller und der Drohne basiert auf dem 2.4GHz Frequenzband und findet erst nach einem manuellen Verbindungsaufbau statt. Falls (wie es bei uns der Fall war) mehrere Cheerson Quadcopter der gleichen Bauart vorliegen, ist es egal welchen Controller man zum Steuern verwendet, da vor jedem Start der Drohne die beiden Parteien erst synchronisiert und verbunden werden müssen. Das geschieht, indem die Drohne nach dem Anschalten zunächst im „Suchmodus“ ist und auf einen Impuls des Controllers wartet. Dieser sendet (durch das Bewegen des Schubhebels in maximal-Stellung und wieder zurück) den Impuls und kann sich somit mit der Drohne verbinden. Hierdurch kann jeder Controller *eine* bestimmte Drohne ansteuern. Wenn die Drohne verbunden ist, hält der Akku für ca. 3-4 Minuten im Dauerbetrieb, bis er wieder geladen werden muss. Während des Fluges kann sie im Schweben auch weg driften, dagegen kann man sie Trimmen, also ganz leicht den Schub entgegengesetzt dieser Richtung einstellen. Mit einem Knopfdruck und der Vorgabe der Richtung sind sogar Flips (Überschläge) möglich.

| ![[Cheerson_CX-10_Maße.jpg\|50%]] |
|---|
| Cheerson CX-10 Mini (Drohne und Controller) [@online_bild] |

## Erste Versuche

Die zwei zur Verfügung stehenden Cheerson CX-10 Minis (orange und blau) wurden getestet, um ein Gefühl für sie zu entwickeln. Dabei ist aufgefallen, dass es nicht so einfach war wie gedacht diese zu steuern, da auch keines der Teammitglieder viel Erfahrung mit Drohnen hatte.

Im ersten Schritt wurde eine der beiden Drohnen und ein Controller in die jeweiligen Einzelteile zerlegt, um den Aufbau dieser besser zu verstehen. Die andere wurde als Rückfalloption zunächst unberührt gelassen. Beim Betrachten der einzelnen Teile ist aufgefallen, dass beide sehr einfach aufgebaut sind. Die Drohne besitzt im Grunde nur die vier Motoren, einen Akku auf der Unterseite. Auf der Platine ist als Hauptbauteil der IC Chip, eine kleine Antenne, ein Gyroskop, um die räumliche Orientierung zu halten und natürlich das 2.4 GHz Funkmodul. Der Controller war auch nicht sehr komplex aufgebaut: die beiden analogen Zwei-Achsen Joysticks, verschiedene Knöpfe zum Trimmen, eine Status-LED, das Batteriefach und auch das 2.4 GHz Funkmodul.

| ![[drohne_zerlegt_croped.jpg\|45%\|7cm]] | ![[controller_zerlegt.jpg\|45%\|7.1cm]] |
|---|---|
| Drohne zerlegt | Controller zerlegt |

Nun folgten mehrere mögliche Ansätze: Zum einen könnte man die Drohne flashen, also die Firmware löschen und eigenen Code auf die Platine spielen (so wie in einem Blog-Eintrag beschrieben [@blog_firmware]). Das hätte – wie Eingangs erwähnt – mit unserer Version der Platine sogar funktioniert, mit der anderen Art, wäre dies schwieriger geworden. Doch aufgrund der irreversiblen Veränderungen und der dadurch entstehenden Unbrauchbarkeit für kommende Projekte mit diesen Drohnen wurde dieser Ansatz verworfen.
Jedoch wurde sich dann für den Versuch, eine Kommunikation via nRF24 Transciever-Modulen einzurichten, entschieden.

## nRF24-Transceiver

| ![[nrf24.jpg\|30%]] |
|---|
| nRF24 – Transciever |

Neben den Drohnen standen uns mehrere nRF24 Transceiver-Module sowie zwei Arduinos (Mega 2560 und mkr1000) zur Verfügung. Diese Transceiver (**Trans**mitter und Re**ceiver**) sind der inoffizielle Standard für Arduinos und dementsprechend gibt es online auch zahlreiche Dokumentationen und Hilfen. Die Module senden und empfangen auf dem 2.4GHz Frequenzband, haben eine Betriebsspannung von 1,9 – 3,6 V, eine Spannungstoleranz der I/O-Pins von 5V, können auf 125 Kanälen (2.400 – 2.525 GHz) senden und werden über Arduino und zahlreiche Bibliotheken angesteuert [@nRF24_Beschreibung].

Zu Beginn wurden diese einzeln und unabhängig von den Drohnen getestet, um die allgemeine Funktionalität zu prüfen. Dabei hat eine online Anleitung zu genau diesen Modulen geholfen [@nRF24_Anleitung]. Hier gab es vorgeschriebene Codes für die sog. „Server“ und „Clients“. Die Clients haben aktiv Datenpakete versendet, mit dem Ziel, den Server zu erreichen und eine Antwort zu bekommen. Die Server warten logischerweise auf eine Anfrage und senden daraufhin eine Antwort. Da aber zu Beginn nur ein Teilnehmer bzw. Modul angeschlossen war, konnte niemand antworten. Entweder den Client oder den Server zum Laufen zu bringen war kein Problem, das ging reibungslos: In der Arduino IDE konnte die benötigte Library (RadioHead von Mike McCauley) installiert werden und durch den mitgelieferten Schaltplan in der Anleitung hat das Verkabeln auf dem Breadborad auch schnell funktioniert.

| ![[arduino_aufbau_brf24.jpg\|70%]] |
|---|
| Aufbau mit Arduino Mega 2560 |

<!-- seitenumbruch -->

```c
// nrf24_client
#include <SPI.h>
#include <RH_NRF24.h>
// Singleton instance of the radio driver
RH_NRF24 nrf24;

void setup() { [...] }

void loop() {
  Serial.println("Sending to nrf24_server");
  // Send a message to nrf24_server
  uint8_t data[] = "Hello World!";
  nrf24.send(data, sizeof(data));
  nrf24.waitPacketSent();
  // Now wait for a reply
  uint8_t buf[RH_NRF24_MAX_MESSAGE_LEN];
  uint8_t len = sizeof(buf);
  if (nrf24.waitAvailableTimeout(500)) { 
    // Should be a reply message for us now   
    if (nrf24.recv(buf, &len)) {
      Serial.print("got reply: ");
      Serial.println((char*)buf);
    }
    else {Serial.println("recv failed");}
  }
  else {Serial.println("No reply, is nrf24_server running?");}
  delay(400);
}
```

: Auszug aus Code für den Client

Um im nächsten Schritt den Code des Servers zu testen, musste die Verkabelung zum Glück nicht verändert werden und auch der zur Verfügung gestellte Code hat schnell funktioniert.

Nun zum anspruchsvolleren Teil: Der Informationsaustausch der beiden Arduinos via Transceiver miteinander. Zum bisherigen Testaufbau mit dem Mega 2560 und dem nRF24 Modul kam jetzt der mkr1000 dazu. Dieser hat jedoch eine standardmäßige Ausgangsspannung von 5V, weshalb zusätzlich noch ein Voltage Divider benötigt wurde, um die 3V Betriebsspannung des Transceivers zu erhalten.

| ![[arduino_voltageDevider.jpg\|70%]] |
|---|
| Aufbau mit Arduino mkr1000 und Voltage Divider |

Es kam daraufhin aber zu einigen Problemen, als herausgefunden wurde, dass das Anschließen und separate Betreiben zweier Arduinos am selben Computer nicht vorgesehen ist und auch die COM-Port Zuweisung (welche dem Computer sagt, an welchem Port ein bestimmter Arduino zu finden ist) hier nicht funktionierte. Nach vielen misslungenen Versuchen wurde aufgegeben und ein neuer Ansatz verfolgt, bei welchem die Arduinos an zwei verschiedenen Computern angeschlossen wurden und so miteinander interagieren konnten. Eine weitere Überlegung wäre gewesen, einen Arduino an den Computer anzustecken, den Code hochzuladen, auszuführen und diesen dann mit Akku bzw. externer Stromversorgung zu betreiben. Alles, was der Arduino wissen muss, wurde schon hochgeladen – man kann nur nicht mehr auf den seriellen Monitor zugreifen, um die Terminalausgabe zu sehen. Doch das wäre theoretisch über den zweiten Arduino möglich. Nur wurde aufgrund fehlender Hardware und der erfolgreichen Verwendung von zwei Computern diese Überlegung nicht umgesetzt und wieder verworfen.

Da nun die Kommunikation zwischen den beiden nRF24 Transceivern her- und sichergestellt wurde, sodass diese Daten auf den vorgegeben Frequenzen übertragen können, ist das Ziel – die Drohnen damit anzusteuern – schon näher gekommen. Jetzt war der nächste Schritt überhaupt zu wissen, was der Controller und die Drohnen an Informationen austauschen.

Hier trat aber ein Problem auf. Mithilfe der Transceiver konnten zwar jetzt Daten gesendet und empfangen werden, so wie die Drohne und der Controller es tun, nur gibt es keine Möglichkeit herauszufinden, was genau die beiden Parteien auf den Frequenzen versenden. Selbst wenn man aus den Frequenzen die einzelnen Bits herauslesen könnte; aus den ganzen „1“ und „0“ sind keine verwertbaren Informationen erschließbar. Es gibt online viele Projekte, die das ganze Frequenzband ausgeben können, aber letztendlich wird nur gezeigt, ob auf einer bestimmten Frequenz Daten gesendet werden [@nRF24_ChannelAnalyzer].

Das ist in diesem Fall leider nicht zielführend, da es nicht um die Bits, sondern um den Inhalt der Daten geht. Die letzte Möglichkeit wäre Reverse Engineering, bei dem man versucht, aus bestehenden Systemen Informationen zu extrahieren oder Rückschlüsse auf einzelne Teile zu ziehen. Das hätte jedoch den (zeitlichen) Rahmen gesprengt.

## Blimp

Um trotzdem bei den Zwischenpräsentationen etwas vorstellen zu können, musste das Vorgehen angepasst werden – was bedeutete, dass die ganze Arbeit mit den nRF24 Transceiver (zumindest vorerst) verworfen werden musste. Ein neuer Plan war jedoch schnell gefunden. Wir hatten schon vor Beginn des Projekts kurze Infos und Anregungen zu allen Projekte bekommen und mussten uns dann anhand dieser für ein Projekt entscheiden. Prof. Lano hatte uns mehrere Bilder und Videos von Ausstellungen, Künstlern und Tüftlern zur Verfügung gestellt. Eins davon beinhaltete ein YouTube-Video von FliteTest [@Blimp_vid], die für ihre ausgefallenen Modelflugbauten bekannt sind. Darin haben sie aus dem Cheerson CX-10 ein Blimp (*engl.*  Prallluftschiff) gebaut, sie haben also einen großen Heliumballon genommen und die Drohne etwas modifiziert, darunter gehangen.

| ![[Screenshot_video_blimp.JPG\|80%]] |
|---|
| Screenshot aus FliteTest Video [@Blimp_vid] |

| ![[drohne_löten.jpg\|55%]] |
|---|
| Beim Umlöten der Motoren |

Das Ziel ist es, dass der Heliumballons den Auftrieb erzeugt und die Drohne das gesamte Konstrukt lenkt bzw. steuert. Der Vorteil dieses Ansatzes gegenüber dem mit den Transceivern ist, dass hier der original Controller verwendet wird. Das entspricht zwar nicht der Aufgabenstellung "via Laptop steuerbar", wäre aber zumindest ein Proof of Concept. Zum einen für das Thema der interaktiven Drohneninstallation mit (Helium)Ballons und zum anderen für den Hardware-Aspekt, dass dieser zumindest funktioniert und man nun an weiteren Lösungen arbeiten kann.

Das Blimp besteht, wie schon erwähnt, aus mehreren Heliumballon und der Drohne. Hierbei wird die Drohne auseinandergebaut, die Motoren abgelötet, deren Kabel verlängert und wieder befestigt. Zudem wurde aus sog. Makerfoam (ein dünnes, flaches Material aus Schaumstoff und Papierschichten außen) eine Halterung für die Drohne gebaut. In der Halterung wird die Drohne nun so befestigt, dass die Platine flach auf dem Material liegt. Damit Schub und Höhe steuerbar sind, werden zwei Motoren senkrecht und zwei Motoren waagerecht angebracht.

Um die Idee umzusetzen, musste die Drohne erst auseinandergebaut und die Kabel der Motoren verlängert werden. Hier konnten einfacher Klingeldraht und sehr kleine Schrumpfschläuche verwendet werden. Danach wurde aus Makerfoam ein ähnliches Gebilde wie im FliteTest-Video gebaut. Hierzu wurden auf einem großen Stück des Foams die passenden Teile aufgemalt. Da im Video nicht die genaue Größe der einzelnen Teile angegeben war, wurden eigene Maße verwendet.

Die Halterung ist ca. 15cm lang und 10cm breit. Sie hat grob die Form einer Box ohne Seitenwände und vorne und hinten sind kleine flügelartige Stege, an denen die Rotoren angebracht wurden. Die auseinander gebaute Drohne liegt flach in der Mitte, in der ursprünglichen Orientierung, sodass das Lenken einfacher fällt. Man könnte sie theoretisch beliebig drehen, doch das würde die Steuerung nur unnötig verkomplizieren. Die Kabel der Motoren sind zusammengerollt und in der Haltung befestigt, um nicht in die Propeller zu geraten und so einen Absturz zu verursachen. Der Akku ist mit zwei kurzen Kabeln an der Unterseite der Drohne befestigt und kann dadurch leicht nach hinten weggeklappt werden, wodurch er auf gleicher Höhe mit der Platine und dadurch auch nicht mehr im Weg ist. Die Oberseite der Halterung ist abklappbar, wodurch man einfach an die darin liegende Drohne kommt. Die Stege befinden sich einmal hinten in waagrechter Position, um den Schub zu generieren und einmal an der Front in senkrechter Position, um zusätzlichen Auftrieb zu erzeugen. Auf der Oberseite der Halterung ist eine Befestigung für die Heliumballons angebracht. Diese ist leicht gebogen, um sich besser an die Form der Ballons anzupassen. Je nach Füllgrad der Ballons mit Helium benötigt man 5-6 Stück, um das gesamte Konstrukt ohne Hilfe schweben zu lassen. Es ist jedoch von Vorteil, wenn das ganze Blimp nicht von selbst nach oben schwebt, da es keine elektronische Möglichkeit gibt, es wieder nach unten zu bewegen. Zusätzlich verlieren die Heliumballons sehr schnell das Gas. Diese beiden Punkte kann man zusammengefasst einfach beheben, indem man kleine Gegengewichte auf der Halterung befestigt. Das Blimp muss zu Beginn selbst nach oben fliegen – also zu viel Auftrieb haben – dann werden Gegengewichte befestigt, bis es wieder selbstständig langsam zu Boden geleitet und wenn der Auftrieb der Ballons nachlässt – durch den Gasverlust – bzw. es nicht mehr hoch fliegen kann, kann einfach ein Gegengewicht abgenommen werden.

| ![[blimpschräg.jpg\|45%\|7cm]] | ![[blimp_schräg.jpg\|45%\|7.1cm]] |
|---|---|
| Blimp seitlich mit Ballonhalterung | Blimp seitlich ohne Ballonhalterung |

<!-- seitenumbruch -->

## Aktueller Stand

| ![[_Projektbericht DroneVerse/thesis-template/figures/instapost_mediaEngierring.jpeg\|50%]] |
|---|
| Blimp bei Zwischenpräsentationen (Insta \@media.engineering) |

Zusammengefasst wurden die zur Verfügung gestellten Drohnen erforscht und es gab verschiedene Ansätze, in denen versucht wurde, sich in die Steuerung der Drohne zu klinken. Dabei wurde vor allem der Ansatz mit den nRF24 Transceivern und Arduinos verfolgt, bis dieser zunächst aufgegeben werden musste. Im Anschluss wurde, basierend auf einem Video ein kleines Luftschiff mit Heliumballons und der Drohne gebaut. Nach einigem Tüfteln und Probieren ergab das ganze ein Proof of Concept und konnte vorgezeigt werden.

## Ziele für nächstes Semester (SoSe24/25)

Für nächstes Semester ist auch schon viel geplant. Es soll ein ESP32 verbaut werden. Das heißt, dass die Platine der Drohne entfernt wird und anstelle davon der ESP eingebaut wird, um die Motoren weiterhin zu betreiben. Dieser ist standardmäßig über WLAN ansteuerbar und schafft damit auch die Möglichkeit der Steuerung über einen Laptop. Hierfür muss der Code dann selbst geschrieben werden. Des Weiteren muss diesbezüglich herausgefunden werden welche Einstellungen sich dafür am besten eignen. Außerdem soll der Akku modular gemacht werden, weil er aktuell nur über eine Kapazität von 100mAh verfügt und diese für eine Flugzeit von nur 3-4 Minuten ausreicht. Es wurden schon andere Akkus bestellt, doch um sie verwenden zu können, muss erst ein passender Anschluss zum Wechseln an die Drohne gelötet werden. Zusätzlich muss bei den neuen Akkus beachtet werden, dass diese eine größere Kapazität und dadurch ein höheres Gewicht haben. Weil es bei diesem Projekt auf einzelne Gramm ankommt, wird das ein interessanter Punkt im nächsten Semester. Des Weiteren macht es Sinn, die Positionen der Ballons und Rotoren zu verändern um herauszufinden, welche Kombination, Position und Form der Ballons am günstigsten ist. Der letzte Punkt, den ich mir für kommendes Semester vorgenommen habe, ist ein optisch ansprechenderes Gehäuse für die Drohne bzw. den ESP32 zu bauen. Der grundsätzliche Plan ist eben jenes mit einem 3D Drucker zu erstellen, wobei ich hoffe, dass das Material nicht zu schwer ist.

Schlussendlich besteht das nächste Semester aus viel „ausprobieren“ und „tüfteln“, worauf ich schon sehr gespannt bin!
