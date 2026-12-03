---
vorlage: "[[Ohm EduArt Thesis EN]]"
zweiseitig: false
lang: en-US
title: "EdukARt: A mixed-reality racing game for physical robot teleoperation"
art: Thesis for the degree Bachelor of Media Engineering (B. Eng.)
author: Sina Steinmüller
email: hello@sinamatic.de
matrikelnummer: "3637368"
semester: winter 26/27
abgabedatum: 26.10.2026
fakultaet: Fakultät Elektrotechnik Informationstechnik Feinwerktechnik
erstgutachter: Prof. Dr. rer. nat. Matthias Hopf
zweitgutachter: Prof. Dr. rer. nat. Stefan May
logo: "[[ohm-eduArt-logo.png]]"
abstract: "[[}BA0 - Abstract]]"
kurzfassung: "[[}BA0 - Kurzdarstellung]]"
keywords:
  - mixed reality
  - robot teleoperation
  - mobile game
  - iOS
  - Swift
  - ARKit
  - Eduard
  - ROS2
  - AprilTags
  - human-robot interaction
  - virtual race
toc-depth: 2
glossar: "[[}BA - Glossary]]"
bibliography: "}BA-bib.bib"
csl: ieee-gruppiert
tabellenstil: linien
codestil: listings
literatur-titel: Bibliography
abbildungsverzeichnis-hinweis: The EdukARt keyvisual combines AI-generated content with other image material assembled and edited by the author in Adobe Photoshop. Sources of externally created assets are identified in the corresponding sections.
---

%% Inhaltsverzeichnis der Bachelorarbeit.
   Deckblatt, Abstract und Kurzdarstellung kommen aus dem YAML-Kopf.
   Kapitel: "# Titel [[}BA<n> - Notiz]]", Abschnitte: "## Titel [[}BA<n> - Notiz]]". Schlussteil wie in thesis.tex.
   PDF Bauen: 
../templates/Pandoc/watch.sh "}BA - Main.md"
%%

# Introduction and Motivation [[}BA1 - Introduction]]

# Background and Related Work
The idea behind EdukARt brings together two fields: robotics and entertainment. Both fields use visual representations on screens, such as simulations and sensor visualizations in robotics or virtual environments in games, but their requirements and objectives differ. This chapter provides an overview of both fields and examines existing approaches that combine physical robots with MR applications and games.

## Robotics Foundations and Simulation [[}BA2 - Robotics Foundations and Simulation]]

%% Hier könnte man die Kapitelübergänge schreiben, damit die Notiz an sich unabhängig steht. %% 

## Mixed Reality in Games and Entertainment [[}BA2 - Mixed Reality in Games and Entertainment]]
## Mixed Reality Games with Physical Robots [[}BA2 - Mixed Reality Games with Physical Robots]]

# Technical Foundations and Technology Selection

As discussed in [[}BA - Main#Background and Related Work|Background and Related Work]], mobile robotics applications often use ROS for communication between software components and tools such as Gazebo for simulation. Depending on the application, these simulations aim to reproduce relevant aspects of the physical robot and its environment with sufficient accuracy. Game engines such as Unity and Unreal Engine can extend conventional robotics simulations by providing more detailed visualization, rendering, and interaction capabilities.

## Mobile Mixed Reality Technologies [[}BA3 - Mobile Mixed Reality Technologies]]
## Robot Eduard as the Physical Platform [[}BA3 - Robot Eduard as the Physical Platform]]

# Design and Implementation of EdukARt

This Chapter presents the game concept and derives the functional, software, and hardware requirements of the prototype. It then describes the development environment and the implementation of EdukARt. The implementation covers robot communication and control, spatial localization, track creation, and gameplay.

## Game Concept and Scope of the Prototype [[}BA4 - Game Concept and Scope of the Prototype]]
## Development Process and Technical Environment [[}BA4 - Development Process and Technical Environment]]
## Implementation and System Overview [[}BA4 - Implementation and System Overview]]
### Robot Remote: Connecting and Controlling Eduard [[}BA4 - Robot Remote]]
### Courses: Creating a Map Using a Spatial Reference System [[}BA4 - Courses]]
### Virtual Game Elements: Creation and Interaction [[}BA4 - Virtual Game Elements]]
### Start Game: Running a Race [[}BA4 - Start Game]]

# Results and Discussion [[}BA5 - Results and Discussion]]

# Conclusion [[}BA6 - Conclusion]]

# Future Work [[}BA7 - Future Work]]

<!-- backmatter -->
<!-- abbildungsverzeichnis -->
<!-- tabellenverzeichnis -->
<!-- literaturverzeichnis -->
<!-- glossar -->
