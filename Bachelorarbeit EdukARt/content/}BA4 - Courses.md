# Courses: Creating a Map Using a Spatial Reference System

Building on the robot-control functions described above, a spatial game environment had to be created in which Eduard could interact with virtual tracks, items, and obstacles. These elements needed to be positioned within the physical surroundings, and their arrangement had to be saved and reused across multiple game sessions. The interface for creating and managing these courses is implemented in *CoursesView.swift*.

As discussed in [[}BA3 - Mobile Mixed Reality Technologies#Native iOS Development|Native iOS Development]], the LiDAR scanner integrated into the available iPhone 13 Pro was an initial technical argument for focusing on Apple devices. Development therefore explored ARKit's capabilities for capturing the environment using this sensor. The initial approach was to derive a map from the detected physical surfaces and use it as a basis for placing virtual game elements.

The following sections explain the practical limitations encountered and the approaches explored to address them, leading to the development of a dedicated coordinate system as the spatial foundation of the game. From [[}BA4 - Courses#Scanning AprilTags to Create a Map]] onward, the description follows the application's menu areas, explaining how users record a map, draw a race track and place items and obstacles.

## LiDAR-Based Mapping and ARKit's Coordinate System

To create a reusable game environment from the physical surroundings, it was necessary to investigate how the iPhone's LiDAR scanner could capture the room. ARKit's scene reconstruction provided a starting point by generating a polygonal mesh of detected surfaces and classifying parts of the geometry as floors, walls, or other objects [@appleARKitSceneReconstruction].

| ![[lidar-mesh-eduart.PNG\|25%]] | 70% |
|---|---|
| [LiDAR mesh visualization of the environment] | Figure @fig:lidar-mesh-eduart shows the mesh visualization used during these experiments. Its colors represent distance from the iPhone: nearby surfaces appear red, intermediate areas green, and more distant areas blue. Furniture and other potential obstacles were clearly represented, although inconsistencies were observed around windows and more distant surfaces. This suggested that the reconstruction could serve directly as a map of the room. The initial idea was to save the mesh, reopen it later, and place virtual tracks, items, and obstacles within the reconstructed environment. Assuming that the physical arrangement remained unchanged, the same map could then be reused across multiple game sessions. |

However, the iPhone became increasingly hot during scanning, and rendering became less smooth as more of the environment was captured. Furthermore, the complete geometry of objects above the floor appeared unnecessary for course creation: the relevant information was where the robot could move, while areas occupied by physical obstacles should remain unavailable for track placement. A simpler approach was therefore explored in which only the detected floor surfaces would be stored. These surfaces were converted into a grid of square tiles, making it possible to visually examine how reliably the floor was recognized and how closely the resulting map matched the physical surroundings.
%% Bodenkacheln %%

| ![[bodenkacheln-1.PNG]] | ![[bodenkacheln-2.PNG]] | ![[bodenkacheln-3-onTag.PNG]] |
|---|---|---|
| [Floor tiles aligned beneath a desk] | [Displacement of the mesh and floor tiles] | [Floor tiles with a physical reference marker] |

Figure @fig:bodenkacheln-1 shows the tiles closely aligned with the physical floor, including the area beneath a desk. Although occasional shifts occurred as the scan was updated, as illustrated in Fig. @fig:bodenkacheln-2, the results suggested that the detected floor could provide a useful basis for course creation. The next step was therefore to save the tile arrangement and reopen it for editing and reuse.

Saving and loading preserved the arrangement of the tiles, but did not automatically restore their original position within the room. Attempts to restore their placement in a new ARKit session resulted in the map appearing rotated, displaced, or above or below the physical floor. Adjusting the map's vertical position using the detected floor height, allowed it to be aligned with it.

This resolved the vertical offset and placed the tiles on the floor. However, the tests revealed that the map's horizontal position and its rotation depended on where and how the new session was started. The initial solution therefore relied on users visually checking whether the loaded tiles matched the physical surroundings and repeating the placement when necessary. This proved imprecise because the iPhone could not be positioned and oriented consistently enough to align the entire map. Even when nearby tiles appeared correctly placed, small angular errors caused increasingly visible displacement at greater distances.

Further testing showed that the spatial reference depended on the ARKit session: its origin was established at the iPhone's position when the session started, while its horizontal orientation depended on the device's initial orientation [@appleARKitGravity]. Figure @fig:iphone-coordinatesystems-ar-worldkit-2 visualizes this reference using an axis marker at the session origin. The iPhone was moved slightly from its initial position to make the axes visible in the camera image.

A printed AprilTag, visible in Fig. @fig:bodenkacheln-3-ontag, was introduced to guide the iPhone's position and orientation when defining the map reference.
%% vom ARKit koordinatensystem über das Apriltag koordinatensystem bis zur edukARt minimap %%

| ![[iphone_CoordinateSystems_AR_Worldkit-2.png]] | ![[iphone_CoordinateSystems_AprilTags.png]] | ![[iphone_CoordinateSystems_EdukARt.png]] |
|---|---|---|
| ARKit World Coordinate System | AprilTag Coordinate System | EdukARt Map Coordinate System |

## AprilTags and their Coordinate system
AprilTags are visual markers consisting of a black-and-white coded pattern with a white outer border for high contrast, used in robotics to identify reference points and estimate their position and orientation. For EdukARt, the `tag36h11` family was selected because it was already familiar from its use within the RoboCup@Work team (now SML). Existing paper markers were reused for the initial experiments, retaining the familiar outer dimension of 40 mm [@robocupAtWorkRulebook2024].

The marker was first used as a visual guide for defining the floor map's reference point. Its edges were aligned with the edges of the iPhone's camera view, and it was made to appear as large as possible while remaining fully visible. Once the alignment looked correct, the reference point was set for saving the map. Repeating this alignment when loading it was intended to restore its position and orientation within the room. A smaller on-screen frame was then introduced to guide the marker's placement more consistently. In this second approach, ARKit's image detection estimated the marker's position and orientation, and measurements from multiple frames were averaged to improve the reference. The floor tiles were stored relative to it and repositioned when the marker was detected again. Although this improved the alignment, small orientation differences still caused visible displacement at greater distances. Dedicated AprilTag detection was therefore investigated as an alternative to ARKit's image detection.

%% Entwurf (aus \begin{comment}):
The first alignment attempt used a printed marker to indicate where the floor map's starting point should be placed. The idea was to align the marker's edges with the edges of the camera image and make it appear as large as possible while keeping it fully visible. Repeating this placement when loading the map improved its alignment with the physical surroundings, but small differences in orientation still caused unacceptable displacement in more distant parts of the map.

To make this procedure more consistent, an on-screen square was used to guide the marker's placement within the camera image. ARKit's image detection was used to obtain the marker's position and orientation, which served as the map reference once the marker was sufficiently aligned with the guide. The floor tiles were stored relative to this reference and repositioned when the marker was detected again.

This further improved the alignment, but the loaded map still did not consistently match the physical environment. The next step was to investigate the localization capabilities of AprilTags through dedicated detection and pose estimation. This would allow markers to be identified by their encoded IDs and their position and orientation to be estimated.
%%

Initial tests with the AprilTag iPhone app [@olsonAprilTagApp] showed that these small markers were only reliably detected when the iPhone was brought within approximately 1 m. The markers were therefore enlarged to improve detection at greater distances and replaced with more durable 3D prints.

Exploring AprilTags for environmental mapping also introduced the idea of using a marker to locate Eduard within the same environment. Their potential use on the robot was therefore considered when choosing their size, with the available mounting area limiting their outer dimension to 13 cm. This was subsequently reduced to 12 cm, allowing four markers to be printed simultaneously on 3D printers with a print area of 25 cm by 25 cm or larger. The corresponding black detection boundary measured 9.6 cm.

The marker designs were scaled in Adobe Illustrator, exported as DXF files, and extruded to a thickness of 1 mm in Autodesk Fusion. They were then prepared in Bambu Studio and printed on a Bambu Lab P2S using matte PLA. This material was chosen to provide a low-gloss surface for camera detection and sufficient durability for indoor use. The base was printed in white, with the black pattern confined to the upper two layers to reduce material changes and filament waste.

With the enlarged, 3D-printed markers available, initial tests with the SwiftAprilTag library[@keyqSwiftAprilTag] examined detection at greater distances and from different viewing positions. Several markers were arranged in a line on the floor and observed while sitting and standing. In the first comparison, the furthest marker was not detected from the seated position, as shown in Fig. @fig:apriltagline1-sitting, but was detected while standing at an estimated camera-to-marker distance of approximately 3.2 m, as shown in Fig. @fig:apriltagline1-standing.

| ![[AprilTagLine1_sitting.png]] | ![[AprilTagLine1_standing.png]] | ![[AprilTagLine1_sittingWorld.png]] | ![[AprilTagLine1_standingWorld.png]] |
|---|---|---|---|
| Camera Distances While Sitting | Camera Distances While Standing | World Coordinates While Sitting | World Coordinates While Standing |

The displayed camera-to-marker distances and absolute ARKit world coordinates made it difficult to assess how accurately the detected positions reproduced this arrangement, because they complicated a direct comparison of the markers' relative positions with their physical arrangement. Figures @fig:apriltagline1-sittingworld and @fig:apriltagline1-standingworld show the world-coordinate readouts, which were expressed relative to the session origin and the iPhone's initial orientation. The next approach was therefore to use the nearest floor marker as a common reference for measuring the positions of the other tags. To implement this approach, the AprilTag coordinate system had to be examined.

Comparing Fig. @fig:iphone-coordinatesystems-apriltags with Fig. @fig:iphone-coordinatesystems-ar-worldkit-2 shows differences in both axis orientation and the reference used to define each coordinate system. Whereas ARKit initially establishes its world coordinate system from the iPhone's position and orientation, the AprilTag coordinate system is defined relative to the physical marker. It therefore offered a recognizable reference for comparing marker positions across sessions, provided that the reference tag remained in the same physical position.

A subsequent test used tag 1, the nearest floor marker at the bottom of the image, as the reference origin. Figure @fig:apriltagtest0 shows the linear arrangement compared with a measuring ruler. The estimated longitudinal distances showed approximate agreement with the ruler measurements, while the lateral offsets were consistent with the slightly staggered placement of the markers. However, the estimated height increasingly deviated from the reference plane for more distant markers, although all tags lay on the same physical floor.

| ![[ApriltagTest0.PNG]] | ![[ApriltagTest1.PNG]] | ![[ApriltagTest2.PNG]] | ![[apriltag-raum-drehung.PNG]] | ![[apriltag-raum-drehung2.PNG]] |
|---|---|---|---|---|
| [AprilTag distances in a linear arrangement] | [AprilTags in a trapezoidal arrangement] | [AprilTags in an L-shaped arrangement] | [Robot localization viewed from tag 1] | [Robot localization viewed from tag 2] |

The relative marker positions were then plotted in a two-dimensional view to make their arrangement easier to assess. Figures @fig:apriltagtest1 and @fig:apriltagtest2 show tests with trapezoidal and L-shaped arrangements. The plots broadly reproduced both layouts and allowed a direct visual comparison with the physical markers. The robot's position was then added to the same map and displayed as a yellow point. Figure @fig:apriltag-raum-drehung shows Eduard viewed from the direction of tag 1 at the bottom of the map, while Fig. @fig:apriltag-raum-drehung2 shows it from the direction of tag 2 at the top. Despite the changed viewpoint, the yellow point followed the robot's movement in the correct map direction.

Although the estimated horizontal positions of the AprilTags broadly matched their physical arrangement, their estimated heights still did not consistently match the physical floor. The following section describes how the map coordinate system was adapted to address these deviations.

## EdukARt's Coordinate System and 2D Minimap

The next approach combined the physical reference provided by an AprilTag with ARKit's gravity-aligned vertical direction. At the beginning of scanning, a detected floor marker was selected as the reference, defining the map's origin at $(0,0)$ and its horizontal orientation. ARKit provided the upward direction. Together, they defined a horizontal map plane at the height of the reference marker in which marker positions, the robot, and virtual game elements could be represented independently of the iPhone's initial position. Figure @fig:iphone-coordinatesystems-edukart shows the resulting coordinate system.

The same map was then visualized in the AR environment by transforming its two-dimensional positions into ARKit's three-dimensional world coordinates. Figure @fig:apriltagtest3 shows virtual cubes placed at the recorded marker positions to check their alignment with the physical AprilTags. The three images in Fig. @fig:iphone-minimap-2d-1 show the resulting grid, marker positions, and distances on the physical floor, making the spatial relationships between the mapped markers visible. Map coordinates were expressed in metres, while the minimap was scaled proportionally to fit the iPhone's display.

AprilTag 0 mounted on Eduard was handled separately from the floor markers. It was excluded from selecting the map reference and recording the floor map because it moved with the robot and was positioned above the floor. Its detected position and orientation were instead transferred into the shared coordinate system to locate Eduard within the map.

| ![[AprilTagTest3.PNG\|24%]] | ![[iPhone_MiniMap_2D-1.png\|24%]] | ![[iPhone_MiniMap_2D-3-1.png\|24%]] | ![[iPhone_MiniMap_2D-5.png\|24%]] |
|---|---|---|---|
| Virtual cubes | Spatial relationships between mapped AprilTags |  |  |

During gameplay, the observed positions of known floor markers are compared with their stored map positions. Corrections are based on multiple measurements and applied gradually, helping maintain the map's horizontal alignment without noticeable jumps in the AR view.

Further integration of LiDAR-based environmental capture was postponed so that development could first focus on placing a track within the room and testing the interaction mechanisms. Consequently, the marker-based map did not automatically describe physical obstacles or determine which areas were suitable for driving. Incorporating detected floor surfaces and obstacles into this map remains a possible extension for future development.

With this spatial foundation established, the next Section returns to the menu-based description and explains how the application records a map for course creation.

## Scanning AprilTags to Create a Map

Selecting `Create Course` within `Courses` opens the course-creation interface implemented in *CreateMapView.swift*. Its first stage, `Create Map`, records the floor markers within the coordinate system described in Section [[}BA4 - Courses#EdukARt's Coordinate System and 2D Minimap|EdukARt's Coordinate System and 2D Minimap]].

| ![[iphone-6-4-1.png\|23%]] | 72% |
|---|---|
| Map creation | Figure @fig:iphone-6-4-1 shows the scanning interface. The camera image helps users locate the physical markers, while the minimap displays their recorded positions and orientations. Users move through the environment to capture further markers and can restart the scan using `Reset`.<br><br>Camera frames are processed through *CameraARView.swift*, which uses the SwiftAprilTag library to detect visible markers. *AprilTagLocalization.swift* estimates their poses and expresses them within the map coordinate system. At the beginning of scanning, the smallest currently detected ID is selected as the reference. |

The reference is established from 20 valid pose estimates. Their positions and horizontal orientations are averaged before the marker is entered into the map at $(0,0)$. Its horizontal orientation also determines the orientation of the minimap: rotating the reference marker by 90° before scanning makes the same physical marker arrangement appear rotated in the two-dimensional view. Stricter quality checks are applied because this reference determines the alignment of the entire map. Reference measurements are accepted only within a camera-to-marker distance of 1.2 m.

Once the reference has been established, *AprilTagMapBuilder.swift* collects ten valid measurements for each additional marker and averages its horizontal position and orientation. During testing, pose estimates appeared less reliable at viewing distances of around 4 m. To avoid widely separated map markers, the implementation applies a separate neighbourhood rule: a new marker must lie within 3 m of at least one already mapped marker. This allows the map to grow beyond the immediate area around the reference while encouraging a denser marker arrangement.

The live map is displayed through *AprilTagMapView.swift*, which passes the recorded positions to the shared renderer in *MapCanvasView.swift*. Reusing this renderer keeps the representation consistent with the maps used for course editing and gameplay.

Selecting `Next: Draw Road` fixes the recorded marker geometry for the remaining creation stages.

The implementation separates camera handling, marker localization, map construction, and visualization into dedicated components, as outlined in Table @tbl:apriltag-mapping-components.

| Component | Responsibility |
|----------------------------------|------------------------------------------------------------------|
| CameraARView.swift | Provides the camera and AR session, detects AprilTags through SwiftAprilTag, and passes their detections to the localization and mapping components. |
| AprilTagLocalization.swift | Selects and stabilizes the reference marker, checks pose quality, and determines marker positions and orientations within the map coordinate system. |
| AprilTagMapBuilder.swift | Collects and averages measurements, checks the distance to known markers, and assembles the recorded map points. |
| AprilTagMapView.swift | Prepares the live map data for display through the shared map renderer. |
| MapCanvasView.swift | Provides the reusable two-dimensional representation of marker positions, IDs, and orientations. |

: Software components responsible for recording and displaying the AprilTags {#tbl:apriltag-mapping-components}

## Draw Road: Creating the Virtual Race Track

After recording the AprilTags for the minimap, selecting `Next: Draw Road` opens the second stage of *CreateMapView.swift*. The first approach was to generate a track by connecting the recorded markers. However, this would have tied the route to their physical placement. The markers were intended to support localization, while users should be able to create different tracks within the same environment.

The prototype therefore allows users to draw the track freely on the recorded map, as shown in Fig. @fig:apriltag-raum-strecke-raw-proc-1815. The markers provide spatial orientation without prescribing the route. Drawing takes place in one continuous stroke, with its beginning defining the start, shown in yellow, and its end defining the finish, shown in green. Selecting `Reset` clears the track so that it can be drawn again. The prototype supports a single run from start to finish instead of multiple laps.

Drawing is handled through *GameMapView.swift* and the shared *MapCanvasView.swift*. Finger positions are converted from display coordinates into horizontal map coordinates and passed to *Course.swift*. *ARTrackRenderer.swift* uses these positions to construct the track's representation within the shared AR reference.

The initial idea was to display a dashed centerline resembling road markings. The recorded points were used directly to construct it, but their spacing varied with drawing speed and small finger movements. This produced inconsistent dash lengths and spacing and also made the construction of road boundaries difficult. Figures @fig:strecke-zeichnen1 and @fig:strecke-zeichnen2 show early AR visualizations using line segments and virtual cubes to examine the resulting geometry.

| ![[strecke-zeichnen1.PNG]] | ![[strecke-zeichnen2.PNG]] | ![[Apriltag_raum-strecke-raw-proc_1815.PNG]] | ![[Apriltag_raum-strecke-raw-proc_1816.PNG]] |
|---|---|---|---|
| [Early AR track visualization using line segments] | [Early AR track visualization using virtual cubes] | [Track geometry during drawing] | [Processed track geometry after drawing] |

The recorded input was therefore processed before being used for AR rendering. *Course.swift* removes redundant points, smooths the line, and generates new points at approximately 10 cm intervals. This produces a more regular centerline whose point distribution no longer depends directly on drawing speed. Figure @fig:apriltag-raum-strecke-raw-proc-1815 shows the raw input during drawing, while Fig. @fig:apriltag-raum-strecke-raw-proc-1816 shows the processed result after the finger is released.

A separate problem concerned the centerline appearing over the physical robot in the AR view. An occlusion model aligned with Eduard was tested to hide the line behind its geometry, while road boundaries were added on either side. Once this representation appeared satisfactory, tests with the moving robot showed that the occlusion model lagged behind Eduard and did not consistently conceal the line. The dashed centerline was therefore removed, while occlusion was retained for virtual game elements.

After several experiments with their appearance, the road boundaries were implemented as continuous white lines positioned 30 cm on either side of the centerline. The resulting width of 60 cm is defined in *TrackRules.swift*. Making this width configurable remains a possible extension to accommodate robots of different sizes.

Selecting `Next: Add Items` continues to the placement of interactive game elements, described in Section [[}BA4 - Courses#Add Items and Obstacles: Placing Game Elements|Add Items and Obstacles: Placing Game Elements]]. Table @tbl:track-creation-components summarizes the components responsible for track input, processing, and rendering.

| Component | Responsibility |
|----------------------------------|------------------------------------------------------------------|
| GameMapView.swift | Combines the recorded marker map with the editable track and forwards drawing input to the track-processing component. |
| MapCanvasView.swift | Displays the map and track, captures finger movements, and converts display positions into map coordinates. |
| Course.swift | Collects drawing input and simplifies, smooths, and resamples it into the processed track centerline. |
| ARTrackRenderer.swift | Constructs the three-dimensional road surface, boundaries, and start and finish markings from the track data. |
| TrackRules.swift | Defines the shared physical road width used for the track representation. |

: Software components responsible for track creation and representation {#tbl:track-creation-components}

%% Entwurf (aus \begin{comment}):
wurde überlegt ob man einen punktescore macht, aber zu kompliziert, deswegen nach bestzeit. münzen MUSS man sammeln sonst verliert man zeit, soll verhindern dass man quer durch die strecke fährt und direkt das ziel erreicht, ohne die strecke zu fahren. es wurde veruscht eine out of bounds erkennung zu machen, die verhindert, dass man die strecke verlässt, aber für den prototypen erstmal zu kompliziert.
%%

%% Entwurf (aus \begin{comment}):
ARkit ist, wie bereits in Kapitel \ref{subsec:game-engines-mr-applications} erwähnt, Apples natives Framework zur Entwicklung von Augmented- und Mixed-Reality-Anwendungen. Es gibt hierbei bereits einige testbare Funktionen, wie z.B. die „Scene Reconstruction“, also das Anzeigen eines LiDAR-Meshes der Umgebung. Hierbei wird über erkannte Objekte ein Netz gelegt, welches die Formen des Objekts anzeigt (vgl. Mesh-Foto). Für die anfänglichen Experimente wurde die rekonstruierte Geometrie der Umgebung eingefärbt, abhängig von der Entfernung der Objekte, um die Tiefeninformationen zu visualisieren. 

% Es fiel auf, dass das Mesh an sich zwar die Umgebung sehr gut erkennt, allerdings je länger man das Mesh betrachtet, es sich weiterhin immer wieder updatet, dabei teilweise verschlechtert und die verwendete Mesh-Darstellung in diesem Implementierungsstand nicht persistent gespeichert wurde, sondern innerhalb der laufenden ARSession fortlaufend aktualisiert wurde. Diese laufende aktualisierung sorgte dafür, dass wenn man sich ein paar Mal im Kreis dreht und die Position verändert, verschiebt sich zum Teil auch das Mesh (vgl. Fig xy). 

Außerdem lies sich feststellen, dass das Mesh in der Distanz ungenauer wurde und je weiter entfernt Objekte waren, desto ungeanauer wurde die Darstellung. Dies ist ein bekanntes Problem von ARKit, da die Genauigkeit der Tiefeninformationen für den Bereich von 30 bis 50cm optimiert ist und außerhalb dessen abnimmt \cite{iphone-distances}. 

Die Farbe selbst ist abhängig davon, wie weit die jeweiligen Bereiche des Meshes vom iPhone entfernt sind. Je näher man einem Objekt kommt, desto roter wird es, je weiter weg, desto blauer. Darauf aufbauend wurde untersucht, wie man die nun gescannte Umgebung speichern und wieder laden kann, um Strecken erstellen zu können. Das Speichern selbst war zwaar technisch möglich, problematisch war jedoch die erneute räumliche Zuordnung dieser Karte zur gleichen physischen Position im Raum, da hierfür eine neue ARkit Session gestartet werden musste, die wiederum ein neues Koordinatensystem erzeugte. 

Es wurde also untersucht, wie das ARkit Koordinatensystem im Raum aussieht, indem am Ursprung ein Ursprungsmarker virtuell im Raum platziert wurde. Fig xy zeigt diesen Marker und damit auch das Koordinatensystem von ARkit. Es ist jedoch zu beachten, dass das iPhone zur Darstellung der Z-Achse in positiver und negativer Richtung auf besagter Achse leicht verschoben werden musste, um die Achsen in der iPhone Ansicht sehen zu können. Wie man aber erahnen kann, geht die X-Achse quer durch das iPhone, während die horizontale Z-Achse durch den Mittelpunkt des iPhones in Blickrichtung bzw. Gegenrichtung der Kameras beim Start der AR-Session. Die Y-Achse ist anhand der Gravitation ausgerichtet und zeigt vertikal nach oben. Der Ursprung sowie die Ausrichtung der X- und Z-Achse sind also abhängig von der Position und Orientierung des iPhones beim Start der ARSession, was für ein festes Koordinatensystem ungünstig ist.

Um das Problem zu Lösen wurde in besagtem ersten Implementierungsstand deshalb nicht mehr vollständige LiDAR-Mesh gespeichert, sondern eine vereinfachte Bodenkarte aus erkannten Flächen erzeugt. Die anfängliche Idee war es, vom Nutzer dann beim Laden der Karte zu verlangen, diese im Raum zu positionieren und selbst auf Übereinstimmung zu prüfen, um das Problem des verschobenen Sessionursprungs zu umgehen. Es zeigte sich jedoch, dass auch das Platzieren der Bodenkarte nicht immer exakt physisch auf den Boden gelegt werden konnte und die manuelle ausrichtung der Karte sich als sehr umständlich und schwierig erwiesen hat, weil diese positionierung selbst auch wieder von der Bewegung des iPhones abhängig war und wenige Zentimeter Abweichung auf die Distanz gesehen zu einer deutlich verschobenen Position der Karte im Raum führte. 

Zusätzlich zeigte sich dieser Ansatz aus mehreren Gründen als zu komplex: Zum einen wurden die Kacheln nicht wirklich stabil im Raum positioniert; vor allem bei größeren Raumflächen kam es zum Ruckeln und zum Verschieben der gesamten Position schon während des Scans. Das iPhone wurde währenddessen auch sehr heiß und die Ansicht zunehmend ruckelnd, und das trotz der Reduktion der angezeigten Frames und verschiedener Versuche der Performanceoptimierung. Es wurde deutlich, dass ein anderer Ansatz her musste, bei dem ein fixer Punkt im Raum die Position der Karte definieren sollte.

Hierfür war die anfängliche Idee, die Bodenkacheln direkt schon beim Scan und auch beim erneuten Laden an einen Ankerpunkt zu fixieren, also an einen festen Marker auf dem Boden, der den Scan und den Reload miteinander verbindet. Hierfür wurde sich für AprilTag-Marker entschieden, also QR-Code-ähnliche schwarz-weiße Quadrate, die auf Abbildung 3 sichtbar sind und besagter Referenzpunkt für die Bodenkacheln sein sollten. Der Scan begann damit mit dem Erkennen des ersten AprilTags und dem Ausrichten dieses Tags innerhalb eines dazu passenden Quadrats, bis die Position übereinstimmte. Beim erneuten Laden musste eben dieser AprilTag wieder im Quadrat ausgerichtet werden, um die Bodenkacheln an die richtige Stelle zu laden. Das erwies sich aber leider ebenfalls nicht als reproduzierbar und zeigte weiterhin Abhängigkeit davon, aus welcher Höhe und in welchem Winkel der Tag gescannt wurde. Es wurde versucht, das Problem zu lösen, indem nicht nur ein einzelnes Bild innerhalb des Positionsquadrats verwendet wurde, sondern ein Mittelwert aus 10 guten Bildern. Allerdings blieb das Problem dennoch bestehen, die Performance war weiterhin nicht zufriedenstellend und das iPhone noch immer sehr warm.

Zusammenfassend zeigte sich, dass nicht ARKit grundsätzlich ungeeignet war, sondern dass das in EdukARt zunächst verwendete, rein sessionbasierte ARKit-Weltkoordinatensystem ohne zusätzliche physische Referenz nicht ausreichte, um eine Spielkarte reproduzierbar zu speichern und erneut an derselben Stelle im Raum zu laden. Zwar konnte aus dem LiDAR-Mesh eine vereinfachte Bodenkarte in Form von Floor Tiles gespeichert werden, diese Daten lagen jedoch relativ zu einem Ursprung, der von der jeweiligen ARSession und damit von der Startposition und Orientierung des iPhones abhängig war. Beim erneuten Laden musste die Karte daher manuell über einen Raycast auf den Boden platziert werden, wodurch schon kleine Abweichungen in Position oder Rotation zu deutlich sichtbaren Verschiebungen im Raum führten. 

Der Versuch, die Floor-Tile-Map zusätzlich über einen physischen Marker zu stabilisieren, zeigte zwar, dass ein wiedererkennbarer Referenzpunkt grundsätzlich der richtige Ansatz war, löste die Probleme des aufwendigen LiDAR-basierten Raumscans jedoch nicht vollständig. Deshalb wurde der Floor-Tile-Ansatz verworfen und AprilTags wurden nicht nur als Hilfsmarker, sondern als zentrale Grundlage für ein eigenes, reproduzierbares EdukARt-Koordinatensystem verwendet.
%%

%% Entwurf (aus \begin{comment}):
Für die im folgenden Beschriebene 2D Minimap wurden die Vorteile beider obengenannter Koordinatensysteme, dem ARKit Koordinatensystem und dem AprilTag Koordinatensystem, vereint. Während das ARKit Koordinatensystem den Vorteil hat, dass es auf Basis der Gravitation und der im iPhone integrierten Sensoren die Y-Achse sehr gut erfassen kann, wodurch der Boden unvergleichlich gut erkannt werden kann, hat das AprilTag Koordinatensystem den Vorteil, dass es die Positionen der Tags zueinander sehr genau erkennen kann. 

Hier stellte sich dann die Frage, ob das ARKit Koordinatensystem überhaupt für den Prototypen nötig ist oder nicht eine 

Die 2D-Minimap vereint damit diese Vorteile in einem eigenen EdukARt-Koordinatensystem. Die erkannte AprilTag-Pose wird zunächst mithilfe der ARKit-Kamerapose in das ARKit-Weltkoordinatensystem übertragen. Anschließend wird der erste Referenz-Tag als Ursprung verwendet, seine horizontale Ausrichtung übernommen und daraus ein neues, auf die Bodenebene reduziertes X-Z-Koordinatensystem erstellt. Dadurch ist die Karte nicht mehr abhängig vom Startpunkt der ARSession, sondern kann über denselben physischen AprilTag reproduzierbar im Raum positioniert werden. Um die ungenaue Erkennung der Y-Achse bei weiter entfernten Tags zu kompensieren, wird die statt der AprilTag Y-Achse die des ARKit-Koordinatensystems verwendet, die ja auf Basis der Gravitation und der im iPhone integrierten Sensoren funktioniert. Und da insgesamt davon auszugehen ist, dass der Boden, vor allem Indoor, immer Waagrecht ist, wurde diese Achse sozusagen ersetzt.

Im Zuge der Idee, diese Art der Kartierung zu verwenden, wurde die Idee, auf den LiDAR des iPhones zuzugreifen fürs erste verworfen. Stattdessen wurde versucht, die im Raum auftretende Messungenauigkeit durch die Verwendung von mehreren AprilTags zu kompensieren und die ohnehin geplante Eigenschaft des Spiels, dass man dem Roboter folgen und sich im Raum bewegen muss, zu nutzen, um die Karte im Spielverlauf stabil zu halten und die Messungenauigkeit des AR-Kit Koordinatensystems durch mehrere Distanzerkennungen verschiedener Apriltags auszugleichen. 

Anfänglich wurde untersucht, ob 4 Tags jeweils an den Ecken eines Raumes ausreichen, um eine Karte dessen zu erstellen. Es zeigte sich zwar, dass dies im vorhandenen 5x8m Raum tatsächlich der Fall war und 

Die erkennung des ersten Referenztags wurde über einen Mittelwert bestehend aus 10 gut erkannten Posen gebildet, um die initiale Ausrichtung des Koordinatensystems zu stabilisieren. 

Die Minimap 2d vereint daher beide vorteile beider koordinatensysteme in einem neuen koordinatensystem. Vereinfacht gesagt nimmt es das auf basis des ersten gescannten apriltags koordinatensystem als ausgangsbasis und projiziert es auf den boden, also der 0er y-achse des arkit koordinatensystems. So ist der Ursprung immer fix abhängig vom apriltag und auch immer fest auf dem boden, und da das arkit koordinatensystem im 3m radius um das iphone herum super ist und nur auf die distanz hinweg schlechter wird, dies allerdings mit den apriltags wieder korrigiert wird, ist die minimap ein sehr stabiles und reproduzierbares koordinatensystem, das auch in der realen welt gut funktioniert. Es wurde getestet, dass theoretisch 4 Tags eine raumgröße von 8x5m abdecken können, allerdings machte dies dann für den prototypen schwierig sich zurecht zu finden, da mit der neuen herangehensweise ohne den lidar basierten fußbodenscan die minimap eben nur auf den apriltags basierte und keine infos vorhanden waren, wo dort reale hindernisse sind. In zukünftigen versionen soll dies noch hinzugefügt werden, dass die minimap auch direkt die über den lidar erkannten hindernisse in die minimap mit einzeichnet, dass man nicht quzer über das sofa eine strecke zeichnen kann - für den prototyp wrude dies allerdings erstmal hinten angestellt.

So ist der Ursprung immer fix abhängig vom apriltag und auch immer fest auf dem boden, und da das arkit koordinatensystem im 3m radius um das iphone herum super ist und nur auf die distanz hinweg schlechter wird, dies allerdings mit den apriltags wieder korrigiert wird, ist die minimap ein sehr stabiles und reproduzierbares koordinatensystem, das auch in der realen welt gut funktioniert. Es wurde getestet, dass theoretisch 4 Tags eine raumgröße von 8x5m abdecken können, allerdings machte dies dann für den prototypen schwierig sich zurecht zu finden, da mit der neuen herangehensweise ohne den lidar basierten fußbodenscan die minimap eben nur auf den apriltags basierte und keine infos vorhanden waren, wo dort reale hindernisse sind. In zukünftigen versionen soll dies noch hinzugefügt werden, dass die minimap auch direkt die über den lidar erkannten hindernisse in die minimap mit einzeichnet, dass man nicht quzer über das sofa eine strecke zeichnen kann - für den prototyp wrude dies allerdings erstmal hinten angestellt.

Die generelle funktionsweise der minimap ist also, dass erstmal der erste apriltag gescannt wird un der 0,0 damit als ursprung des koordinatensystems gesetzt wurde (vglk. fig eduzkart map coordinate system). Ausgehend von diesen ursprung sollte dann mit weiteren scans von mehreren apriltags eine karte im raum erstellt werden, die passend zu den abständen der apriltags zueinander ist. hierfür wuzrde ein schwellenwert von 3m gesetzt - sind die tags weiter als 3m voneinander entfernt, werden sie nicht mehr in die minimap übernommen und man muss sie näher zueinander schieben oder mehr tags verwenden. generell werden die tags von 0-40 fürs spiel unterstützt (bzw. diese wurden ausgedruckt), generell können aber aufgrund der verwendeten bibliothek x apriltags genutzt werden , wobei 0 für den roboter reserviert ist.  
die erkennung vom ersten tag selbst wurde, wie auch alle anderen, mit einem mittelwert von 10 guten bildern verbessert, da der start der kamerasession am iphone wenn man da gerade das handy doof bewegt hat den tag manchmal falsch erkannt hat. dabei ist es egal, wie das iphone positioniert wird, hauptsaache der tag befindet sich sichtbar in der kamera. es ist auc hegal wie viel man das handy dabei bewegt, wolange der tag sichtbar ist. die minimap basiert darauf, immer 2-3 tags in der kamera positionsmäßig zueinander ausgerichtet wurden. verändern sich dann diese tags wird danach geprüft, ob die position mit den anderen übereinstimmt und die bisherig gemessenen werte vergleihcen werden, falls nicht, wird leicht angepasst. so wird geprügt während der gesamten kartierung. 

Fig 4.23 zeigt grafisch genau das prinzip der minimap. es handelt sich bei dieser darstellung um eine live ansicht, welche tags im bezig zu welchen anderen erkannt und distanziert wurden. Die linien verdeutlcihen alle gesehenen und erkannten abhängigkeiten, die entstanden sind, indem der raum einmal vom ursprungstag aus (linkes bild in der abbildung, rot markiert) von rechts nach links gescannt wurde. die konkreten verbindungen sind dabei natürlich abhängig von der raumbeschaffenheit - wenn ein sofa zwischen 2 tags steht, würde zwischen diesen beiden keine distanz berechnet werden können, weil niemals beide tags gleichzeitig in der kamera sichtbar sind. diese distanz ließe sich dann schätzungsweise berechnen, indem man die positionen aller anderern voneinander abhängigen tags betrachtet.

Technisch betrachtet wird das koordinatensystem imemr größer, je weiter die abstände der tags zueinander sind, mit einer mindestgröße von x metern, damit man auch eine kleine demo mit nur einem vorhandenen apriltag zeigen kann. Die maximalen abmaße in breite und höhe werden dabei auf basis der pixelmaße des iphones berechnet, sodass die karte auf dem bildschirm nicht verzerrt wird und proportional passend vom iphone zum raum ist. Innerhalb dieser karte mit dem ursprung 0,0 da, wo der erste apriltag erkannt wurde, wird dann ein koordinatensystem erstellt, das dann für den gesamten rest des spiels aus gültig ist. hier werden hinternisse und items reingelegt, die dann auch wieder nur 2d koordinaten in diesem system sind und über das ARkit koordinatensystem dann bei spielstart (vgl. kapitel spielstart) zurück in den 3D raum projiziert werden.

Ob und wie gut dies dann funktioniert wurde ebenfalls direkt getestet, indem virtuelle würfel mit in der größe der Apriltags von 9,6cm auf die apriltags gelegt wurden. Die abbildung 4.19 zeigt symbolhaft wie gut dies fgunktioniert hat, wobei der würfel unten rechts vom würfel oben links ca. 6m entfernt ist. Hier ist außerdem direkt die überarbeitete Version der Minimap oben rechts in der ecke sichtbar, in weöcher die tatsächliche orientierung der apriltags direkt mit gemessen und in die minimap abgelegt wurde. die beiden beilder (apriltag drehung raum) zeigen hier nochmal, dass die karte auch stabil ist, wenn der benutzer sich im raum um 180° dreht - sowohl was die raumkarte angeht als auch die position des roboters im raum (gelber punkt).

Die abbildungen bis hier zeigen allerdings auch alle noch die funtkionalen tests, ohne dass für das spiel relevante daten tatsächlich gepsichert und auch wieder abgerufen werden konnten. Wie genau dies implementiert wurde, wird im nächsten Kapitel erklärt.
%%

%% Entwurf (aus \begin{comment}):
\subsubsection{Scan Environment: Capturing the Physical Surroundings}
\label{subsubsec:scan-environment}
Um nun die Minimap 2d auch als spielbares element zu integrieren war es nötig, die position der apriltags im raum zu speichern und die karte auch wieder auf basis des kartenurpsrungs, also des Referenzapriltags, zu laden.
die minimap sollte insgesamt mehrere funktionen erfüllen. Beim erstellen der karte sollte sie so genau wie möglich erstellt werden, alle erkannten tags betrachten und bezugspunkte zueinander herstellen, was ein sehr rechenintensiver prozess ist. Beim laden der karte allerdings sollte dann die vorhandene karte nicht mehr verändert werden können, sondern lediglich die position im raum auf basis der apriltags geprüft und ggf. korrigiert werden. es wurde daher beschlossen, im menü direkt eine unterteilung vorzunehmen und die kartenerstellung getrennt vom spielstart zu implementieren, vor allem um fürs erste innerhalb des projekts die rechenintensiven prozesse direkt zu trennen. Ob die anzeige von courses außerhalb von "Start Game" nun user experience mäßig gut ist, muss noch analysiert werden. 

für die erstellung der karte wurden also auf basis von immer mindestens 2 sichtbaren und weniger als 3m vonreinadner entfernten apriltags die positionen und abstände zueinander ermittelt und gespeichert. dies wurde dann im nächsten schritt als eine feste karte gespeichert, die nicht mehr verändert werden kann. neue apriltag kartten können nur durch einen erneuten scan geändert werden. diese fix gespeicherte karte wurde dann als basis verwendet, um die strecke und die items zu integrieren - dazu mehr im nächsten kapitel.
%%
%% Selecting `Next: Add Items` continues to the placement of interactive game elements on the map, which are described in the next [[}BA - Main#Virtual Game Elements: Creation and Interaction]]. The responsibilities for track input, processing, and spatial representation are divided between the components listed in Table @tbl:track-creation-components. %%

## Add Items and Obstacles: Placing Game Elements

The final stage of course creation allows users to place items and obstacles on the recorded map. Their positions use the same coordinate system as the track, allowing them to be displayed within the physical surroundings during gameplay.

Early experiments reused the map's touch interaction for both drawing the track and placing objects. An editing mode selected whether input created track points, coins, or itemboxes. Although this allowed objects to be positioned, switching between drawing and placement modes was considered less intuitive during development. Object placement was therefore separated from track drawing. A horizontal palette grouped the available elements into items and obstacles, and drag-and-drop was introduced to combine object selection and positioning in a single gesture.

| ![[iphone-6-7.png\|23%]] | 72% |
|---|---|
| Placing items and obstacles | Figure @fig:iphone-6-7 shows the `Items / Obstacles` stage in *CreateMapView.swift*. The horizontally scrollable palette contains four manually placeable items and four obstacles, represented by symbols and names. Users hold an element and drag it onto the map, where its symbol appears.<br><br>`Undo` removes the most recent placement, while `Reset` clears all placed objects without removing the recorded markers or track. Existing objects cannot currently be moved directly, so correcting their positions requires undoing placements or resetting the arrangement. When an element is dropped, *MapCanvasView.swift* converts its display position into map coordinates and passes these to *GameMapView.swift*, which creates the placed object. |

Selecting `Save Course` completes course creation. New courses are assigned a name, and *GameMap.swift* combines the reference marker ID, recorded marker positions and orientations, processed track, and placed objects. *GameMapStore.swift* saves these data locally in `game-maps.json`, allowing courses to be reopened after the application has been closed.

After saving, the application returns to `Courses`, where stored courses can be edited or deleted. Editing begins at `Draw Road`, allowing the track and object arrangement to be changed while retaining the recorded marker map. Creating another course currently requires a new marker scan.

The following section describes the creation of the virtual game elements and their interaction with the robot. Table @tbl:object-placement-components summarizes the components responsible for placement and course storage.

| Component | Responsibility |
|----------------------------------|------------------------------------------------------------------|
| MapCanvasView.swift | Displays placed objects, receives drag-and-drop input, and converts drop positions into map coordinates. |
| GameMapView.swift | Creates placed objects from map input and applies object-specific placement rules. |
| GameMap.swift | Defines object types and placement data and combines them with the recorded markers and track in a complete course. |
| GameMapStore.swift | Saves and loads courses locally and manages updates and deletion of stored courses. |

: Software components responsible for object placement and course storage {#tbl:object-placement-components}
