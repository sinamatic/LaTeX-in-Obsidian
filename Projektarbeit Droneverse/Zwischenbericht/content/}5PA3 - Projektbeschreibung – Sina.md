# Projektbeschreibung

(Sina Steinmüller)

DRONEVERSE soll die Frage beantworten, ob man aus zwei DJI Tello (Kapitel [[}5PA - Main#Technische Komponenten der Tello Drohne]]) Entwicklungsdrohnen, zwei Quadkoptern (Kapitel [[}5PA - Main#Quadcopter]]) und einigen mit Helium gefüllten Luftballons (Kapitel [[}5PA - Main#Externe Komponenten]]) ein sehenswertes und interaktives Media Engineering Projekt realisieren kann.

Abgesehen vom Titel „interaktive Drohnen mit Luftballons“ wurde bei der Projektarbeit die Umsetzung aller Teilgebiete freigestellt und der erste Teil des Projekts, den dieser Zwischenbericht beschreibt, diente hauptsächlich der Ideenfindung für ein Konzept und der Umsetzbarkeit dieses Konzepts. Im nun folgenden zweiten Halbjahr wird das Projekt finalisiert, sodass es bei der Abschlusspräsentation Ende Juli 2024 vorzeigbar ist.

Alle Projekte haben in etwa ein Budget von 100€ für die Realisierung zur Verfügung. Darüber hinaus darf sich jede Gruppe Material aus der Hochschule ausleihen, wie beispielsweise 3D Drucker, Drohnen oder verschiedene Kameras. Ein gelungenes Proof of Concept während der Zwischenpräsentationen bietet jedoch die Möglichkeit einer Erhöhung dieses Budgets, sofern von diesen Ausgaben Studenten eines höheren Semesters ebenfalls profitieren können.

Das DRONEVERSE Team besteht aus sechs Media Engineering Studenten des 5. Semesters im Alter von 20 bis 27 Jahren, die sich durch die Onlineprojektwahl zufällig zusammengefunden haben. Neben der inhaltlichen Arbeit am Projekt geht es während dieses Jahres auch um die Fähigkeiten zur Selbstorganisation dieses zusammengewürfelten Teams von unerfahrenen Studenten. Hierbei insbesondere um die Stärkung der individuellen Persönlichkeit sowie der Herausforderung, selbstständig geeignete Aufgaben für das Projekt zu finden und umsetzen zu können, ohne von einem Chef konkrete Anweisungen zu erhalten. Alternativ besteht auch die Möglichkeit, ein konkreter Teamleiter des Projekts zu werden, der entsprechende Anweisungen vergibt, sofern die Selbstständigkeit scheitert. Das Projektjahr gibt jedem Studenten die Chance, Einblicke in unbekannte Themengebiete zu erhalten, vorhandene Stärken ins Team einzubringen und risikofrei, ohne Angst vor Fehlern oder Scheitern, eigene Schwächen zu entdecken und mit ihnen umzugehen.

Eine weitere Herausforderung wie auch Chance, ist die besondere Freiheit in der Wahl der verwendeten Mittel und Methoden und der nach oben offenen Skalierbarkeit des Projekts. Während im Arbeitsleben einige Softwaretools und Herangehensweisen bereits vordefiniert sind, ist es bei einem Projekt dieser Art gänzlich freigestellt, welche und wie viele Tools man verwenden möchte. Diese Freiheit ist Chance und Herausforderung zugleich. Je nach Motivation und Können der einzelnen Teammitglieder sowie des Teams als Ganzes ist daher sowohl eine rudimentäre, gestenbasierte Drohennsteuerung möglich, als auch beispielsweise ein als Kunstinstallation auf öffentlichen Veranstaltungen verwendbares Erlebnis. Wie dieses Erlebnis am Ende aussehen könnte, wird im Ausblick(Kapitel [[}5PA - Main#Ausblick]]) skizziert.

Die folgende Projektbeschreibung liefert einen Überblick über die erste Hälfte des Projektjahres, chronologisch beginnend mit der größten Hürde, dem Projektmanagement (Kapitel [[}5PA - Main#Projektmanagement]]). Anschließend werden die einzelnen Projektteile unabhängig voneinander detailliert beschrieben: die Gestenerkennung (Kapitel [[}5PA - Main#Interaktive Drohnensteuerung durch Gestenerkennung]]), die technischen Komponenten (Kapitel [[}5PA - Main#Technische Komponenten der Tello Drohne]]), die Steuerung der Tello Drohnen (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]), Externe Komponenten (Kapitel [[}5PA - Main#Externe Komponenten]]) sowie die Proof of Concept Findung der Quadcopter (Kapitel [[}5PA - Main#Quadcopter]]).

# Projektmanagement

(Sina Steinmüller)

Der Einstieg in die DRONEVERSE Projektarbeit begann zunächst einmal mit dem Kennenlernen der einzelnen Teammitglieder untereinander und dem Brainstorming für das kommende Semester. Das Verschriftlichen dieses Brainstormings war bereits die erste Herausforderung, denn eine Notiz am eigenen Rechner zu erstellen und dann allen anderen Teammitgliedern beispielsweise per E-Mail zuzuschicken, ist inkonsistent, erzeugt Redundanzen und sorgt von Beginn an für einen unnötig hohen Verwaltungsaufwand und schwindende Motivation. Der erste Schritt war es daher, ein Tool zu finden, über das die angelegten Mitschriften und Notizen in Echtzeit ausgetauscht werden können. Der erste Gedanke war ein im GoogleDrive liegendes, geteiltes Word-Dokument, auf das jeder Zugriff hat. Wenn wir diese Variante gewählt hätten und uns zu sechst ein unschönes, unformatiertes Word-Dokument hätten teilen müssen, müssten wir uns als Media Engineering Studenten jedoch schämen und die Designer in uns bekämen Gänsehaut. Wir entschieden uns daher stattdessen vorausschauend für [Obsidian](https://obsidian.md) (Kapitel [[}5PA3 - Projektbeschreibung – Sina#Obsidian als Notizverwaltungstool]]).

## Obsidian als Notizverwaltungstool
Obsidian ist eine plattformübergreifende Notiz-App, die das von Niklas Luhmann perfektionierte Zettelkastenprinzip in digitaler Form anbietet [@zettelkasten]. In erster Linie ist Obsidian eine Sammlung an Dateien (Notizen), die lokal am Rechner als Markdown Dateien in einem Ordner gespeichert werden und dadurch programmunabhängig und offline verfügbar sind. Durch Obsidian ist es dann möglich, diese Dateien über Hyperlinks, bestehend aus eckigen Klammern, miteinander zu verknüpfen und sich durch die Graphenansicht die bestehenden Verknüpfungen anzeigen zu lassen. Die unten stehende Abbildung zeigt im linken Sechstel die bereits erstellten Notizen, was für einen Überblick sorgt, wer im Team an welchem Problem gearbeitet hat und gegebenenfalls bereits eine Lösung gefunden hat. Die obere linke Hälfte veranschaulicht die Graphenansicht und die Verbindung zwischen den erstellten Notizen. Im unteren linken Bereich wie auch im rechten Bereich sind einzelne Notizen gezeigt, die wir erstellt haben. Beispielhaft wird hier die Anleitung (ReadMe) gezeigt, wie wir im Team mit Obsidian allgemein umgehen und welche Möglichkeiten es bietet. Darüber hinaus ist die Notiz „Github“ im unteren linken Bereich erstellt, um jedem im Team zu ermöglichen, den geschriebenen Code auszuprobieren oder auch selbst weiterzuentwickeln. Im ganz rechten Sechstel wird einer der größten Vorteile von Obsidian deutlich: die „Unlinked Mentions“, also die unverlinkten Erwähnungen. Wird eine neue Notiz erstellt, ist hier sofort sichtbar, in welchen bereits vorhandenen Notizen der Titel bereits verwendet wird. So kann man sehr einfach vorhandenes Wissen neu verknüpfen und spart sich potenziell doppelte Arbeit. Auch fällt auf, falls eine Notiz zu einem Thema bereits vorhanden ist. Ein weiterer Vorteil von Obsidian ist die Möglichkeit, Plugins zu installieren. Auf diese Weise kann sich jeder aus dem Team seine Arbeitsoberfläche durch das Installieren von Designs selbst gestalten und jederzeit bei höchst möglichem Komfort arbeiten, ohne zwischenzeitlich das Softwaretool wechseln zu müssen. Am Ende sind dann alle projektbezogenen Notizen an einem Ort auffindbar und von allen jederzeit abrufbar.

| ![[Obsidian.png]] |
|---|
| Screenshot der Obsidian Dokumentation |

Die Hauptverwendung von Obsidan ist es, den Fortschritt zu dokumentieren, Besprochenes und Meetings mitzuschreiben und für andere Teammitglieder Anleitungen zu erstellen, die für Reproduzierbarkeit und tiefer gehendes Verständnis sorgen. Damit dies mit größtmöglicher Effizienz funktioniert, werden die Plugins „Templater“, „Github“ und „Excalidraw“ verwendet. [Templater](https://github.com/SilentVoid13/Templater) sorgt dafür, dass jede neu erstellte Notiz ein Metadatenfeld „Author“ anzeigt, welches ausgefüllt werden muss. So werden besitzerlose Notizen vermieden und jeder weiß, an wen er sich bezüglich weiterer Fragen wenden muss, ohne einen Broadcast in den Chat machen zu müssen. Das Plugin [Github](https://github.com/denolehov/obsidian-git) sorgt dafür, dass unsere Dokumentation automatisch alle 2 Minuten auf [Github](https://github.com) gepusht und von dort gepullt wird, ohne sich um die Versionsverwaltung aktiv kümmern zu müssen. Dies sorgt dafür, dass man jederzeit von jedem Rechner aus am Projekt weiterarbeiten kann. Das Plugin [Excalidraw](https://github.com/zsviczian/obsidian-excalidraw-plugin) ermöglicht es, grafische Skizzen zu erstellen und in die Notizen einzufügen. Dies ermöglicht es Teammitgliedern, die lieber mit einem Stift auf dem Tablet arbeiten wollen, Obsidian ebenfalls zu nutzen.
[Hier](https://github.com/sinamatic/DroneProject_Obsidian.git) kann man sich unserer Obsidian Repository anschauen.

## Dokumentenablage in Microsoft Teams
Weil jedoch die Corporate Identity (Kapitel [[}5PA - Main#Corporate Identity]]) Teil des Projekts ist und hierbei mit großen Bild- und Dokumentdateien gearbeitet werden muss, wurde zusätzlich zur Dokumentation in Obsidian eine Dateiablage auf dem hochschulinternen Microsoft Teams Konto angelegt, auf welchem für Github zu große Projektdateien zentral für alle gespeichert werden.
Bei dieser Dokumentablage handelt es sich um ein 1 TB großen Speicherplatz, der sowohl lokal auf dem Rechner als auch online verfügbar ist. Weiterhin verfügt Teams über einen Chat, durch den es uns möglich ist, wichtige Themen zu besprechen und im Nachhinein abrufbar zu machen.

## Terminierte Aufgabenverteilung in Trello
Für das eigentliche Projektmanagement eignen sich jedoch weder Microsoft Teams noch Obsidian. Zu diesem Zweck haben wir uns zusätzlich zu diesen beiden Tools für [Trello](https://trello.com/) entschieden, welches eine Projektmanagement-Anwendung mit vielen Funktionen und installierbaren Plugins ist. In dieser Anwendung lassen sich sehr schnell Aufgaben erstellen, Personen zuweisen und auch Abgabefristen angeben. Neben dem Überblick über Fristen nutzen wir die praktische, unterwegs am Handy verfügbare App auch, um künftige Ideen im Backlog festzuhalten, bei denen wir noch nicht wissen, ob wir diese Funktionen umsetzen werden oder nicht.

Die weiteren Kategorien in Trello haben wir analog unserer Teameinteilung vorgenommen. Neben dem Backlog, welches lediglich eine Ideensammlung enthält, gibt es noch die Kategorien Software, Hardware, Marketing und Organisation. Software beinhaltet alles rund um die Gestenerkennung (Kapitel [[}5PA - Main#Interaktive Drohnensteuerung durch Gestenerkennung]]) wie auch die Drohnensteuerung (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]), Hardware beinhaltet hauptsächlich unsere Quadkopter und Aufgaben an diesen (Kapitel [[}5PA - Main#Quadcopter]]), Marketing und Organisation sind selbsterklärend.

| ![[Trello.png]] |
|---|
| Screenshot der Trello Aufgabenliste |

## Visual Studio Code als kostenfreie Entwicklungsumgebung
Um nun mit dem inhaltlichen Arbeiten und Programmieren zu beginnen, wurde sich für Visual Studio Code (VSC) als Entwicklungsumgebung entschieden. Grund hierfür ist es einerseits, dass einige aus dem Team bereits Erfahrung mit VSC haben, es kostenlos ist und bleibt und es viele verschiedene Plugins erlaubt, wodurch man jede Programmiersprache verwenden kann. Da am Anfang noch nicht bekannt war, welche Sprachen benötigt werden, wie die Gestenerkennung bestenfalls umgesetzt werden kann und ob die Drohnen möglicherweise auch anders als über Python angesprochen werden können, sollten so viele Optionen wie möglich offen gehalten werden.

## Versionsverwaltung und Codesharing mit Github
Eine passende Entwicklungsumgebung zum Programmieren alleine reicht jedoch noch nicht, um effizient Code zu schreiben. Man benötigt außerdem eine Versionsverwaltungssoftware wie beispielsweise das von uns genutzte Github. Hierfür wurde ein gemeinsames Repository erstellt mit dem Ziel, dass von Beginn an gemeinsam Code geschrieben wird. Dieses „Gemeinsam“ gab es jedoch erst während der geplanten Interprozesskommunikation (Kapitel [[}5PA3 - Projektbeschreibung – Sina#Interprozesskommunikation]]), vorher hat sich jeder selbst um seinen Code und seine Versionsverwaltung gekümmert.

Als Neuling in der Softwareentwicklung Github anzuwenden, brachte schnell einige Herausforderungen mit sich. Angefangen damit, wann und wie oft man einen Branch erstellt und wie genau das Zusammenfügen dieses Branches mit dem Hauptcode dann abläuft. Die Speicherung der oben erwähnten größeren Bilddateien für die Corporate Identity (Kapitel [[}5PA - Main#Corporate Identity]]) war noch ein verkraftbares Übel. Die versehentlich mehrfach hochgeladenen neuronalen Netze für die Gestenerkennung (Kapitel [[}5PA - Main#Interaktive Drohnensteuerung durch Gestenerkennung]]) sorgten jedoch leider für eine unwiderrufliche Zerstörung des Repository, weswegen dieses nach vielen misslungenen Rettungsversuchen letztendlich neu erstellt werden musste und die Erfahrung einmal gemacht werden musste.

## Overleaf für die gemeinsame Erstellung des Projektberichts

Zu guter Letzt wird [Overleaf](https://www.overleaf.com) für das gemeinsame Erstellen unseres Projektberichts mittels der Auszeichnungssprache LaTeX genutzt. Dadurch ist es in dem sechsköpfigen Team möglich, in Echtzeit ein einheitliches Layout beizubehalten und den Bericht aufeinander abzustimmen, ohne dass einer aus dem Team am Ende der Arbeit das Design des Dokuments vereinheitlichen muss. Weiterhin ist die Erstellung eines Figurenverzeichnisses, einer Literatursammlung sowie eines Abbildungsverzeichnisses schnell und einfach gemacht, wenn dies gewünscht und benötigt wird.

# Interaktive Drohnensteuerung durch Gestenerkennung

(Sina Steinmüller)

Nachdem das anfängliche Projektmanagement nun eingerichtet war, begann die Arbeit am Projekt. Das folgende Kapitel beschreibt die Planung und Entwicklung der interaktiven Drohnensteuerung. Es gibt viele Möglichkeiten, den Interaktionsaspekt umzusetzen, wie z. B. Sprachsteuerung [@SprachsteuerungDrohne], Gesichtserkennung [@GesichtserkennungDrohne], Körpersteuerung [@KörpersteuerungDrohne]  oder die von uns gewählte Gestenerkennung. Die Gestenerkennung ist die intuitivste Art der Drohnensteuerung, [@GestenerkennungIntuitiv] bei der man als Anwender am wenigsten überlegen und lernen muss, um diese zu beherrschen. Außerdem ist die Gestenerkennung erweiter- und modifizierbar und wohl auch für alle Besucher am unterhaltsamsten. Nach einem ausführlichen Brainstorming über mögliche zu verwendende Gesten mit dem Ergebnis, dass jeder im Team andere Gesten für besser hält, wurde klar, dass dies ein iterativer Prozess werden würde. Bei diesem wird zu Beginn erst einmal die Technologie erforscht werden, welche Gesten einfach, welche schwer und welche gar nicht umgesetzt werden können.

Grundsätzlich liegt der Fokus darauf, eine rein kamerabasierte Gestenerkennung zu implementieren, die keine zusätzliche Hardwareausstattung wie Datenhandschuhe [@dataglove] oder Controller [@leapmotioncontroller] erfordert, weil diese Art der Gestenerkennung nicht nur günstiger und einfacher umzusetzen ist, sondern auch stabiler und verlässlicher ist [@GestenerkennungIntuitiv].

Wie bei den meisten Projekten auch war die größte Herausforderung, den Beginn zu finden. Da wir im Team nur 2 Tellodrohnen hatten und eine für das Testen der Steuerung (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]) und die andere für die Einbindung ins eigene WLAN (Kapitel [[}5PA - Main#Ansteuerung mehrerer Tello-Drohnen]]) verwendet wurden, erfolgte die Erforschung der Gestenerkennung vorerst drohnenunabhängig. Im Nachhinein betrachtet war dies der größte Fehler des gesamten Projekts, der sowohl den Beginn als unnötig schwierig gestaltete, als auch die schwierige Interprozesskommunikation (Kapitel [[}5PA3 - Projektbeschreibung – Sina#Interprozesskommunikation]]) erforderlich machte. Wir gingen zu diesem Zeitpunkt davon aus, dass es wohl nicht so schwierig sein kann, die von meinem Programm erkannte Geste als Basis für die Steuerung der Drohne zu verwenden. Das war sehr realitätsfern, wie im letzten Abschnitt dieses Kapitels deutlich werden wird.

Durch die große Freiheit bei der Wahl der Programmiersprache und des vielversprechendsten Ansatzes entstand im Laufe der letzten Monate eine große Sammlung an Möglichkeiten zur Implementierung einer Gestenerkennung, die alle verschiedene Vor- und Nachteile haben und unterschiedlich schwierig umzusetzen und weiterzuentwickeln sind. Das Ergebnis dessen ist, abgesehen von einem großen Lerneffekt, eine gute Ausgangsbasis für die Weiterentwicklung einer Gestenerkennung in den nächsten Semestern sowie ein umfangreicher Überblick über verschiedene verwendbare Entwicklungsansätze, die im folgenden beschrieben werden.

## Technische Ausstattung

Die folgende Tabelle gibt einen Überblick über die allgemein verwendete technische Ausstattung für die Gestenerkennung, da diese eine große Rolle spielt, wie schnell und flüssig eine Geste erkannt wird und dementsprechend wie schnell die Drohne reagieren wird.

|  |  |
|----------------------------|------------------------------------------------------------------|
| p{9cm}}
            macOS | Sonoma 14.2.1 |
| Prozessor | 2,3 GHz 8-Code Intel Core i9 |
| Grafik | Intel UHD-Graphics 630 |
| Speicher | 16 GB 2667 MHz DDR4 |
| VMware Fusion | Ubuntu 20.04.5, 64-Bit |
| IDE | Visual Studio Code (VSC) |
| VSC Extensions | CMake Tools<br>CMake<br>JavaScript Debugger (Nightly)<br>Pylance<br>Python<br>Python Debugger<br>PlatformIO |

: Technische Ausstattung für die Gestenerkennung {#tbl:dokumentenversionen}

## Gestenerkennungsbasierte Drohnensteuerung in MediaPipe

Im Projekt von Nikita Kiselov [@nikitakiselov] wird Mediapipe verwendet, um eine Gestensteuerung für die Tellodrohne zu realisieren. Dieses Projekt entspricht abgesehen von den konkret verwendeten Gesten genau dem, was unser Projekt werden sollte. Geplant war, das Projekt als Ausgangsbasis zu verwenden und unseren Wünschen entsprechend abzuwandeln oder zu erweitern, was jedoch scheiterte. Nikita selbst hat das Projekt sehr gut dokumentiert und eine eigentlich sehr ausführliche Anleitung geschrieben, wie man es lauffähig machen und erweitern kann. Bedauerlicherweise jedoch verwendet er [Python 3.7](https://www.python.org/downloads/release/python-370/), welches das Lebensende erreicht hat und nicht mehr unterstützt wird. Dennoch war der Wille da, das vorhandene Projekt lauffähig zu machen, also galt es, einige Versuche zu unternehmen, die veraltete Pythonversion zu ersetzen. Neben dem Ansatz, Python 3.7 auf anderen Betriebssystemen zu installieren, wurde außerdem versucht, die Software auf verschiedene Weisen vom Sourcecode aus zu installieren. All diese Ansätze führten zu demselben Ergebnis: Das Programm lässt sich nicht mehr ausführen. Auf Ratschlag von Professor Lano hin, dass das Programm, wenn es so schwierig startet, wohl noch mehr Probleme mit sich bringen würden, selbst wenn wir diese Hürde meistern, ließen wir von dem Versuch ab und beschäftigten uns mit alternativen Entwicklungsansätzen.

## OpenCV und C++-Implementierung in VMware Fusion auf Ubuntu 20.04.5

Nach der von Python 3.7 verursachten Frustration und der Angst mit unserem Projekt könnte dasselbe passieren wie mit dem Programm von Nikita, war das Ziel, die Umsetzung der Gestenerkennung so bibliotheksunabhängig wie möglich zu machen. Das nächste Mittel der Wahl war OpenCV, der Open Computer Vision Library, die Algorithmen zur Bildverarbeitung, Objekterkennung, -verfolgung und -analyse bereitstellt. OpenCV ist zwar in C++ geschrieben, bietet aber die Möglichkeit, auch in anderen Programmiersprachen zu schreiben. Da C++ jedoch eine sehr hardwarenahe Programmiersprache ist und deshalb sehr schnell ist, wurde dieser Ansatz gewählt. Gerade zu Beginn war es mir noch nicht klar, dass es schon unheimlich viele verwendbare Lösungen gibt, die ich nutzen kann, und wollte so viel wie möglich selbst machen, um unsere Gestenerkennung vollumfänglich zu verstehen und erweitern zu können. Da aus den vorherigen Semestern schon eine lauffähige virtuelle Maschine mit Ubuntu eingerichtet war, in der C und C++ flüssig läuft, wurde dort  [OpenCV](https://docs.opencv.org/4.8.0/d1/dfb/intro.html) installiert und die ersten Bildverarbeitungsoperationen für die Gestenerkennung programmiert. Nach dem Kompilieren wurde sofort klar, dass sich die virtuelle Maschine nicht eignet, weil das angezeigte Kamerabild sehr ruckelte und Latenzen aufwies, weswegen eine Echtzeiterkennung von vorn herein schon ausgeschlossen war.

Aus dem Fehler lernend wurde von nun an Mac OS ohne virtuelle Maschine verwendet und versucht, der C++-Code auf dem Mac ausführbar zu machen. Hierbei gab es einige Anlaufschwierigkeiten, weil die OpenCV-Bibliotheken nicht gefunden wurden, CMake bereits in einer anderen Version vorhanden war und nicht kompatibel mit OpenCV war und es mir nur möglich war, den Code lauffähig zu machen, indem das Projekt innerhalb des heruntergeladenen OpenCV-Library-Ordners verschoben wurde. Nach einiger Zeit der Frustration schon zu Beginn des Projektes und dem Scheitern, Beispielprogramme lauffähig zu bekommen, wurde klar,  dass eine neue Herangehensweise erforderlich war.

## Echtzeit Gestenerkennung mit Tensorflow.js, React.js, Fingerpose und Handpose
Dank der Arbeit zur Echtzeit-Gestenerkennung von Nicholas Renotte [@NicholasRenotte] stieß ich auf React.js in Kombination mit Tensorflow.js, Fingerpose und Handpose.

React.js ist eine JavaScript Bibliothek, die der Entwicklung von im Browser angezeigten Benutzeroberflächen dient. In der im folgenden beschriebenen Anwendung dient React.js dazu, das Kamerabild in einem Browserfenster anzuzeigen. [Tensorflow.js](https://www.tensorflow.org) dagegen ist eine JavaScript Bibliothek, die es ermöglicht, eigene Maschine-Learning Modelle zu erstellen und zu trainieren. MediaPipe [Handpose](https://github.com/tensorflow/tfjs-models/tree/master/handpose) ist eine Bibliothek von Google, die auf maschinellem Lernen basiert und entwickelt wurde, um die Positionen und Orientierungen der Hände in Echtzeit in Bildern oder Videostreams zu erkennen. Außerdem ermöglicht es die präzise Lokalisierung von Gelenkpunkten (Handlandmarks) wie Fingerkuppen, Handgelenken und Zwischengelenken, die dann von  [Fingerpose](https://github.com/andypotato/fingerpose) interpretiert werden, um verschiedene Handgesten zu identifizieren und zu kategorisieren [@fingerpose].
Genauer gesagt werden durch Handpose 21 Gelenkpunkte identifiziert, von denen jeder Finger von der Fingerspitze an bis zur Hand 4 Gelenkpunkte hat und der Handballen ein eigener Gelenkpunkt ist.

| ![[GesturesHandpose.png]] |
|---|
| Handpose Gelenkpunkte |

Der folgende Codeausschnitt zeigt Teile des von mir erstellten Hand-Meshs, welches die eben erwähnten Gelenkpunkte in verschiedenen Größen und Farben dargestellt, um die Genauigkeit der Handpose-Gelenkpunkte jederzeit visuell überprüfen zu können. Anders als bei vorgefertigten Meshes, die für jeden Gelenkpunkt die gleiche Größe und Farbe haben, lässt sich hier gut erkennen, welcher Finger von Handpose wie gut erkannt wird oder ob Finger beispielsweise verwechselt wurden.

```java
const fingerjoint_style = {
  [capitate]: { color: "black", size: 15 },

  // Blue Thumb
  1: { color: "#001f3f", size: 10 },
  2: { color: "#003366", size: 8 },
  3: { color: "#004080", size: 6 },
  4: { color: "#66a3ff", size: 4 },

  // Green IndexFinger
  5: { color: "#006400", size: 10 },
  6: { color: "#008000", size: 8 },
  7: { color: "#009900", size: 6 },
  8: { color: "#66ff66", size: 4 },

  // Purple MiddleFinger
  9: { color: "#4b0082", size: 10 },
  10: { color: "#6a0dad", size: 8 },
  11: { color: "#8a2be2", size: 6 },
  12: { color: "#d8bfd8", size: 4 },

  // Red RingFinger
  13: { color: "#8b0000", size: 10 },
  14: { color: "#b22222", size: 8 },
  15: { color: "#ff0000", size: 6 },
  16: { color: "#ff6666", size: 4 },

  // Orange Pinky
  17: { color: "#ff4500", size: 10 },
  18: { color: "#ff6600", size: 8 },
  19: { color: "#ff9933", size: 6 },
  20: { color: "#ffd699", size: 4 },
};
```

: Individueller Fingergelenkstyle der Handposegelenke

Abgesehen von dem einfachen Zugriff auf die Gelenkpunkte sorgt Fingerpose dafür, dass man eigene Gesten auch sehr einfach selbst erstellen kann.
Der unten gezeigte Code demonstriert dies beispielhaft mit der Geste "Rock", wie sie in dem Spiel "Schere, Stein, Papier" verwendet wird.
Der Daumen wird halb gekrümmt definiert mit einer hohen Vertrauenswahrscheinlichkeit von 1.0. Darüber hinaus akzeptiert Fingerpose eine geringere Krümmung des Daumens mit einer Vertrauenswahrscheinlichkeit von 0.5 für den Fall, dass der Daumen nicht in den gekrümmten Fingern steckt, sondern oben drauf liegt.
Alle anderen Finger werden als vollständig gekrümmt definiert, wobei sowohl eine volle Krümmung als auch eine halbe Krümmung mit hoher Vertrauenswahrscheinlichkeit vorliegt, jedoch mit etwas geringerer Wahrscheinlichkeit als beim Daumen.

```javascript
// thumb: half curled
// accept no curl with a bit lower confidence
rockGesture.addCurl(Finger.Thumb, FingerCurl.HalfCurl, 1.0);
rockGesture.addCurl(Finger.Thumb, FingerCurl.NoCurl, 0.5);

// all other fingers: curled
for (let finger of [Finger.Index, 
                    Finger.Middle, 
                    Finger.Ring, 
                    Finger.Pinky]) {
  rockGesture.addCurl(finger, FingerCurl.FullCurl, 1.0);
  rockGesture.addCurl(finger, FingerCurl.HalfCurl, 0.9);
}
```

: Rock Geste mit Fingerpose

Insgesamt ist die React.js Variante sehr beeindruckend und anders als die vorherigen Ansätze vielversprechend und spaßig. Die Bibliothek bietet eine einfache Handhabung und ermöglicht die direkte Darstellung im Browser, was viele Möglichkeiten eröffnet, diese Informationen ansprechend zu gestalten. Besonders beeindruckend sind die Geschwindigkeit und die Genauigkeit der Gestenerkennung.
Zufrieden mit den ersten zuverlässig erkannten Gesten ging es als nächsten Schritt darum, mit den vorhandenen Gesten die Drohne zu steuern. Das Repository zu diesem Abschnitt findet sich
[hier](https://github.com/sinamatic/DroneVerse2/tree/main/gestures).

### Interprozesskommunikation
Die Interprozesskommunikation bezeichnet den Versuch, zwischen der Gestenerkennung in React.js mittels JavaScript die Drohnensteuerung (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]) entsprechend auszuführen. Hierfür sollte die von React.js erkannte Geste als Output dem Pythoncode der Drohnensteuerung als Input dienen, damit für die Zwischenpräsentation eine Gestensteuerung gezeigt werden kann. Dieser Versuch verursachte gleich zwei Probleme: Einerseits ließ sich die Drohne nach aktuellem Stand nur durch das drohneneigene WLAN ansprechen, welches keine Internetverbindung hat. Dem zur Folge musste die React.js-Anwendung offline funktionieren. Grundsätzlich wurde diese Funktion vor Implementierung der Gestenerkennung zufriedenstellend getestet, jedoch nicht mehr nach der Verwendung des neuronalen Netzes Handpose. Es wurde davon ausgegangen, dass die Installation weiterer Module deren vollständigen Download bewirkt, was leider eine Fehleinschätzung war. Die Handpose-Bibliothek lädt beim Aufruf der Funktion `const net = await handpose.load();` die zugehörigen neuronalen Netze aus dem Internet herunter. Das eigenständige Herunterladen der neuronalen Netze und das Austauschen der Quelle in der Bibliothek schlug leider fehl, sodass sich die App nicht mehr starten ließ. Nach Rücksprache mit Herrn Lano wurde versucht, statt der lokalen Bereitstellung des neuronalen Netzes einen Server zu verwenden, auf dem die Daten liegen. Auch dieser Ansatz bleib leider erfolglos und aufgrund der kürze der Zeit bis zur Präsentation wurde beschlossen, keine weitere Zeit hierfür zu verschwenden, weil die Drohne ohnehin bald ins eigene WLAN eingebunden werden wird und die Offlinefunktion dann nicht mehr nötig ist.

Der nächste Schritt war es dann, die erkannte Geste online an ein Pythonskript zu schicken. Der erste Versuch war es, diese Datenübergabe durch die Simulation eines Tastendruckes zu simulieren. Die React-Anwendung sollte bei einer erkannten Geste eine Taste drücken, welche dann vom Pythonskript als Flugbefehl interpretiert werden sollte. Dies klappte jedoch leider nicht. React gab zwar aus, es würde eine Taste gedrückt werden, jedoch wurde dieser Tastendruck im restlichen Betriebssystem nicht erkannt. Man konnte also weder ein Textdokument beschreiben, noch den Input für Flugbefehle verwenden. Weitergehende Recherche machte deutlich, dass dies aufgrund der Browsersicherheit gewünscht ist.
Anschließend wurde parallel an zwei neuen Ansätzen gearbeitet: einerseits die standardmäßige Verwendung eines Servers, über den der Datenaustausch stattfindet und andererseits der direkte Aufruf eines Pythonskripts innerhalb der React-Anwendung mittels Pyodide.

Die Einrichtung eines Servers, an den Daten von React.js gesendet und von dem Daten für die Drohnensteuerung empfangen werden können, gestaltete sich in der Kürze der Zeit als zu schwierig. Wir testeten Ansätze mit Java und Python, benötigen aber noch einige Recherche, wie genau man Daten von und an einen Server senden kann.

Der Aufruf eines Python Skripts innerhalb einer React.js Anwendung dagegen gelang nach einiger Recherche unerwartet einfach. Das Projekt [Pyodide](https://pyodide.org/en/stable/project/about.html) ermöglicht es, Python-Code in Webanwendungen auszuführen, indem es eine vollständige Python-Laufzeitumgebung in WebAssembly kompiliert. So können Entwickler Python-Code direkt im Browser auszuführen, ohne dass eine separate Python-Installation auf dem Server oder Client erforderlich ist.

Die Implementierung des Pythonskripts gelang mithilfe des Youtube Tutorials von [AkashBhat](https://www.youtube.com/watch?v=VFLeF5Pu34A). Der folgende Codeausschnitt zeigt die erfolgreiche Ausführung des Pythonskripts main.py in der React.js Anwendung. Testweise erfolgt hier nur als Ausgabe nur ein Python Printbefehl, welcher jedoch künftig durch die konkrete Steuerung der Drohne ersetzt werden kann.

```bash
import script from "./python/main.py";

( Teile fehlen )

const runScript = async (code) => {
  if (!pyodideInstance) {
    pyodideInstance = await window.loadPyodide({
      indexURL: 
      "https://cdn.jsdelivr.net/pyodide/v0.18.1/full/",
    });
  }

  return await pyodideInstance.runPythonAsync(code);
};

( Teile fehlen ) 

  async function handleDetectedGesture(hand) {
    const estimatedGesture = await estimateGesture(hand);
    handleEstimatedGesture(estimatedGesture);

    if (estimatedGesture.gestures.length > 0) {
      const { name } = estimatedGesture.gestures[0];
      if (name === "thumbs_up") {
        const pythonCode = `
                result = thumbs_up()
                result
            `;
        const result = await runScript(pythonCode);
        console.log(`Python result: ${result}`);
      }
    }
  }
```

: Pythonintegration in React.js

| ![[Python_in_React_Bild.png]] |
|---|
| Ausgabe eines Pythonskripts in einer React.js Anwendung |

Sowohl der Ansatz des Servers als auch die Ausführung der Pythonfunktionen in React.js sind vielversprechend und werden im folgenden Projektsemester weiterentwickelt. Aufgrund unseres überarbeitungsbedürftigen Zeitmanagements jedoch musste für die Zwischenpräsentation ein neuer Ansatz umgesetzt werden, der keine Interprozesskommunikation erfordert.

## Python mit TensorFlow
Die letzte verfolgte Strategie ist die Implementierung einer Gestenerkennung direkt in Python ohne Interprozesskommunikation (Kapitel [[}5PA3 - Projektbeschreibung – Sina#Interprozesskommunikation]]). Aufgrund der gesammelten Informationen über die Zuverlässigkeit von Tensorflow in React.js wurde eine vorhandene Gestenerkennung gesucht, die bereits ein fertiges neuronales Netz verwendet. Das Tutorial von TechVidvan [@techvidvan] wurde als Ausgangsbasis verwendet und um die bereits vorhandene Drohnensteuerung (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]) erweitert. Zufriedenstellend ist diese Lösung jedoch nicht, weswegen sie lediglich für die Zwischenpräsentation als Proof-of-Concept diente. Es ist auf diese Weise zwar möglich, die vorgefertigten 10 Gesten zuverlässig zu erkennen, eigene Gesten zu erstellen ist jedoch nicht möglich. Darüber hinaus soll weiterhin an der Gestenerkennung und der Drohnensteuerung unabhängig voneinander entwickelt werden, weil dies die Aufgabenteilung wie auch die Versionsverwaltung erleichtert.
Für die Präsentation konnten wir jedoch eine einfache Anwendung erstellen. Die Gestenerkennung funktionierte recht gut, allerdings stießen wir auf das Problem, dass der Befehl zum Abheben der Drohne zu oft und zu schnell gesendet wurde, was manchmal zu Fehlern führte. Dies konnte jedoch durch den Auto-Start der Drohne beim Programmstart erfolgreich gelöst werden.
Das zugehörige Repository ist [hier](https://github.com/sinamatic/DroneVerse2/blob/drone/drone/GestureRecognitionDrone.py) zu finden.

## Resümee und Ausblick
Zusammenfassend gibt es zwei weiterentwicklungswerte Ansätze für die Gestenerkennung. Ungeachtet der persönlichen Abneigung Python gegenüber ließ sich auf diese Weise eine schnelle und präzise Gestenerkennung mit zu Grunde liegendem Tensorflow realisieren. Der Vorteil der nicht mehr nötigen Interprozesskommunikation lässt sich nicht abstreiten.
Genauso eignet sich die React.js Gestenerkennung für die Weiterentwicklung, auch wenn dies einmalig die Entwicklung einer Interprozesskommunikation erforderlich macht, die dann jedoch vermutlich für einige zukünftige Projekte verwendet werden kann.

Eine weitere Möglichkeit, die untersucht werden sollte, ist die Verwendung von ROS für die Interprozesskommunikation [@newGestures].
[ROS](https://ros.org) (Robot Operating System) ist ein Open-Source-Roboter-Entwicklungsframework, das eine Vielzahl von Werkzeugen, Bibliotheken und Konventionen für den Bau von Robotersystemen bereitstellt und verschiedene Programmiersprachen wie C++, Python und mehr unterstützt. ROS bietet außerdem eine umfangreiche Sammlung von Paketen für Funktionen wie Sensorverarbeitung, Navigation und Steuerung und ist der aktuelle Stand der Technik in der Entwicklung von autonomen Roboter- und Drohnenlösungen [@eduart]. Bisher hatte die Recherche zur Verwendung von ROS eine geringe Priorität, hauptsächlich wegen des nötigen Einrichtungsaufwandes. ROS wird nur von Linux Distributionen unterstützt und die Verwendung einer virtuellen Maschine ist wie bereits erwähnt aufgrund der Kameralatenzen keine Option. Darüber hinaus ist die Verwendung von ROS für unsere Projektarbeit nach Aussage von Professor Lano möglicherweise „Overkill“.
Zu guter Letzt ist die Definition und Implementierung von passenden Gesten für die Drohnensteuerung noch auszubauen. Möglicherweise bietet es sich hier an, ein eigenes neuronales Netz zu erstellen und mit Daten zu füttern.

# Technische Komponenten der Tello Drohne

(Maximilian Richter)<br>
Am Anfang des Projekts wurden uns von Professor Lano neben den in Kapitel [[}5PA - Main#Quadcopter]] erwähnten Quadcoptern auch zwei Tello-Drohnen vom Hersteller DJI zur Verfügung gestellt.
Diese eignen sich aufgrund ihrer weit entwickelten Open Source Bibliotheken, der Robustheit und nicht zuletzt ihres vergleichsweise geringen Preises hervorragend für studentische Projekte [@TelloDroneEducation].

Zunächst galt es aber, die Spezifikationen der Drohne mit den Anforderungen für das Projekt zu vergleichen.

Folgende Komponenten sind in der Tello Drohne verbaut [@TelloTechSpecs]:

- HD-Kamera
- Barometer
- Ultraschallsensor
- Netzwerk-Chip (802.11n Wi-Fi, 2,4 GHz)
- Status LED
- Akku

Im Folgenden wird auf die einzelnen Bauteile in Bezug auf unser Projekt eingegangen.

## HD Kamera
Die Kamera der Tello-Drohne nimmt Fotos mit 5 Megapixel auf, hat ein Sichtfeld von 82,6° und überträgt Videos in HD 720p [@TelloTechSpecs].
Aufgrund des Ziels, mit der Drohne zu interagieren, ist diese integrierte Kamera für das Projekt unabdingbar.<br>
Weil zunächst ein Proof of Concept für die erfolgreiche Gestensteuerung wichtig war, verzichteten wir jedoch vorerst darauf, die Videodaten der Drohne für die Gestenerkennung zu analysieren.<br>
Als vereinfachte Alternative wurde die Webcam des steuernden Laptops verwendet.

## Barometer
Das Barometer wird verwendet, um die Höhe der Drohne im Raum festzustellen.<br>
Dafür misst der Luftdrucksensor den sich verändernden Luftdruck, stellt einen Bezug zwischen Luftdruck und Höhe her und übermittelt den resultierenden Höhenunterschied an die Drohne.

## Ultraschallsensor
Der Ultraschallsensor ist an der Unterseite der Drohne angebracht und findet seine Anwendung in der Abstandsmessung.<br>
Das ist wichtig, um den Abstand der Drohne zu Gegenständen unter ihr feststellen zu können.
Dafür sendet der Sensor einen hochfrequenten Schallimpuls aus, welcher von Oberflächen reflektiert wird. Anschließend wird anhand der Zeit, die der Schall benötigt, um wieder zum Sensor zu gelangen, der Abstand berechnet.

## Netzwerkchip
Die Verbindung zwischen Tello-Drohne und PC erfolgt per WLAN auf dem 2,4 GHz Frequenzband [@TelloTechSpecs].<br>
Schon früh war klar, dass dieses Detail zu Problemen führen könnte.<br>
Die meisten Geräte (Handys, Laptops usw.) benutzen nämlich eben jenes Frequenzband für ihre WLAN-Verbindung. Wenn nun bei einer Präsentation der Drohne viele Personen mit eingeschaltetem WLAN anwesend wären, könnte dies durch Überlastung des Frequenzbands zu Latenzen bei der Steuerung der Drohne führen.<br>
Lösen lässt sich dieses Problem dennoch recht einfach, indem wir Besucher unserer Präsentation bitten, ihre mobilen Geräte in den Flug-Modus bzw. auszuschalten.
<br>
<br>
<br>
<br>
## Status LED
Frontal an der Drohne ist eine Status LED angebracht.<br>
Obwohl sie für das Projekt nicht zwingend notwendig ist, bietet uns diese LED Möglichkeiten, das Ausführen von Befehlen transparenter zu gestalten.<br>
Es ist geplant, bestimmte Farben spezifischen Steuerungsbefehlen der Drohne zuzuordnen.
So bekommen Anwender von der Drohne Echtzeit-Feedback, welche Geste im Moment erkannt wird bzw. welcher Befehl ausgeführt wird.<br>
Eine mögliche intuitive Farbzuordnung der Standardkommandos wäre beispielsweise:

- Blau (Himmel) - Drohne fliegt nach oben
- Grün (Boden) - Drohne fliegt nach unten
- Rot (Anfangsbuchstabe R) - Drohne fliegt nach rechts
- Lila (Anfangsbuchstabe L) - Drohne fliegt nach links

## Akku
Die Tello-Drohne verfügt über einen Akku mit einer Kapazität von 1,1 Ah bei 3,8V Spannung. Aufgeladen wird dieser über einen Micro-USB Anschluss.<br> Laut Hersteller reicht die Kapazität für eine durchgehende Flugzeit von 13 Minuten.<br> Glücklicherweise ist der Akku herausnehmbar, weshalb auch längere Präsentationen unseres Projekts mit mehreren Akkus durchführbar sind [@TelloTechSpecs].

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

Nachdem eine funktionierende Gestenerkennung programmiert wurde, bei der für erkannte Gesten ein Tastendruck simuliert wird (siehe Kapitel [[}5PA3 - Projektbeschreibung – Sina#Interprozesskommunikation]]), galt es eine Steuerung für die Drohne, basierend auf dem Tastatur-Input, zu realisieren.<br>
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
Mithilfe dieser Module lässt sich die Drohne nun über den Tastatur-Input steuern, allerdings galt es noch, den in der Gestenerkennung simulierten Tastendruck an dieses Python Programm zu übergeben. (siehe Kapitel [[}5PA3 - Projektbeschreibung – Sina#Interprozesskommunikation]])

<!-- seitenumbruch -->

## Steuerungs-Ablauf

| ![[Flowchart_Drohnensteuerung.png\|scale=0.29]] |
|---|
| Flowchart Ablauf Drohnensteuerung |
