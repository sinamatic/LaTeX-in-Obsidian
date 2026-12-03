# Robot Eduard as the Physical Platform

For the first prototype of EdukARt, the mobile robot Eduard by EduArt Robotik GmbH[^2] was used as the physical platform. EduArt originated from the robotics environment at Technische Hochschule Nürnberg Georg Simon Ohm and has close connections to the university's RoboCup team autonOhm[^3]. The company develops robotic platforms that transfer concepts and components from industrial mobile robotics into compact systems for education, research and prototyping.

Eduard is designed as a flexible research and development platform. It incorporates products and components from different industrial manufacturers and is itself used by industry partners for prototyping, testing and demonstration purposes. This makes it suitable as a representative platform for developing and evaluating new hardware and software concepts. EdukARt follows the same idea by using Eduard as the physical platform for a new proof of concept.

## Company and Project Context

EduArt Robotik GmbH was founded in 2021 by Prof. Dr. Stefan May and Markus Fenn. The original objective was to make mobile robotics accessible for education while using concepts and components that are also relevant in industrial robotic systems.
This background is still reflected in the company's work, which combines educational robotics with research, software development, robot prototyping and industrial automation.

Eduard was the first central robot platform developed around this idea. It can therefore be used for teaching mobile robotics as well as for testing sensors, actuators, algorithms or other hardware and software concepts[^4].
This concept also makes Eduard suitable as a smaller representative platform for developments that would otherwise require considerably larger mobile robots.

| ![[Eduard_schrägHinten.png\|5cm]]                    | ![[Eduard_mitLidar.png\|6cm]]                    |
| ---------------------------------------------------- | ------------------------------------------------ |
| Eduard in fluorescent red color with Off-Road wheels | Blue Eduard with mecanum wheels and LiDAR on top |

The product portfolio has expanded beyond Eduard. The mobile platform Arthur[^5] focuses on mobile manipulation and can combine an omnidirectional mobile base with a robotic arm such as the igus ReBeL. It is intended for applications such as autonomous transport, machine operation, object manipulation and the RoboCup Smart Manufacturing League (former \@Work).
A further product is the sensor ring Vision360[^6], a modular arrangement of 3D Time-of-Flight sensors. Multiple sensor modules can be distributed around a robot and combined to provide up to $360^\circ$ environment coverage. The system is intended for obstacle detection and collision avoidance and can be adapted to robots of different shapes and sizes.

| ![[Arthur_Sight.png]] | ![[Punktwolke_vision360.png]] |
|---|---|
| Robot Arthur with red boxes indicating the fields of view of its surrounding sensor ring Vision360 | Resulting Vision360 point cloud of a room |

| ![[kinematicsKit-kim.png\|40%]] | 51%                                                                                                                                                                                                                                                                                                                                                                                                                                     |
| ------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Kinematics Kit Kim              | Instead of providing a complete robot, the Kinematics Kit Kim follows another approach. It provides modular control, motor and power electronics from which users can build their own robot around a Raspberry Pi or an external computer. Depending on the configuration, up to eight DC motors can be controlled. The kit is used, for example, in RobotsUnite projects, where students design and build their own mobile robots[^1]. |

In addition to these products, EduArt develops customized robotic systems and software, automation prototypes and autonomous drone applications. PCB design and prototype assembly are also carried out in-house, allowing electronics developed for individual projects to be transferred into later robot prototypes.

This combination of education and industrial development is also visible in collaborations with other companies. Different Eduard configurations integrate industrial components such as Siemens SIMATIC computing systems or drive components from FAULHABER. Eduard has also repeatedly been used to demonstrate technologies from industrial partners. At Hannover Messe, for example, Eduard was presented at the FAULHABER booth[^7].
Other exhibition applications included a functional-safety demonstration with Neuron Automation[^8]
and demonstrations with SICK at SPS[^9].
The relationship with igus is similarly reflected in the hardware: Arthur can be equipped for example with an igus ReBeL robot arm, while Eduard has also been demonstrated with ReBeL systems at trade fairs[^10].

