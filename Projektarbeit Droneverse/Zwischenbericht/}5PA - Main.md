---
vorlage: "[[Ohm Thesis EN]]"
zweiseitig: false
lang: de-DE
classoption:
  - fontsize=12pt
title: DRONEVERSE
art: Projektbericht im Studiengang Media Engineering
author:
  - Sina Steinmüller, 3637368
  - Tobias Schwarz, 3627943
  - Maximilian Richter, 3642353
  - Lisa Berbig, 3627969
  - Anusha Kanagarasa, 3631692
  - Katharina Hölzl, 3579055
fakultaet: Fakultät Elektrotechnik Feinwerktechnik Informationstechnik
betreuer: Prof. Dr. (USA) Ralph Lano
logo: "[[_Projektbericht DroneVerse/thesis-template/figures/ohm-logo.png]]"
toc-depth: 2
bibliography: "}5PA-bib.bib"
csl: ieee-gruppiert
literatur-titel: Bibliographie
tabellenstil: linien
codestil: listings
include-before: |
  ```{=latex}
  \renewcommand{\figurename}{Abbildung}
  \crefname{figure}{Abbildung}{Abbildungen}
  \Crefname{figure}{Abbildung}{Abbildungen}
  \crefname{table}{Tabelle}{Tabellen}
  \crefname{chapter}{Kapitel}{Kapitel}
  \crefname{section}{Abschnitt}{Abschnitte}
  \crefname{subsection}{Abschnitt}{Abschnitte}
  \crefname{subsubsection}{Abschnitt}{Abschnitte}
  \crefname{lstlisting}{Listing}{Listings}
  ```
---

%% Zwischenbericht DroneVerse – Inhaltsverzeichnis.
   Vorlage wie die Bachelorarbeit (Ohm Thesis EN). Deutsche Bezeichnungen
   (Abbildung, Kapitel …) über include-before im YAML-Kopf.

   PDF bauen (Terminal, in diesem Ordner):
     ../../_templates/Pandoc/build.sh "}5PA - Main.md"
     ../../_templates/Pandoc/watch.sh "}5PA - Main.md"   (bei jedem Speichern) %%

# Einführung [[}5PA1 - Einführung]]

# Corporate Identity

## Markenidentität [[}5PA2 - Markenidentität]]
## Das Logo [[}5PA2 - Das Logo]]
## Farbsystem [[}5PA2 - Farbsystem]]
## Typografie [[}5PA2 - Typografie]]
## Geschäftsausstattung [[}5PA2 - Geschäftsausstattung]]
## Marketing [[}5PA2 - Marketing]]

# Projektbeschreibung

(Sina Steinmüller)

