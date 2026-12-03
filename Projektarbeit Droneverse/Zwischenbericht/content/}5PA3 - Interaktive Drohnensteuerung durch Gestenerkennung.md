# Interaktive Drohnensteuerung durch Gestenerkennung

(Sina Steinmüller)

Nachdem das anfängliche Projektmanagement nun eingerichtet war, begann die Arbeit am Projekt. Das folgende Kapitel beschreibt die Planung und Entwicklung der interaktiven Drohnensteuerung. Es gibt viele Möglichkeiten, den Interaktionsaspekt umzusetzen, wie z. B. Sprachsteuerung [@SprachsteuerungDrohne], Gesichtserkennung [@GesichtserkennungDrohne], Körpersteuerung [@KörpersteuerungDrohne]  oder die von uns gewählte Gestenerkennung. Die Gestenerkennung ist die intuitivste Art der Drohnensteuerung, [@GestenerkennungIntuitiv] bei der man als Anwender am wenigsten überlegen und lernen muss, um diese zu beherrschen. Außerdem ist die Gestenerkennung erweiter- und modifizierbar und wohl auch für alle Besucher am unterhaltsamsten. Nach einem ausführlichen Brainstorming über mögliche zu verwendende Gesten mit dem Ergebnis, dass jeder im Team andere Gesten für besser hält, wurde klar, dass dies ein iterativer Prozess werden würde. Bei diesem wird zu Beginn erst einmal die Technologie erforscht werden, welche Gesten einfach, welche schwer und welche gar nicht umgesetzt werden können.

Grundsätzlich liegt der Fokus darauf, eine rein kamerabasierte Gestenerkennung zu implementieren, die keine zusätzliche Hardwareausstattung wie Datenhandschuhe [@dataglove] oder Controller [@leapmotioncontroller] erfordert, weil diese Art der Gestenerkennung nicht nur günstiger und einfacher umzusetzen ist, sondern auch stabiler und verlässlicher ist [@GestenerkennungIntuitiv].

Wie bei den meisten Projekten auch war die größte Herausforderung, den Beginn zu finden. Da wir im Team nur 2 Tellodrohnen hatten und eine für das Testen der Steuerung (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]) und die andere für die Einbindung ins eigene WLAN (Kapitel [[}5PA - Main#Ansteuerung mehrerer Tello-Drohnen]]) verwendet wurden, erfolgte die Erforschung der Gestenerkennung vorerst drohnenunabhängig. Im Nachhinein betrachtet war dies der größte Fehler des gesamten Projekts, der sowohl den Beginn als unnötig schwierig gestaltete, als auch die schwierige Interprozesskommunikation (Kapitel [[}5PA3 - Interaktive Drohnensteuerung durch Gestenerkennung#Interprozesskommunikation]]) erforderlich machte. Wir gingen zu diesem Zeitpunkt davon aus, dass es wohl nicht so schwierig sein kann, die von meinem Programm erkannte Geste als Basis für die Steuerung der Drohne zu verwenden. Das war sehr realitätsfern, wie im letzten Abschnitt dieses Kapitels deutlich werden wird.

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
Die letzte verfolgte Strategie ist die Implementierung einer Gestenerkennung direkt in Python ohne Interprozesskommunikation (Kapitel [[}5PA3 - Interaktive Drohnensteuerung durch Gestenerkennung#Interprozesskommunikation]]). Aufgrund der gesammelten Informationen über die Zuverlässigkeit von Tensorflow in React.js wurde eine vorhandene Gestenerkennung gesucht, die bereits ein fertiges neuronales Netz verwendet. Das Tutorial von TechVidvan [@techvidvan] wurde als Ausgangsbasis verwendet und um die bereits vorhandene Drohnensteuerung (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]) erweitert. Zufriedenstellend ist diese Lösung jedoch nicht, weswegen sie lediglich für die Zwischenpräsentation als Proof-of-Concept diente. Es ist auf diese Weise zwar möglich, die vorgefertigten 10 Gesten zuverlässig zu erkennen, eigene Gesten zu erstellen ist jedoch nicht möglich. Darüber hinaus soll weiterhin an der Gestenerkennung und der Drohnensteuerung unabhängig voneinander entwickelt werden, weil dies die Aufgabenteilung wie auch die Versionsverwaltung erleichtert.
Für die Präsentation konnten wir jedoch eine einfache Anwendung erstellen. Die Gestenerkennung funktionierte recht gut, allerdings stießen wir auf das Problem, dass der Befehl zum Abheben der Drohne zu oft und zu schnell gesendet wurde, was manchmal zu Fehlern führte. Dies konnte jedoch durch den Auto-Start der Drohne beim Programmstart erfolgreich gelöst werden.
Das zugehörige Repository ist [hier](https://github.com/sinamatic/DroneVerse2/blob/drone/drone/GestureRecognitionDrone.py) zu finden.

## Resümee und Ausblick
Zusammenfassend gibt es zwei weiterentwicklungswerte Ansätze für die Gestenerkennung. Ungeachtet der persönlichen Abneigung Python gegenüber ließ sich auf diese Weise eine schnelle und präzise Gestenerkennung mit zu Grunde liegendem Tensorflow realisieren. Der Vorteil der nicht mehr nötigen Interprozesskommunikation lässt sich nicht abstreiten.
Genauso eignet sich die React.js Gestenerkennung für die Weiterentwicklung, auch wenn dies einmalig die Entwicklung einer Interprozesskommunikation erforderlich macht, die dann jedoch vermutlich für einige zukünftige Projekte verwendet werden kann.

Eine weitere Möglichkeit, die untersucht werden sollte, ist die Verwendung von ROS für die Interprozesskommunikation [@newGestures].
[ROS](https://ros.org) (Robot Operating System) ist ein Open-Source-Roboter-Entwicklungsframework, das eine Vielzahl von Werkzeugen, Bibliotheken und Konventionen für den Bau von Robotersystemen bereitstellt und verschiedene Programmiersprachen wie C++, Python und mehr unterstützt. ROS bietet außerdem eine umfangreiche Sammlung von Paketen für Funktionen wie Sensorverarbeitung, Navigation und Steuerung und ist der aktuelle Stand der Technik in der Entwicklung von autonomen Roboter- und Drohnenlösungen [@eduart]. Bisher hatte die Recherche zur Verwendung von ROS eine geringe Priorität, hauptsächlich wegen des nötigen Einrichtungsaufwandes. ROS wird nur von Linux Distributionen unterstützt und die Verwendung einer virtuellen Maschine ist wie bereits erwähnt aufgrund der Kameralatenzen keine Option. Darüber hinaus ist die Verwendung von ROS für unsere Projektarbeit nach Aussage von Professor Lano möglicherweise „Overkill“.
Zu guter Letzt ist die Definition und Implementierung von passenden Gesten für die Drohnensteuerung noch auszubauen. Möglicherweise bietet es sich hier an, ein eigenes neuronales Netz zu erstellen und mit Daten zu füttern.