Eduard itself regularly attracts considerable attention at exhibitions. Both children and adults are interested in seeing the robot move and often want to control it themselves. This makes the platform particularly suitable for applications in which visitors should not only observe a robotic system but directly interact with it.

Eduard therefore provides a suitable foundation for EdukARt. Its mobility, accessible controls, and existing appeal to exhibition visitors offer a starting point for turning robot interaction into a mixed-reality game. Instead of using Eduard only for free driving, the robot becomes part of a game with a defined objective. EdukARt is therefore intended to make the platform's existing exhibition use more engaging and provide a reusable experience in which visitors explore the robot's capabilities through direct interaction.

To support reuse at different events, the setup should not depend on one fixed exhibition environment. Eduard may be presented at EduArt's own booth, integrated into a partner's exhibition space, or used in considerably smaller demonstration areas. The game concept should therefore support a modular setup that can be assembled quickly and adapted to the available space without requiring a permanently installed tracking or projection infrastructure.

## Technical Capabilities of Eduard

Table @tbl:eduard-technical-data summarizes Eduard's technical specifications and available configurations, based on EduArt's datasheet[^11].

| Category | Specification |
|-----------------------------|-----------------------------------------------------------------------|
| Dimensions $(W \times H \times D)$ | $380 \times 210 \times 420$ mm |
| Weight | 7.6 kg |
| Kinematics | Skid steering with Off-Road wheels;<br> omnidirectional Mecanum steering |
| Maximum speed | Off-Road: 0.56 m/s; Mecanum: 0.32 m/s |
| Payload | Off-Road: 5 kg; Mecanum: 10 kg |
| Battery runtime | Up to 4 h of driving time |
| Charging time | Approximately 3 h |
| Battery | 4.5 Ah nickel-metal hydride battery (NiMH) |
| Available voltage outputs | 19 V DC; 12 V DC; 5 V DC; // battery voltage of approximately 17.5–30 V |
| Integrated sensors | Four Time-of-Flight distance sensors; six-degree-of-freedom IMU; voltage and temperature monitoring; high-precision incremental encoders |
| Connectivity | WiFi; Ethernet; USB 3.0 and 2.0; two CAN interfaces; Bluetooth 4.0; Arduino-Uno-compatible GPIOs including I/O, I²C, SPI, and UART |
| Bluetooth controllers | PlayStation 5 controller; optionally Steam Deck |
| Onboard computer | IOT: Siemens SIMATIC IOT2050 Advanced; Debian 10 Buster<br> IPC: Siemens IPC127E, IPC227E, or IPC227G; Debian 10 Buster or Edge Runtime<br> Raspi: Raspberry Pi 5; current Raspberry Pi OS |
| Programming | ROS 1 or ROS2 nodes using Python or C++; Node-RED |

