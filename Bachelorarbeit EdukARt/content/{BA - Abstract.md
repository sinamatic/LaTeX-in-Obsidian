# Abstract

This thesis presents the development of the EdukARt prototype, a mobile mixed-reality racing game. Players steer a physical robot along a virtual race track, interacting with virtual items and obstacles in a real environment. The thesis investigates how an existing mobile robot can be integrated as an active game element into such a game without extensive modifications to its hardware or existing control software.

A prototype racing game was implemented as a native iOS application using Swift, ARKit, and RealityKit. Players control the mobile robot Eduard through an iPhone along a self-created virtual track. Items and obstacles affect its movement and lighting and generate virtual effects, which influence the race time.

Communication uses the robot's existing Wi-Fi network and ROS2 interfaces through an additional Python-based UDP-to-ROS2 bridge. Following initial experiments with LiDAR-based environmental reconstruction, an AprilTag-based spatial reference was developed, which represents all game elements, including the robot, in a shared two-dimensional map. This map serves as a basis for course creation, interaction detection, and placement of virtual content within the physical surroundings.

Testers pointed out that the concept was enjoyable and visually appealing and expressed interest in building and using their own robot for the game. The prototype demonstrates an integration approach that connects virtual game events with physical robot behavior using existing robot interfaces and a shared marker-based spatial reference. Its technical feasibility was demonstrated within the tested Eduard and iPhone setup.
