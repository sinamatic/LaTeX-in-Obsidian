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
logo: "[[_Projektbericht DroneVerse_2/figures/ohm-logo.png]]"
toc-depth: 3
bibliography: "}6PA-bib.bib"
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

%% Abschlussbericht DroneVerse – Inhaltsverzeichnis.
   Vorlage wie die Bachelorarbeit (Ohm Thesis EN). Deutsche Bezeichnungen
   (Abbildung, Kapitel …) über include-before im YAML-Kopf.

   PDF bauen (Terminal, in diesem Ordner):
     ../../_templates/Pandoc/build.sh "}6PA - Main.md"
     ../../_templates/Pandoc/watch.sh "}6PA - Main.md"   (bei jedem Speichern) %%

# Einführung [[}6PA1 - Einführung]]

# Projektbeschreibung

(Sina Steinmüller)

Im Rahmen des Projekts DRONEVERSE wurde im vergangenen Jahr ein einzigartiges Spiel entwickelt, das zum Ziel hat, Drohnen mit Hilfe verschiedener Steuerungsarten durch einen Hindernis-Parcours zu navigieren und dabei den Highscore zu knacken. Zur Steuerung der Drohnen können Spieler zwischen verschiedenen Optionen wählen: Gestenerkennung ([[}6PA - Main#Gestenerkennung]]), Handyausrichtungserkennung (OSC, [[}6PA - Main#Handyausrichtungserkennung (OSC)]]) oder Tastatureingabeerkennung ([[}6PA - Main#Keyboard Erkennung]]). Zusätzlich standen zwei Drohnentypen zur Verfügung: einer DJI Tello-Drohne ([[}6PA - Main#Tello Dronecontrol]]) oder einem Quadkopter ([[}6PA - Main#Quadcopter Hardware]]), der mit Heliumluftballons ausgestattet war.

Nach Auswahl der Steuerungsmethode und Art der Drohne über das User Interface ([[}6PA - Main#Softwarearchitektur]]) startet das Spiel und die Drohne musste nun den Parcours ([[}6PA - Main#Hindernis-Parcours]]) durchfliegen, der aus drei Haupthindernissen bestand: Durchfliegen von drei Ringen, das Navigieren in Schlangenlinien um LED-Säulen und ein Salto durch ein Hindernis mit zwei Öffnungen. Während des gesamten Spiels wurde die Zeit gemessen ([[}6PA2 - Integration eines Timers basierend auf der Ausgabe eines Sensors#Herausforderung]]), und bei erfolgreicher Landung wurde die Bestzeit ([[}6PA - Main#Entwicklung der Highscore-Anzeige]]) notiert.

Das Projekt DRONEVERSE setzt sich aus drei wesentlichen Teilen zusammen:

1. Forschung und Recherche: Im ersten Semester erfolgte eine umfassende Recherche, die zur genauen Aufgabenstellung führte und das Fundament für das DRONEVERSE-Projekt legte. Diese Phase umfasste die Untersuchung von Erkennungsmethoden, die Wahl der Programmiersprache, die Vor- und Nachteile der verschiedenen Drohnenmodelle und die Entscheidung für den Hindernis-Parcours.
2. Praktische Umsetzung: Im zweiten Teil wurde das Spiel entwickelt, wobei sowohl Hardware- ([[}6PA - Main#Quadcopter Hardware]]) als auch Softwarekomponenten ([[}6PA - Main#Softwarearchitektur]]) integriert wurden. Die Software des Projekts ist auf [Github](https://github.com/sinamatic/DroneVerse3) verfügbar.
3. Design und Marketing: Der dritte Teil des Projekts widmete sich der Designintegration ([[}6PA - Main#Design Integration]]), einschließlich der Marketingstrategie, des Social Media Marketings sowie der Erstellung von Foto- und Videomaterial ([[}6PA - Main#Produktion von Foto- und Videomaterialien]]). Weitere Informationen hierzu sind im Kapitel [[}6PA - Main#Werbematerial]] zu finden. Alle Medien können in der [FAUbox](https://faubox.rrze.uni-erlangen.de/getlink/fiRL1DiZmdD7DsQrgofr74/) heruntergeladen werden.

Eine detaillierte Darstellung der zugrunde liegenden Forschung und die wichtigsten Erkenntnisse bis zur Zwischenpräsentation sind im [Zwischenbericht](https://faubox.rrze.uni-erlangen.de/getlink/fiJ8Wcy4WdxeJfvtx5ejk2/1_Zwischenbericht_DroneVerse.pdf) zu finden. Eine Zusammenfassung dieser Ergebnisse folgt im nächsten Kapitel ([[}6PA - Main#Zusammenfassung des Zwischenstandes im Wintersemester]]).

## Zusammenfassung des Zwischenstandes im Wintersemester [[}6PA2 - Zusammenfassung des Zwischenstandes im Wintersemester]]
## Netzwerkverbindung [[}6PA2 - Netzwerkverbindung]]
## Softwarearchitektur [[}6PA2 - Softwarearchitektur]]
### Gestenerkennung [[}6PA2 - Gestenerkennung]]
### Handyausrichtungserkennung (OSC) [[}6PA2 - Handyausrichtungserkennung (OSC)]]
### Keyboard Erkennung [[}6PA2 - Keyboard Erkennung]]
### Kollisionserkennug [[}6PA2 - Kollisionserkennug]]
### Tello Dronecontrol [[}6PA2 - Tello Dronecontrol]]
### Quadcopter Dronecontrol [[}6PA2 - Quadcopter Dronecontrol]]
## Quadcopter Hardware [[}6PA2 - Quadcopter Hardware]]
## Hindernis-Parcours [[}6PA2 - Hindernis-Parcours]]
### Gestaltung und Umsetzung des Hindernis-Parcours [[}6PA2 - Gestaltung und Umsetzung des Hindernis-Parcours]]
### Planung & Konstruktion [[}6PA2 - Planung & Konstruktion]]
### Konstruktion mit Shapr3D [[}6PA2 - Konstruktion mit Shapr3D]]
### Aufbau des Parcours [[}6PA2 - Aufbau des Parcours]]
### Aussicht zum Hindernis-Parcours [[}6PA2 - Aussicht zum Hindernis-Parcours]]
### Finale Bilder der Umsetzung [[}6PA2 - Finale Bilder der Umsetzung]]
### Designerstellung der Highscore-Anzeige [[}6PA2 - Designerstellung der Highscore-Anzeige]]
### Entwicklung der Highscore-Anzeige [[}6PA2 - Entwicklung der Highscore-Anzeige]]
### Integration eines Timers basierend auf der Ausgabe eines Sensors [[}6PA2 - Integration eines Timers basierend auf der Ausgabe eines Sensors]]
### Raumgestaltung [[}6PA2 - Raumgestaltung]]

# Design Integration

(Anusha Kanagarasa)

Im Rahmen des Moduls lag der Fokus nicht nur auf der kreativen Gestaltung des Projekts, sondern auch auf der Entwicklung einer umfassenden Marketingstrategie. Dazu gehörte die Erstellung eines kurzen Teaser-Videos, das die wichtigsten Aspekte des Projekts auf ansprechende Weise präsentiert. Ein sorgfältig erstelltes Drehbuch diente als Leitfaden für die Videoproduktion, um sicherzustellen, dass alle wesentlichen Inhalte klar und überzeugend vermittelt werden. Das Drehbuch für das [Teaser-Video](https://faubox.rrze.uni-erlangen.de/getlink/fiRL1DiZmdD7DsQrgofr74/) folgt im Anschluss.

## Marketingstrategie [[}6PA3 - Marketingstrategie]]
## Produktion von Foto- und Videomaterialien [[}6PA3 - Produktion von Foto- und Videomaterialien]]
## Werbematerial [[}6PA3 - Werbematerial]]
## Webseite [[}6PA3 - Webseite]]

# Corporate Identity

(Anusha Kanagarasa)

## Markenidentität [[}6PA4 - Markenidentität]]
## Das Logo [[}6PA4 - Das Logo]]
## Farbsystem [[}6PA4 - Farbsystem]]
## Typografie [[}6PA4 - Typografie]]

# Zusammenfassung [[}6PA5 - Zusammenfassung]]

<!-- abbildungsverzeichnis -->
<!-- listingverzeichnis -->
<!-- literaturverzeichnis -->

<!-- seitenumbruch -->
[[}6PA - Erklärung]]