DRONEVERSE soll die Frage beantworten, ob man aus zwei DJI Tello (Kapitel [[}5PA - Main#Technische Komponenten der Tello Drohne]]) Entwicklungsdrohnen, zwei Quadkoptern (Kapitel [[}5PA - Main#Quadcopter]]) und einigen mit Helium gefüllten Luftballons (Kapitel [[}5PA - Main#Externe Komponenten]]) ein sehenswertes und interaktives Media Engineering Projekt realisieren kann.

Abgesehen vom Titel „interaktive Drohnen mit Luftballons“ wurde bei der Projektarbeit die Umsetzung aller Teilgebiete freigestellt und der erste Teil des Projekts, den dieser Zwischenbericht beschreibt, diente hauptsächlich der Ideenfindung für ein Konzept und der Umsetzbarkeit dieses Konzepts. Im nun folgenden zweiten Halbjahr wird das Projekt finalisiert, sodass es bei der Abschlusspräsentation Ende Juli 2024 vorzeigbar ist.

Alle Projekte haben in etwa ein Budget von 100€ für die Realisierung zur Verfügung. Darüber hinaus darf sich jede Gruppe Material aus der Hochschule ausleihen, wie beispielsweise 3D Drucker, Drohnen oder verschiedene Kameras. Ein gelungenes Proof of Concept während der Zwischenpräsentationen bietet jedoch die Möglichkeit einer Erhöhung dieses Budgets, sofern von diesen Ausgaben Studenten eines höheren Semesters ebenfalls profitieren können.

Das DRONEVERSE Team besteht aus sechs Media Engineering Studenten des 5. Semesters im Alter von 20 bis 27 Jahren, die sich durch die Onlineprojektwahl zufällig zusammengefunden haben. Neben der inhaltlichen Arbeit am Projekt geht es während dieses Jahres auch um die Fähigkeiten zur Selbstorganisation dieses zusammengewürfelten Teams von unerfahrenen Studenten. Hierbei insbesondere um die Stärkung der individuellen Persönlichkeit sowie der Herausforderung, selbstständig geeignete Aufgaben für das Projekt zu finden und umsetzen zu können, ohne von einem Chef konkrete Anweisungen zu erhalten. Alternativ besteht auch die Möglichkeit, ein konkreter Teamleiter des Projekts zu werden, der entsprechende Anweisungen vergibt, sofern die Selbstständigkeit scheitert. Das Projektjahr gibt jedem Studenten die Chance, Einblicke in unbekannte Themengebiete zu erhalten, vorhandene Stärken ins Team einzubringen und risikofrei, ohne Angst vor Fehlern oder Scheitern, eigene Schwächen zu entdecken und mit ihnen umzugehen.

Eine weitere Herausforderung wie auch Chance, ist die besondere Freiheit in der Wahl der verwendeten Mittel und Methoden und der nach oben offenen Skalierbarkeit des Projekts. Während im Arbeitsleben einige Softwaretools und Herangehensweisen bereits vordefiniert sind, ist es bei einem Projekt dieser Art gänzlich freigestellt, welche und wie viele Tools man verwenden möchte. Diese Freiheit ist Chance und Herausforderung zugleich. Je nach Motivation und Können der einzelnen Teammitglieder sowie des Teams als Ganzes ist daher sowohl eine rudimentäre, gestenbasierte Drohennsteuerung möglich, als auch beispielsweise ein als Kunstinstallation auf öffentlichen Veranstaltungen verwendbares Erlebnis. Wie dieses Erlebnis am Ende aussehen könnte, wird im Ausblick(Kapitel [[}5PA - Main#Ausblick]]) skizziert.

Die folgende Projektbeschreibung liefert einen Überblick über die erste Hälfte des Projektjahres, chronologisch beginnend mit der größten Hürde, dem Projektmanagement (Kapitel [[}5PA - Main#Projektmanagement]]). Anschließend werden die einzelnen Projektteile unabhängig voneinander detailliert beschrieben: die Gestenerkennung (Kapitel [[}5PA - Main#Interaktive Drohnensteuerung durch Gestenerkennung]]), die technischen Komponenten (Kapitel [[}5PA - Main#Technische Komponenten der Tello Drohne]]), die Steuerung der Tello Drohnen (Kapitel [[}5PA - Main#Steuerung der Tello Drohne]]), Externe Komponenten (Kapitel [[}5PA - Main#Externe Komponenten]]) sowie die Proof of Concept Findung der Quadcopter (Kapitel [[}5PA - Main#Quadcopter]]).

## Projektmanagement [[}5PA3 - Projektmanagement]]
## Interaktive Drohnensteuerung durch Gestenerkennung [[}5PA3 - Interaktive Drohnensteuerung durch Gestenerkennung]]
## Technische Komponenten der Tello Drohne [[}5PA3 - Technische Komponenten der Tello Drohne]]
## Steuerung der Tello Drohne [[}5PA3 - Steuerung der Tello Drohne]]
## Ansteuerung mehrerer Tello-Drohnen [[}5PA3 - Ansteuerung mehrerer Tello-Drohnen]]
## Kollisionsverhinderung [[}5PA3 - Kollisionsverhinderung]]
## Externe Komponenten [[}5PA3 - Externe Komponenten]]
## Quadcopter [[}5PA3 - Quadcopter]]

# Stand der Technik

## Gestenerkennung [[}5PA4 - Gestenerkennung]]
## Drohnensteuerung [[}5PA4 - Drohnensteuerung]]

# Ausblick

Unser Ziel für die Abschlusspräsentation ist es, ein interaktives Erlebnis zu schaffen, das Menschen jeder Altersklasse begeistert. Wir möchten nicht nur inhaltlich, sondern auch optisch mit dem Projekt Aufmerksamkeit auf unsere Idee lenken. Das bedeutet eine perfekt funktionierende Gestensteuerung, hochwertige Werbematerialien und einen Projektraum, der erstaunt und sprachlos macht. Im Laufe des 6. Semesters soll mehr Energie und Arbeit in die Promotion des Projekts gesteckt werden, um weit mehr Reichweite zu generieren und mehr Interesse zu wecken. Dabei sollen nicht nur Mitglieder der Hochschulfamilie, sondern auch Personen in der Gesamtregion Nürnberg, Fürth und Erlangen, große Technikfirmen und Personen aus der Kunstszene erreicht werden.
Projektintern werden wir die Kommunikation optimieren, um die Zusammenarbeit zu verbessern. Außerdem arbeiten wir bereits daran, neue Wege zu finden, um mehr Drohnen einsetzen zu können, sodass es auch mehr Einsatzmöglichkeiten für jede einzelne gibt.

## Interaktive Drohnensteuerung [[}5PA5 - Interaktive Drohnensteuerung]]
## Raumgestaltung [[}5PA5 - Raumgestaltung]]

# Zusammenfassung [[}5PA6 - Zusammenfassung]]

<!-- abbildungsverzeichnis -->
<!-- listingverzeichnis -->
<!-- literaturverzeichnis -->