: Technical specifications and configurations of Eduard {#tbl:eduard-technical-data}

In addition to its physical capabilities, Eduard's existing software provides a basis for integration into EdukARt. EduArt defines a common ROS2 interface across its robot platforms, through which external software can control movement, activate or deactivate the robot, and change its lighting[^12]. These functions allow the game application to influence Eduard's physical behavior and provide visible feedback, while the robot's existing software continues to handle drive control. EdukARt can therefore build on an already operational robot without requiring modifications to its drive hardware.

For the initial prototype, Eduard is used in a basic configuration with Mecanum wheels. These enable lateral movement in addition to forward and backward motion, allowing the robot to maneuver along freely arranged indoor tracks.

In this setup, Eduard provides the physical movement and feedback, while the iPhone captures the spatial game environment and displays the virtual content. Connecting these components requires communication with the robot, determination of its position and orientation, and coordination between physical movement and virtual game events. The following Chapter, [[}BA - Main#Design and Implementation of EdukARt|Design and Implementation of EdukARt]], builds on these requirements to develop the game concept and explain its implementation.

[^1]: [EduArt Robotik: Product page of Kinematics Kit Kim](https://www.eduart-robotik.com/products/kinematicskit-kim)
[^2]: [Website of EduArt Robotik GmbH](https://www.eduart-robotik.com/)
[^3]: [autonOhm Team of Technische Hochschule Nürnberg Georg Simon Ohm](https://www.th-nuernberg.de/fakultaeten/efi/forschung-an-der-fakultaet-efi/forschungsaktive-labore/mobile-robotik/robocup-work/team/)
[^4]: [EduArt Robotik: Product page of Eduard](https://www.eduart-robotik.com/products/rd-platform-eduard)
[^5]: [EduArt Robotik: Product page of Arthur](https://www.eduart-robotik.com/products/atWork-platform-arthur)
[^6]: [EduArt Robotik: Product page of Sensor Ring Vision360](https://www.eduart-robotik.com/products/sensorring-vision360)
[^7]: [EduArt Robotik on LinkedIn: Eduard at the FAULHABER booth](https://www.linkedin.com/posts/eduart-robotik_eduards-ride-in-the-faulhaber-display-case-activity-7057342070536974336--DDm)
[^8]: [Neuron Automation on LinkedIn: functional-safety demonstration with Eduard](https://de.linkedin.com/posts/neuron-automation_tag-1-bei-der-sps-smart-production-solutions-activity-7262078315396521985-TUkI)
[^9]: [EduArt Robotik on LinkedIn: demonstration with SICK at SPS](https://www.linkedin.com/posts/eduart-robotik_robotics-ros2-education-activity-7409158788047581184-5z3k)
[^10]: [EduArt Robotik on LinkedIn: demonstration with igus ReBeL](https://www.linkedin.com/posts/eduart-robotik_motek-innovation-collaboration-robotics-stuttgart-exhibition-activity-7117524882992599041-uKi7)
[^11]: [EduArt Robotik: Eduard datasheet](https://www.eduart-robotik.com/assets/pdfs/Eduard_IOT_Datenblatt_a5_4Seiten_Druck_1mmBeschnitt_BLACK_reihenfolge.pdf)
[^12]: [EduArt Robotik: ROS2 interface documentation](https://github.com/EduArt-Robotik/edu_robot/blob/main/documentation/interface/interface.md)

%% Entwürfe aus der LaTeX-Datei (\begin{comment}), erscheinen nicht im PDF:

\begin{comment}
    
\subsection{Eduard as a Physical Game Element}
\label{subsec:eduard-physical-game-element}

Eduard is intended to be a central and irreplaceable element of EdukARt. Its physical movement should form an essential part of the game. The robot’s position must therefore be known within the game environment, while virtual tracks, items, and obstacles can influence its physical behavior. Conversely, the robot’s movements must be incorporated into the shared game state.
For the initial prototype, Eduard is used in a basic configuration with Mecanum wheels. In addition to forward and backward motion, these wheels enable lateral movement and are therefore suitable for precise maneuvering on freely arranged indoor tracks. Although the Off-Road configuration remains supported in principle, it is not used as the default configuration of the prototype.
No additional LiDAR sensor is mounted on the robot. Instead, the prototype investigates whether the camera and LiDAR sensors integrated into the iPhone 13 Pro are sufficient for capturing the spatial game environment. This keeps the required robot hardware as simple as possible and avoids introducing an additional sensor platform solely for the game. Nevertheless, the robot’s position and orientation within the environment must be determined reliably.
The connection between the native iOS application and Eduard's existing ROS2 interface is described in Chapter~\ref{chap:implementation}.
Eduard thus provides the physical foundation of the game, while the iPhone captures and presents the mobile mixed-reality environment. This division of responsibilities results in requirements concerning communication, spatial alignment, and the relationship between physical movement and virtual game events. These requirements are specified in the following chapter together with the game concept.

\end{comment}
%%
