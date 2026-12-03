# Gestenerkennung

(Sina Steinmüller)<br>
Gestenerkennungstechnologie ist heutzutage ein stark erforschtes Themengebiet, das die Computer-Mensch-Interaktion verbessern soll. Aktuell verwendet wird die Gestenerkennung in vielen Bereichen wie beispielsweise der Virtual Reality [@droneunity], der Robotersteuerung [@gestureRobot], der Computer oder Tablet Steuerung und vielen anderen Bereichen [@GestenerkennungIntuitiv].

Es gibt viele verschiedene Ansätze zur Entwicklung einer guten Gestenerkennung. Einer davon ist der Einsatz von hochwertigem, jedoch kostspieligem Equipment. Hierfür haben sich im Bereich der Kameras überwiegend Tiefenkameras etabliert [@depthcam], [@depthimage]. Beispiele hierfür sind die [Intel RealSense](https://www.intel.com/content/www/us/en/architecture-and-technology/realsense-overview.html) [@realsensecam] und die [Oak-D](https://www.link-to-oak-d.com) [@oakdcam]. Beide der Kameras ermöglichen eine genauere Erfassung von Bewegungen durch Tiefeninformationen. Während die Intel RealSense Kamera vor allem für verschiedene Anwendungen wie Robotik, Augmented Reality und 3-D-Scanning eingesetzt wird, ist die Oak-D Kamera eher für Entwickler von künstlicher Intelligenz und Robotik konzipiert.

Abgesehen vom Einsatz verschiedener Kameramodelle ist auch die Entwicklung neuer, kostengünstigerer Sensoren [@gestenarmband] für die Gestenerkennung ein breit gefächertes Thema. Im Bezug auf die Gestensteuerung der Tellodrohne [@standdertechnikgestetello] wird deutlich, dass wir uns bereits ziemlich nah am Stand der Technik befinden, wie ein Paper zur Nutzung von Mediapipe und dem Versuch, 7 Gesten zu implementieren, obwohl das neuronale Netz nur für 6 Gesten ausgelegt ist [@mediapipegestures], zeigt. Es gibt hierfür jedoch noch sehr viel Luft nach oben im Bezug auf die genaue Art und Weise der Implementierung der Gestenerkennung. So ist beispielsweise auch die Erkennung der Region of Interest, abhängig von der Körpermitte, ein möglicher erforschenswerter Ansatz [@roigesture].

# Drohnensteuerung

(Maximilian Richter)<br>
Auch in die Drohnensteuerung und die damit einhergehenden Möglichkeiten wird viel Forschungsarbeit investiert.
Im Folgenden wird auf aktuelle Erfolge, sowohl im Bereich der Drohnen allgemein, als auch im Bereich von Drohnenschwärmen eingegangen.
Außerdem werden die EU-Regelungen zum Umgang mit Drohnen erörtert.

## Drohne (allgemein)

Drohnen finden heutzutage weitreichende Einsatzmöglichkeiten. Zum Beispiel in der medizinischen Notversorgung, bei der Drohnen in der Zukunft eine große Rolle bei der Erst-Versorgung von Patienten spielen könnten [@medicaldrone].
Auch für das Auffinden verunglückter Personen wurden bereits funktionierende Konzepte mittels der Verwendung von „Deep CNN Detection“ entwickelt [@medicalsearchdrone].<br>
In der Landwirtschaft spielen Drohnen mittlerweile ebenfalls eine Rolle. Der Weltmarktführer in der Drohnenherstellung „DJI“ hat bereits unter der Modellreihe „DJI Agriculture“ mehrere Drohnen veröffentlicht, die den Ernteschutz und die Pflanzeninspektion vereinfachen und verbessern sollen. Eine höhere Erntequalität, geringere Betriebskosten, sowie eine höhere Ertragsrate sollen ebenfalls möglich sein [@dji].<br><br>
Die Verwendung von Drohnen unterliegt in Europa strengen Richtlinien.
So benötigt man ab einer Startmasse von 250 Gramm einen Kompetenznachweis, umgangssprachlich auch „Drohnenführerschein“ genannt.<br>
Drohnen werden in drei Betriebskategorien unterteilt [@richtlinien]:

- „Offen“:<br> Startmasse < 25kg, innerhalb der Sichtweite, Höhe < 120m
- „Speziell“:<br> Startmasse > 25kg, außerhalb der Sichtweite
- „Zulassungspflichtig“:<br> große, schwere Drohnen, z.B. zur Beförderung von Personen/gefährlichen Gütern

Drohnen der Kategorien „Speziell“ und „Zulassungspflichtig“ unterliegen grundsätzlich einer Registrierungspflicht. Drohnen der „offenen“ Kategorie sind registrierungspflichtig ab 250 Gramm, wenn sie mit einem Sensor, der personenbezogene Daten erfassen kann ausgestattet sind (z.B. Kamera).<br>
Genehmigungen müssen für den Betrieb von Drohnen der Kategorie „Speziell“ und „Zulassungspflichtig“ eingeholt werden. „Offene“ Drohnen unterliegen keiner Genehmigungspflicht [@richtlinien].

## Drohnenschwarm
(Lisa Berbig)<br>
Durch den Bedeutungsgewinn von Drohnen in den verschiedenen Bereichen stellt sich auch die Frage, wie es möglich ist, mehrere Drohnen untereinander zu koordinieren.

Ein prominentes Forschungsgebiet zu diesem Thema ist das der ‚Swarm Robotics‘, in dem man sich an Methoden der Bionik bedient. Dafür wird das Verhalten von Schwärmen in der Natur, wie beispielsweise Vogelschwärmen oder Fischschwärmen, nachgeahmt und auf Roboter, zu welchen auch Drohnen zählen, angewendet.<br>
Dieses Forschungsgebiet hat seinen Ursprung zwar bereits in den 1990er-Jahren, gewann aber erst mit der Jahrtausendwende an Bedeutung. Aktueller Gegenstand der wissenschaftlichen Arbeit ist die Untersuchung der Funktionsweisen und Mechanismen von in der Natur vorkommenden Schwärmen.<br>
Zukünftige Herausforderungen für die Forschung werden unter anderem die Sicherheit im Sinne von Schutz vor Kontrollübernahme der Drohnen durch Cyberangriffe und auch Datenschutz darstellen, aber auch die Implementierung von Machine Learning oder die Interaktion eines Drohenschwarms mit Menschen.[@SwarmRobotics]

Auch die Robustheit der Netzwerke, über die Drohnen gesteuert werden, ist Thema der aktuellen Forschung. Besonders beim Einsatz von Drohnen beispielsweise in Krisengebieten, ist nicht immer eine stabile Netzwerkverbindung gegeben, weshalb hierfür nach verschiedenen Lösungsansätzen gesucht wird.[@RobustheitNetzwerke]

Das Thema der Steuerung von Drohnenschwärmen ist also ein noch nicht vollständig erforschtes Gebiet, welches auch in Zukunft noch eine bedeutende Rolle spielen wird.
