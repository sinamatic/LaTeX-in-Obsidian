# Development Process and Technical Environment

This section introduces the development environment, the hardware and software used, and the technical configuration of the robot. It also describes the transition from the exploratory first prototype to the codebase used for the final prototype.

## Development Environment and Software Versions

Developing EdukARt involved implementing and testing the mobile application, integrating it with the physical robot, creating the visual game elements, and documenting the development process. Development and testing were carried out within Apple's native development environment using the hardware and software summarized in Table @tbl:development-environment. Eduard's own computing and software environment is described separately in the following section.

| Area of Use | Tool or Device | Version or Specification |
|--------------------------|-------------------------|-------------------------------------------------|
| Development system | MacBook Pro with Apple M4 Max | macOS Tahoe 26.4.1, 64 GB RAM |
| Mobile test device | iPhone 13 Pro | iOS 26.6.1 |
| Application development | Xcode | Version 26.6 |
| AI-assisted development | ChatGPT Pro, GPT-5.6 Sol | Reasoning effort: medium |
| Images | Adobe Photoshop | Version 27.8.0 |
| Vector graphics | Adobe Illustrator | Version 30.6 |
| AR preparation | Reality Composer Pro | Version 2.0 (494.100.6) |
| 3D modeling | Blender | Version 5.0.1 |
| CAD modeling | Autodesk Fusion 360 | Version 2705.1.15, ARM64 (native) |
| Notes for documentation | Obsidian | Version 1.13.7 |
| LaTeX{} documentation | Visual Studio Code | Version 1.139.1 |

: Development, documentation, and design tools used for the prototype {#tbl:development-environment}

Adobe Photoshop and Illustrator supported the creation of graphics, icons, and figures. Autodesk Fusion 360, Blender, and Reality Composer Pro were used to create, adapt, and prepare 3D assets for the application, as described in [[}BA - Main#Virtual Game Elements: Creation and Interaction|Virtual Game Elements: Creation and Interaction]].

Development notes recorded in Obsidian supported writing the thesis in Visual Studio Code using LaTeX{}. DeepL assisted with translation, while DeepL Write and ChatGPT supported linguistic revision of existing drafts. All suggestions were reviewed and adapted, with responsibility for the final wording and accuracy remaining with the author.

## Technical Environment of Eduard

The prototype was developed using Eduard_Blue3, equipped with a Siemens SIMATIC IOT2000 running Debian, while its ROS2-based control software operates within an Ubuntu Docker container. The installed software, running containers, and interfaces were examined to determine the robot's configuration and behavior.

The software information was retrieved directly from Eduard using the terminal command in Listing @lst:eduard-environment-check. Table @tbl:robot-environment summarizes the relevant hardware, software, and communication parameters of this robot, whose configuration may differ from other Eduard installations or the publicly available GitHub documentation.

```bash
ssh root@192.168.0.100 'bash -s' <<'CHECK'
cat /etc/os-release
uname -r
docker version
docker compose version
docker ps -a --format 'table {{.Names}}\t{{.Image}}'
docker exec eduard-robot-control-iotbot-0.5.0 \
    bash -c 'cat /etc/os-release
python3 --version
ls /opt/ros
pwd'
CHECK
```

: Inspection of Eduard's software environment {#lst:eduard-environment-check}

| Component | Specification |
|----------------------------------|------------------------------------------------------------------|
| Onboard computer | Siemens SIMATIC IOT2000 |
| Host operating system | Debian GNU/Linux 11 (Bullseye) |
| Linux kernel | Version 5.10.64 |
| Containerization | Docker 27.2.1 and Docker Compose 2.29.2 |
| Robot-control Docker image | `eduartrobotik/eduart-robot-control:0.5.0` |
| Robot-control container OS | Ubuntu 24.04.1 LTS |
| Robotics framework | ROS2 Jazzy |
| Python version | Python 3.12.3 |
| ROS workspace | `/home/user/ros` |
| Robot ROS namespace | `/eduard/blue3` |
| Robot WiFi network | `Eduard_Blue3` |
| Robot IP address | `192.168.0.100` |
| [[}BA - Glossary#UDP\|UDP]] port | `50505` |

: Technical environment of the EduArt robot used for the prototype {#tbl:robot-environment}

## AI-Assisted Development Process

Following the initial technology evaluation, a first prototype was developed with AI assistance in Xcode to explore the suitability of native iOS development. Returning to a game engine for a cross-platform implementation remained an option if the native approach proved unsuitable. Codex supported experiments with ARKit and RealityKit, initially using a joystick-controlled virtual robot. The resulting functionality soon provided a practical basis for the game, supporting the decision to continue with native iOS development. However, as the physical Eduard and further features were integrated, insufficient control over generated changes led to duplicated functionality, unintended effects on existing components, and an increasingly difficult-to-maintain codebase. Once the physical robot successfully reacted to a virtual game element, development restarted with a more structured implementation. The exploratory prototype is not documented separately – its relevant concepts and functions are addressed in the implementation described below.

The second prototype started from a new codebase managed with Git. Useful functions from the first prototype were reviewed and reintroduced step by step, with clear responsibilities for user-interface code, robot control, communication, and spatial tracking. Shared control logic was separated from functions specific to the physical or virtual robot. Selected virtual-robot functions were retained for testing and comparison, while development focused on the physical robot. ChatGPT supported the discussion of implementation approaches and generated Swift code proposals, which were manually reviewed, integrated, and tested. Particular attention was paid to avoiding duplicated functionality and unnecessary complexity. Git commits preserved functional intermediate states and made changes traceable through comparisons between versions. Xcode's integrated AI tools continued to support user-interface development, followed by testing and refinement on the target iPhone.
