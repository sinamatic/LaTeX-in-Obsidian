# Mixed Reality Games with Physical Robots

Early examples of such games can be found in interactive tabletop systems, which combine a horizontal physical play area with projected or displayed virtual content and physical robots.

## Tabletop Frameworks for Robot Interaction

An example of such a tabletop system is IncreTable. It combines small physical robots with virtual game elements projected onto a table. The robots move along projected markers and can influence both physical and virtual objects.[@increTable]

RoboTable extends this approach into a framework for interacting with robots on a touch-sensitive tabletop. In addition to the robots, the system detects touch gestures and physical objects equipped with visual markers. These inputs can be used to control the robots or influence virtual content, which could also be used to teach concepts related to robotics and programming.[@roboTable]

While IncreTable and RoboTable primarily investigate technical frameworks for interaction between physical robots and virtual content, other works place greater emphasis on the robot's role within a specific game.

## Physical Robots as Active Game Elements

MRMaze uses a Sphero, a small spherical robot that moves by rolling and can be controlled through a smartphone application, in a cooperative game for two players. One player controls the robot through a maze projected onto the floor, while the second player receives additional information about obstacles and communicates it to the robot operator. An overhead camera tracks the robot by its color, while Unity processes virtual obstacles, collectable objects, and collisions.
The imperfect control of the robot is deliberately incorporated into the gameplay. The robot is therefore not merely a physical representation of a virtual game character; its actual movement characteristics directly influence the game.[@imperfectRobotControlMRGame]

