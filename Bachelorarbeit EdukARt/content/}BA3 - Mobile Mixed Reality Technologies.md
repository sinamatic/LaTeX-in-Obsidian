# Mobile Mixed Reality Technologies

## Game Engines for Mixed-Reality Applications

Unity and Unreal Engine both support cross-platform game development and mobile mixed reality applications, but they emphasize different development workflows. Unity is generally considered more accessible and well suited to rapid prototyping, mobile applications, and 2D games, whereas Unreal Engine places greater emphasis on high-fidelity 3D environments and real-time graphics.[@unityVsUnrealHackr]

For the initial EdukARt prototype, an Apple Silicon MacBook Pro was used as the development system, while an iPhone 13 Pro served as the target and test device. Compatibility with this setup was therefore relevant when evaluating the development tools. The following Table @tbl:unity_unreal_comparison provides a direct comparison of both engines. General characteristics are based on [@unityVsUnrealHackr], while the comparison of macOS support is based on [@unityUnrealMacOSSupport].

| Criterion | Unity | Unreal Engine |
|----------------------|---------------------------------------|---------------------------------------|
| Primary use cases | [[}BA - Glossary#Indie\|Indie]], 2D, and mobile games as well as rapid prototyping | High-end 3D games, cinematic visualization, and graphically demanding multiplayer applications |
| Primary programming language | C\# | C++ |
| Graphics | High-quality rendering; lower photorealistic ceiling than Unreal Engine | High-end real-time rendering, photorealistic visualization |
| Source-code access | Closed source | Source available under Epic's proprietary license |
| Learning curve | Easier than Unreal Engine | More difficult than Unity |
| Asset ecosystem | Large and diverse asset store | Smaller asset store, generally focused on high-quality assets |
| Mobile AR | Supported through AR Foundation with platform providers such as ARKit (Apple) and ARCore (Google) | Supported through the engine's handheld AR framework with platform providers such as ARKit (Apple) and ARCore (Google) |
| macOS support | Strong native Apple-Silicon and iOS/Xcode support | Supported on Apple Silicon, but some advanced rendering features are unavailable |

: Comparison of Unity and Unreal Engine. {#tbl:unity_unreal_comparison}

Godot was also considered because it had already been used successfully in a previous project. However, its ecosystem for mobile mixed-reality applications is less established than those of Unity and Unreal Engine, so it was not evaluated further.

The reviewed literature includes robotics applications that combine ROS or ROS2 with both Unity and Unreal Engine. Compatibility with ROS was therefore not considered a distinguishing criterion between the two engines. Unity was evaluated first because it was also used in several of the reviewed mixed-reality games involving physical robots.

To become familiar with its mobile MR workflow, a small Unity test application was created by following an introductory tutorial. However, the recommended Unity 6.3 LTS release caused several package installation errors on the development system, consisting of macOS 26.0.1 running on an Apple Silicon MacBook Pro. Clearing the package cache, reinstalling Unity and Unity Hub, disabling network-related services, and updating macOS did not resolve the problem. A functional project could only be created after installing an earlier Unity version. Although Unity generally provides strong support for Apple Silicon and iOS development, this demonstrated the additional dependencies and configuration effort introduced by the engine.

Unreal Engine was subsequently evaluated as an alternative. Its initial setup also resulted in problems involving Xcode, the command-line tools, and the Metal toolchain. Further compatibility and packaging problems prevented its standard Handheld AR template from being deployed to the iPhone. The available documentation did not resolve the encountered compatibility and packaging problems.

Both evaluations required substantial configuration and troubleshooting before any functionality relevant to the prototype could be implemented. Moreover, using either engine introduces an additional abstraction layer between the application and the platform’s native spatial framework. In return, this abstraction enables a largely device-independent and cross-platform implementation: depending on the target platform, the engines access ARKit on Apple devices or ARCore on Android devices.

This trade-off raised the question of how important cross-platform compatibility was for the initial EdukARt prototype. A cross-platform implementation would provide a stronger foundation for continued development and make the application accessible to a broader range of users. However, it would also increase the initial development effort.

## Native iOS Development

Given the intended use of an iPhone and the game-engine difficulties described in [[}BA3 - Mobile Mixed Reality Technologies#Game Engines for Mixed-Reality Applications|Game Engines for Mixed-Reality Applications]], native iOS development without a game engine was considered as an alternative.

Previous work in university and robotics projects had repeatedly involved compatibility and configuration difficulties with ROS, virtual machines, and Gazebo across several MacBook generations. Development in these projects are primarily based on Linux or Windows, while Macs are rarely used. Since macOS was already central to the established workflow in graphics and media production, these experiences motivated a personal interest in exploring whether Apple's native tools could also provide a practical and more integrated workflow for developing a robotics-related MR application.

However, limiting the application to iOS would exclude Android users and considerably reduce its potential audience. As an indication of the global platform distribution, iOS accounted for approximately 31% of the worldwide mobile web usage measured by Statcounter in September 2026 [@statcounterMobileOSWorldwide202609]. A developer-oriented comparison presents ARCore as the preferable option for broader global reach, while favoring ARKit for more consistent AR performance within Apple's hardware ecosystem [@atnoARCoreVsARKit2026]. This suggests a trade-off between potential audience size and the consistency of the targeted hardware and software environment.

An initial technical argument in favor of focusing on Apple devices was the LiDAR sensor integrated into the available iPhone 13 Pro, as this technology is used in robotics to measure distances and support mapping and localization, as discussed in [[}BA2 - Robotics Foundations and Simulation#Requirements of Industrial and Mobile Robotic Systems|Requirements of Industrial and Mobile Robotic Systems]]. The smartphone's integrated sensor therefore appeared promising for capturing the spatial game environment. If the game depended on this hardware, restricting the implementation to LiDAR-equipped iPhones could appear technically justified. However, this would further reduce its potential audience by excluding other iPhone users as well.

Before accepting these restrictions, it was necessary to examine whether the required spatial information could also be obtained without dedicated LiDAR hardware and whether its advantages justified the platform choice. The following section therefore compares Apple's ARKit with Google's ARCore, focusing on spatial tracking, depth sensing, and alternatives to LiDAR, while considering the additional development effort that supporting both platforms would involve.

### Mobile Depth Sensing: LiDAR and ARCore

On the iPhone 13 Pro, ARKit can combine the measurements of the LiDAR sensor with camera and motion data. The resulting depth information can be used to estimate physical surfaces and reconstruct the surrounding environment as a polygonal mesh. This supports the spatial placement and occlusion of virtual content as well as interactions between virtual objects and the reconstructed physical environment [@appleARKitSceneReconstruction].

Android devices can provide comparable information through the ARCore Depth API, which primarily estimates depth by comparing camera images captured from different positions. Its results therefore generally improve as the device is moved through the environment. If a device additionally provides a hardware depth sensor, such as a Time-of-Flight sensor, ARCore can combine its measurements with the camera-based depth estimate [@googleARCoreDepth]. Table @tbl:mobile_depth_comparison provides a direct comparison of these two approaches to depth sensing.

| Criterion | iPhone | Android |
|----------------------|---------------------------------------|---------------------------------------|
| Primary depth source | Integrated LiDAR scanner | Depth estimation from camera images and device movement |
| Additional hardware | Defined hardware sensor on supported iPhone Pro models | No dedicated depth sensor required; some devices additionally provide a ToF sensor |
| Dependence on movement | LiDAR measurements are not primarily dependent on movement of the device | Depth estimation generally improves as the device is moved through the environment |
| Environmental representation | ARKit can generate a polygonal mesh of the physical environment | ARCore provides depth images describing the estimated distance of visible surfaces |
| Device consistency | Known sensor configuration on the available test device | Available depth functions and hardware support vary between devices |

: Depth sensing on LiDAR-equipped iPhones [@appleARKitSceneReconstruction] and Android devices[@googleARCoreDepth]. {#tbl:mobile_depth_comparison}

The movement required by camera-based depth estimation does not conflict with EdukARt, since physical movement is already intended to be part of the game.
ARCore provides an alternative approach to depth sensing, and a future version of EdukARt could support both iOS and Android. However, supporting the wider range of hardware configurations found across Android devices would increase the development and validation effort. Differences in cameras, motion sensors, processing capabilities, and optional depth sensors would require additional capability checks, adaptations, and testing on multiple devices. For the initial prototype, development could instead focus on the known configuration of the available iPhone 13 Pro.

Restricting the application to iOS nevertheless reduces its potential audience, as indicated by the platform distribution discussed above. For the initial development and testing context, this limitation was considered manageable: Apple devices were common in the immediate university and media-production environment, and the first tests were planned to take place on the available device within the development environment. In potential school-based applications, iPhones already owned by participants could also be shared for successive game sessions, so each participant would not necessarily need a compatible device.

Native iOS development was therefore selected for this prototype. The decision combined the personal interest in Apple's native development environment with the practical aim of demonstrating the game's technical feasibility within a manageable implementation and testing scope. Following this decision, ARKit and RealityKit were used to process the iPhone's spatial information and manage the virtual game content. Their respective responsibilities are introduced in the following section.

### ARKit and RealityKit

ARKit and RealityKit provide different but complementary parts of Apple's MR development environment. ARKit processes camera and motion-sensor data to estimate the position and orientation of the iPhone within its surroundings. It establishes the world coordinate system, manages spatial anchors, detects surfaces, and provides access to camera and depth information.[@appleARKitSceneReconstruction].

RealityKit uses this spatial information to manage the virtual content of the application. Three-dimensional models are represented as entities that can be positioned relative to anchors in the physical environment. RealityKit additionally provides functionality for rendering, animation, collision detection, and physics-based interaction [@appleRealityKit].

In simplified terms, ARKit determines where the device is and what exists in its physical surroundings, while RealityKit determines which virtual objects are displayed there and how they behave. Native development provides direct access to both frameworks without requiring the intermediate abstraction layer of a game engine.

Together, ARKit and RealityKit provide the tracking, environmental understanding, rendering, and interaction capabilities required by the mobile application. However, these technologies represent only the virtual side of the prototype. The concept also requires a physical robot whose movement can become part of the shared game environment.
