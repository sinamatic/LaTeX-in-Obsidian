// Hauptdokument: Diese Datei in Obsidian öffnen und die Vorschau starten.
// Die Vorlage liegt vollständig in diesem Ordner und wird lokal importiert.
#import "src/templates/thesis.typ": thesis

#set text(lang: "de")

#show: thesis.with(
  title: [Titel deiner Arbeit],
  author: (
    name: "Vorname Nachname",
    student-id: "1234567",
  ),
  type: "Masterarbeit",
  organization: "Fakultät Informatik",
  field-of-study: "Dein Studiengang",
  examinors: (
    first: [Name der Erstgutachterin / des Erstgutachters],
    second: [Name der Zweitgutachterin / des Zweitgutachters],
  ),
  abstract: [
    Hier steht die Kurzdarstellung deiner Arbeit: Thema, Fragestellung,
    Vorgehensweise und wichtigste Ergebnisse.
  ],
  show_chapters: true,
)

= Einleitung

Hier beginnt deine Arbeit mit der Vorlage der Technischen Hochschule Nürnberg
Georg Simon Ohm.

== Motivation

Beschreibe die Ausgangssituation und die Motivation für deine Arbeit.

== Zielsetzung

Formuliere die Fragestellung und das Ziel deiner Arbeit.

= Grundlagen

Hier erläuterst du die theoretischen und technischen Grundlagen.

= Umsetzung

Hier beschreibst du dein Vorgehen und deine Ergebnisse.

= Fazit und Ausblick

Fasse die Ergebnisse zusammen und beschreibe mögliche nächste Schritte.