RobotQuest transfers a similar concept to a larger floor-projected environment. A physical robot follows a virtual path and encounters projected opponents along the way. Players influence the game by placing physical [[}BA - Glossary#Bluetooth beacon|Bluetooth beacons]] near the robot to select opponents and abilities. The projected path determines the robot's direction, while the robot's position and the placement of the beacons influence the virtual game state.
ROS connects the robot to the remaining system, while the Unity game engine manages the game logic and projected content.[@robotQuest]

## PiGaming: A ROS-Based Mixed-Reality Gaming Platform

A broader platform-based approach is presented by PiGaming. Instead of implementing a single game, the system supports several MR games in which two, three, or four physical robots interact with virtual game elements. PiGaming includes PiTanks, a time-based combat game; Robot Factory, an industrially inspired delivery game; and Robot Race, a lap-based racing game.[@piGamingSimulationAI]

Virtual walls, projectiles, paths, and other game elements are projected onto a two-dimensional mat on which the physical robots move. A camera captures the play area, while visual markers attached to the robots are used to determine their positions. The players control the robots using joysticks, and ROS connects the robots, tracking system, and game logic. This enables movements of the physical robots and events in the virtual game to be processed within a shared game state.[@piGamingSimulationAI]

The work also describes practical limitations of the physical setup. Its size and limited availability made it difficult to test changes or develop new game functionality whenever required. Therefore, an additional simulation was developed in which all three games can be executed without access to the physical setup.[@piGamingSimulationAI]

Taken together, the reviewed fields provide different requirements and approaches for connecting physical robots with virtual content. Robotics contributes established communication interfaces and simulation practices, while industrial MR focuses on accurate and safe interaction between physical and virtual components. Entertainment applications demonstrate how physical robots can become active game elements whose positions, movements, and technical characteristics influence gameplay, while virtual events define their tasks or affect their behavior. The following chapter builds on these foundations to explain the choice of development technologies and introduce Eduard as the physical robot platform for EdukARt.

%% Entwürfe aus der LaTeX-Datei (\begin{comment}), erscheinen nicht im PDF:

\begin{comment}
    
\chapter{Background and Related Work}
\label{chap:background}

Die idee von edukARt vereint erstmal 2 bereiche: Einerseits die Robotik, andererseits die Unterhaltungsindistrie. 
Diese themenfehler überschneiden sich in manchen bereichen, wie die notwendigkeit von dastellungen am Bildschirm (in der Robotik selbst die Simulationen, in der Unterhaltungsindustrie das Spiel selbst), haben aber auch sehr viele unterschiedliche anforderungen. Dieses kapitel soll einen überblick über die beiden bereiche geben und aufzeigen und schließlich aufzeigen, welche Ansätze es bereits gibt, diese beiden miteinander zu verbinden. 

\section{Robotics Foundations and Simulation}

wenn man einem softwareentwickler für mobile robotik über die schulter in den Bildschirm schaut, sieht man häufig etwas, was einem Computerspiel ähnelt. Normalerweise sieht man irgendwo eine abstrakte räumliche Karte, in der eine meist sehr abgespeckte form eines Roboters ist. manchmal sieht man auch eine bunt bepunkte 3d ansicht eines raumes, die sich immer wieder verändert und wenn man lange genug zuschaut, sieht man auch den roboter selbst sich irgendwohin bewegen oder interagieren und den zugehörigen und verantwortlichen entwickler jubeln. oberflächlich gesehen könnte man diese Simulation mit einem spiel verwechseln, aber der Anwendungszweck ist ein ganz anderer.


\subsection{Requirements of Industrial and Mobile Robotic Systems}

Anders als die streckenanzeige in Mario Kart, die dem Spieler dient grob zu wissen, wie weit es noch ist und in welcher Runde man sich befindet, dient die Karte, die die meisten mobilen roboter verwenden, dazu, dass er sich in seiner Umgebung zurecht findet und navigieren kann. das beschreibt den unterschied zwischen der Anwendung in der Spielebrache und der Robotik: in der Robotik ist die Genauigkeit entscheidend. 

Roboter sind komplexe Systeme, die in der realen Welt agieren und auf unvorhersehbare Ereignisse reagieren müssen. Fehlerhafte Entscheidungen oder Bewegungen können nicht nur den Roboter selbst beschädigen, sondern auch Menschen in seiner Umgebung gefährden. solche tests in der realen Welt durchzuführen ist oft teuer, zeitaufwendig und potenziell gefährlich. außerdem braucht man den realen roboter, von dem häufig nur ein einzelnes exemplar vorhanden ist, räumlichkeiten und menschen, die diese durchführen. Natürlich muss das passieren, alelrdings nicht ausschließlich. Simulationen ermöglichen es, Roboterverhalten in einer kontrollierten Umgebung zu testen, ohne dass reale Schäden entstehen. Auch ist es dadurch möglich, dass mehrere leute gleichzeitig an der software arbeiten und diese testen, ohne dass sie sich gegenseitig in die quere kommen.

Ein häufig verwendetes Tool um Robotikanwendungen zu simulieren ist Gazebo. Neben Features wie hochauflösender Physiksimulation und Sensorsimulation, bietet es vor allem auch die Möglichkeit der ROS Integration, weswegen es für viele Robotikentwickler das Tool der Wahl ist \cite{gazeboGrowbotics}. ROS wiederum ist ein Open Source Framework, das die Kommunikation zwischen den verschiedenen Komponenten eines Roboters ermöglicht. Ein Roboter im allgemeinen ist selten ein von einer Firma vollständig produziertes System, sondern besteht aus verschiedenen Komponenten verschiedener Hersteller, die alle miteinander kommunizieren müssen. ROS bietet hier eine standardisierte Schnittstelle, die es ermöglicht, dass die verschiedenen Komponenten miteinander kommunizieren können. 
Angewandt sieht das beispielsweise so aus, dass ein Roboter z.B. mittig oben drauf einen LiDAR sensor hat, der 360° um den roboter herum die Umgebung scannt und an den ecken noch jeweils Time of Flight sensoren, die ebenfalls die Entfernung zu Objekten messen. Die sensoren können alle von unterschiedlichen herstellern sein und der anwender muss auch keine details über deren genaue Funktion wissen, sondern kann sie beide über ROS ins gesamtsystem einbinden. Beide sensoren senden dann beispielsweise Nachrichten wie "xy" über ROS an den Controller, der diese wiederum verarbeitet und den roboter dann z.B. stehen bleiben lässt, damit dieser nicht gegen das Hinderniss fährt. Es spielt dann auch keine Rolle, wenn man einen der sensoren durch einen neuen austauscht, der von einem anderen hersteller ist, solange dieser die gleiche ROS Schnittstelle hat.

Lange geschichte kurz: die Software des Roboters ist auf diese weise relativ hardwareunabhängig und kann auf verschiedenen Robotern laufen, solange diese die gleiche ROS Schnittstelle haben. Gazebo wiederum kann die ROS Schnittstelle simulieren, sodass man die Software des Roboters in Gazebo testen kann, ohne dass man den realen Roboter hat. Und auch ein weiteres Tool, RViz, kann die ROS Schnittstelle simulieren und die Sensordaten visualisieren, sodass man auch ohne Gazebo die Software testen kann. Diese simulationen sind aber nicht perfekt sondern dienen in erster linie dazu, die software zu entwickeln und zu testen, bevor man sie auf den realen Roboter überträgt. 

Will man einen schritt weiter gehen, kann man einen digitalen Zwilling des Roboters erstellen. Ein digitaler Zwilling ist ein virtuelles Modell eines realen Roboters, das dessen physische Eigenschaften, Sensoren und Aktoren genau nachbildet. Dies ermöglicht es, den Roboter in einer virtuellen Umgebung zu testen und zu optimieren, bevor er in der realen Welt eingesetzt wird.





\subsection{Simulation and the Sim-to-Real Gap}
Einen digitalen zwilling zu erstellen ist aber recht aufwendig. Es ist nicht nur ein exaktes modell des Roboters notwendig, das auch aktuell gehalten wird, sondern auch eine exakte nachbildung der Umgebung, in der der Roboter eingesetzt werden soll. darüber hinaus können faktoren wie beispielsweise die Reibung der räder oder die latenz in der kommunikation nur schwer simuliert werden können. Diese Diskrepanz zwischen Simulation und Realität wird als Sim-to-Real Gap bezeichnet. \cite{mixedRealitySimulationMobileRobots,TurtleBotROS2UnrealEngine}.

Die moderne Technik bietet zum glück immer wieder neue Möglichkeiten, diesen Sim-to-Real Gap zu verringern. Die industrie ist hier natürlich sehr kreativ und entwickelt stetig neue Lösungen. Eine aktuell vielversprechende ist der Einsatz von Game Engines wie Unreal Engine oder Unity3D, mit denen reale Szenarien in eine virtuelle Umgebung integriert werden können. 

Kang et al. kombinieren beispielsweise ROS2 mit Unreal Engine, um eine visuell und physikalisch detailliertere Umgebung für Reinforcement Learning mit einem TurtleBot bereitzustellen \cite{TurtleBotROS2UnrealEngine}. Li et al. verwenden aus dem selben Grund ebenfalls Unreal Engine, um fotorealistische Daten für die Wahrnehmung von Agrarrobotern zu generieren \cite{RobotSimulation3DPlantReconstructionUnrealEngine}. 



\subsection{Mixed Reality in Robotics and Industrial Applications}
Ein umgekehrter Ansatz ist es, virtuelle Inhalte in die reale welt zu integrieren. Pentenrieder et al. verwenden Augmented Reality (AR), um virtuelle Planungsdaten mit einer bestehenden Produktionsumgebung zu vergleichen. \cite{arFactoryPlanningPentenrieder}. Der Augmented Reality ansatz ist hier allerdings losgelöst von der echten Fabrik und dient lediglich dazu, die Planungsdaten zu visualisieren.

Verwendet man allerdings mixed reality ansätze, kann man die virtuelle und die reale Welt miteinander verbinden. Mixed Reality (MR) ist eine Technologie, die es ermöglicht, digitale Inhalte in die reale Welt zu integrieren und mit ihr zu interagieren. Im Gegensatz zu Augmented Reality (AR), bei der digitale Inhalte lediglich über die reale Welt gelegt werden, können bei MR digitale Inhalte und reale Objekte miteinander interagieren und sich gegenseitig beeinflussen.

MR kann z.B, dazu dienen, um den realen roboter herum zu demonstrieren, was dieser als nächstes Vor hat. Leber und Dalm beispielsweise visualisieren mithilfe von Unreal Engine Informationen wie die Position des Roboters und den geplanten Pfad in relation zu seiner Umgebung {MRInteractionMobileRobotROS}.  Einen Schritt weiter geht die Arbeit von Chen et al, die eine Gazebo-basierte Simulation erweitern. Sie stellen hier in einen realen Raum, in dem sich ein realer roboter befindet, sowohl reale als auch virtuelle Objekte und wollen, dass der roboter auf beides reagiert. Hierfür verwenden sie darüber hinaus auch noch virtuelle Sensordaten, die dem echten Roboter ebenfalls zur Verfügung gestellt werden, damit dieser auf die viretuelle wie auch die reale welt reagiert. \cite{mixedRealitySimulationMobileRobots,MRFrameworkInteractionRobotSimulation}. 
Noch weiter gehen Tae et al, die einen realen Roboter in einen realen raum stellen, und die gesamte Umgebung und Ereignisse drum herum virtuell erzeugen. \cite{mixedRealityTestSystemAGVMilitaryApplications}.

mixed reality in der Robotik kann also dazu dienen, reale und virtuelle Komponenten in einem gemeinsamen System zusammenzuführen und miteinander interagieren zu lassen, immer mit dem Ziel die Realität und die Simulation so gut wie möglich aneinander anzupassen um Sicherheit und Effizienz zu optimieren.


\section{Mixed Reality in Games and Entertainment}

Fast schon das genaue Gegenteil zu realitätsgetreue und sicherheit bildet dagegen Mixed Reality in der Unterhaltung und Spielen. MR dient hier eher dem Zweck, die Realität zu erweitern und das teilweise explizit eben nicht realitätsgetreu – deswegen fangen wir in Parks auch süße virtuelle Pokemon und keine Eichhörnchen. 

Pokeomn Go von Niantic ist ein spiel, das die reale Welt um virtuelle Inhalte erweitert. Hierfür müssen sich Spieler in der realen Welt zu orten bewegen und können auf dem Weg virtuelle Pokemon fangen. Die Pokemon selbst werden in der Kameraansicht des Smartphones in den realen Raum eingblendet und können von verschiedenen Positionen aus betrachtet werden. \cite{pokemonGoARMode}. 
Ein ähnliches, wenn auch weniger aktives und ortsunabhängigeres Spiel ist the machines von directive Games. Hier wird ein virtuelles Schlachtfeld auf einer realen Oberfläche platziert. Spieler bewegen das handy, durch das sie das virtuelle schlachtfeld sehen und sich selbst um das Schlachtfeld, um ihre Position zu ändern und Perspektive als Teil der Spielstrategie zu nutzen \cite{theMachinesAppStore}. 
Eine gewissermaßen Kombination aus beidem bietet das Spiel ARrobot (https://arcritic.com/2464/ar-robot-game-review-ios/), ein spiel bei dem Roboter ins reale Wohnzimmer gesetzt werden können um diese zu Trainieren und gegen Gegner antreten zu lassen. All das sind allerdings eher beispiele für augmentes reality spiele, da die reale Welt nur als Kulisse dient und die Spieler, abgesehen von der Platzierung der virtuellen Inhalte, nicht direkt mit ihr interagieren.

Hier kommt jetzt ein neues Spiel ins rennen, das von Nintendo im Jahr 2020 rausgebrachte Mario Kart Live: Home Circuit. Anders als bei den vorherigen beispielen wird hier ein physisches Fahrzeug benötigt, das sich in der realen Welt bewegt und mit der virtuellen Welt interagiert. Man baut sich aus physischen Komponenten einen Strecke und fährt diese mit dem Fahrzezg ab, wobei die Kamera des Karts das Live-Bild auf die Nintendo Switch überträgt.Dort werden dann Items und virtuelle Gegner eingeblendet. \cite{marioKartLiveNintendo}
Noch einen ticken näher an der Realen Spielerfahrung, allerdings auch ein gutes Stück aufwändiger und mit mehr Equipment, ist BattleKart, eine Mischung aus Go Karts und interaktivem Videospiel. Man sitzt in einem Fahrzeug in einer abgedunkelten Halle und sieht die virtuelle Welt unter sich auf dem Boden, eingeblendet mit mehreren Beamern an der Decke. Sensoren und Kameras erfassen die Position der Fahrzeuge und Spieler und ermöglichen so eine Interaktion mit der virtuellen Welt. \cite{battleKart}.

All diese Spiele haben gemeinsam, dass sie die reale Welt um virtuelle Inhalte erweitern und letztlich der Unterhaltung dienen. 


\section{Mixed-Reality Games with Physical Robots}

Mixed-reality games with physical robots combine the programmability of digital games with movement and interaction in the physical world. Unlike a virtual character, a robot occupies space, accelerates, turns, loses traction, and can collide with its environment. The reviewed systems use these properties in different ways, ranging from tangible tabletop interaction to room-scale collaborative games.

IncreTable is a collaborative tabletop game inspired by \emph{The Incredible Machine}. Players solve puzzles by combining projected content with physical objects and robots. Real ramps influence a virtual vehicle, while physical robots can topple both real and virtual dominoes. The system therefore establishes bidirectional relationships between the physical and virtual parts of the game rather than displaying digital decoration around otherwise independent objects \cite{increTable}. RoboTable pursues a related objective as a reusable framework for tangible human-robot interaction. It combines an interactive table, touch and marker tracking, physical robots, artificial intelligence, and physics simulation. Its game demonstrations show how immediate physical feedback can make robot interaction more intuitive and potentially support educational applications \cite{roboTable}.

The physical behavior of a robot can also become a deliberate game mechanic. In the Mixed Reality Maze developed by Sosa et al., one player controls a Sphero through a projected maze while another player receives additional information and gives instructions. The robot does not respond like an instantaneous virtual avatar: it has a turning radius, requires time to accelerate and stop, and reacts imperfectly to directional changes. Instead of hiding these limitations, the authors adopt a seamful design and make them part of the challenge. The game thereby supports communication and coordination around the behavior of a real robotic system \cite{imperfectRobotControlMRGame}. The study presents the design and implementation of this approach, although an evaluation of its effect on learning and team coordination remains future work.

RobotQuest uses an autonomous toy robot as a companion within a projected role-playing game. Virtual paths, enemies, and effects are displayed on the floor, while players move through the room and place physical Bluetooth beacons to select actions and influence the robot. The design aims to counter sedentary and solitary play by requiring physical participation and cooperation. It also uses consumer components and reuses hardware where possible \cite{robotQuest}. Nevertheless, playing still depends on a projector, a defined floor area, tangible beacons, and a robot designed to interpret the projected path.

PiGaming provides a more modular example based on ROS. Its setup places two to four physical robots on a surface onto which virtual walls, projectiles, and other game elements are projected. The platform supports multiple game concepts, including the combat game PiTanks, the industrially inspired Robot Factory, and the racing game Robot Race. Robot positions are captured by an external camera using markers, while game logic connects human input, virtual objects, and robot movement. A separate simulator allows features and artificial intelligence to be developed without access to the complete physical installation \cite{piGamingSimulationAI}. This separation resembles established robotics workflows, but the game still relies on a calibrated camera-projector setup and a prepared play surface.

Together, these projects demonstrate that a physical robot can contribute more than a visual representation. It can provide tangible feedback, connect virtual events to physical consequences, encourage players to move and collaborate, and introduce real motion constraints into the game. At the same time, the reviewed systems are closely tied to instrumented environments. They require combinations of projectors, overhead cameras, interactive tables, markers, beacons, fixed play areas, and purpose-specific robots. Consequently, they cannot usually be started spontaneously in an arbitrary room with an already available robot. The reported evaluations are also limited: several works focus primarily on prototypes or frameworks, while IncreTable reports informal feedback from demonstrations and the PiGaming evaluation was restricted to two participants. Their main contribution is therefore the exploration of interaction concepts and technical feasibility rather than broad evidence about long-term player experience.


\end{comment}


\begin{comment}
    
Quelle: @ARTICLE{10.3389/frobt.2026.1708161,
    
AUTHOR={Aryan, Prakash  and Shetty, Sujala Deepak  and Kalaichelvi, V.  and Karthikeyan, R. },
           
TITLE={SimNav-XR: an extended reality platform for mobile robot simulation using ROS2 and Unity3D},
          
JOURNAL={Frontiers in Robotics and AI},
          
VOLUME={Volume 13 - 2026},
  
YEAR={2026},
  
URL={https://www.frontiersin.org/journals/robotics-and-ai/articles/10.3389/frobt.2026.1708161},
  
DOI={10.3389/frobt.2026.1708161},
  
ISSN={2296-9144},}





For EdukARt, the game experience is therefore the primary objective, but the physical robot must remain more than a tracking target or replaceable avatar. Its movement, dimensions, latency, and behavior on real surfaces should influence play, while virtual tracks, obstacles, and items can be designed for clarity and entertainment rather than as exact copies of physical objects. This places EdukARt between the reviewed domains. Robotics research provides modular communication, simulation practices, and methods for synchronizing physical and virtual states. Existing robotic games demonstrate tangible interaction, collaboration, and the use of physical limitations as game mechanics. Entertainment-oriented mixed-reality games show how mobile devices and fictional spatial content can make interaction accessible and engaging.

Existing work thus either uses mixed reality to support a robotic or industrial application, integrates physical robots into games through specialized installations, or focuses on virtual game content situated in a real environment. EdukARt connects these directions by applying established robotics concepts to a mobile mixed-reality game in which an existing physical robot becomes part of the gameplay. The following chapter explains which concepts from these areas were adopted for EdukARt, which were deliberately omitted, and how these decisions informed the selection of its technologies and development platform.




Aryan et al. kombinieren ROS2 mit Unity3D, um eine erweiterte Realitätssimulationsplattform für mobile Roboter zu schaffen, die sowohl reale als auch simulierte Roboter, Sensoren und Objekte innerhalb eines gemeinsamen Frameworks integriert \cite{10.3389/frobt.2026.1708161}.



\end{comment}
%%
