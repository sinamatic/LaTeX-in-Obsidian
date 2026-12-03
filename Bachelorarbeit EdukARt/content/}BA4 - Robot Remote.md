# Robot Remote: Connecting and Controlling Eduard

The `Robot Remote` menu provides access to Eduard's movement and lighting controls independently of a race. Its interface is implemented in `RobotRemoteView.swift`, which combines connection and activation controls, joystick input, and lighting controls as described in the following sections.

## Communication: Establishing a Connection to the Physical Robot

To control Eduard, the iPhone must be connected to the robot and the motors must be enabled through the application. These two steps are distinguished in the `Settings` panel within `Robot Remote`, which provides separate controls for checking the connection and enabling or disabling the motors.

To establish this connection, both Bluetooth and Wi-Fi were considered as communication channels between the iPhone and Eduard. Bluetooth was initially preferred because Eduard's Wi-Fi network does not provide Internet access, causing iOS to display warnings and suggest switching to mobile data during testing. During development, Internet access was also needed to verify the developer certificate after deployment from Xcode. This required repeatedly disconnecting from Eduard's network, deploying and verifying the application, and reconnecting for testing. Since Eduard already supports a Bluetooth-connected PS4 controller, the initial idea was to reproduce this control approach within the application. However, research into custom Bluetooth communication on iOS indicated greater implementation effort than a network-based solution.

Wi-Fi was therefore selected, using Eduard's existing network, which the iPhone can join through the iOS Wi-Fi settings. EduArt's browser-based Virtual Joy interface already demonstrates robot control over this network.

The three states shown in Figs. @fig:iphone-3-1–@fig:robot-remote-enabled illustrate the connection and activation sequence. A red `WiFi` control indicates that Eduard is not connected, while the yellow `Enable` control indicates that the motors have not been enabled through the application. Once Eduard is connected, the `WiFi` control turns green. Enabling the motors also turns the activation control green and changes its label to `Disable`, allowing the user to disable the motors again. The control overlay in the upper-right corner of most screens, implemented in *RobotControlOverlay.swift*, displays the same status information and allows users to enable or disable the motors when the iPhone is connected to Eduard's Wi-Fi network.

| ![[iphone-3-1.png]] | ![[iphone-3-2.png]] | ![[iphone-3-3.png]] |
| ------------------- | ------------------- | ------------------- |
| Not Connected       | Not Enabled         | Enabled + Connected |


As described in [[}BA - Main#Background and Related Work|Background and Related Work]], ROS is widely used in robotics. The communication approach builds on Eduard's existing ROS2 interfaces introduced in [[}BA - Main#Technical Foundations and Technology Selection|Technical Foundations and Technology Selection]]. The task was therefore to connect the native iOS application to these interfaces while keeping the existing robot-control software unchanged. ROS2 remained on the robot, avoiding an additional installation on the development computer, while game-specific behavior was implemented within the application.

Given the previously encountered compatibility and configuration difficulties with ROS on macOS described in [[}BA3 - Mobile Mixed Reality Technologies#Native iOS Development|Native iOS Development]], an initial approach was to connect the application to Eduard through a Python receiver running on the robot, avoiding a native ROS2 installation on the MacBook.
Initially, it translated fixed application commands, such as driving or enabling the motors, into predefined ROS2 messages and service calls. However, each additional function required changes to the script and renewed deployment on the robot. It was therefore redesigned as a generic UDP-to-ROS2 bridge: the application specifies the topic or service, its message type, and the required data, while the receiver forwards the corresponding message or request to ROS2. Exposing these parameters through the application's settings could later allow users to configure other ROS2-based robots without modifying the bridge.

On the application side, this communication is implemented in *Eduard.swift*. It translates requests such as activating the robot, driving, or changing its lighting into the ROS2 operations used by Eduard. These operations are transmitted as [[}BA - Glossary#JSON|JSON]] messages over [[}BA - Glossary#UDP|UDP]] to `192.168.0.100` on port `50505`.

Installing and testing the receiver required access to Eduard's onboard computer. After connecting the development computer to the robot's Wi-Fi network, an SSH connection can be established using the following command.

```bash
ssh root@192.168.0.100
```

On the Eduard used for this prototype, ROS2 runs inside a Docker container. This is important when accessing the robot through SSH: ROS2 commands are not available in the host shell and must instead be executed within the container. The following command opens an interactive shell in one of Eduard's existing ROS2 containers:

```bash
docker exec -it eduard-iotbot-1.0.2 bash
```

The receiver also required access to the container's ROS2 environment. Initially, the Python script was stored on the robot's host system and copied into the existing robot-control container, where it was started manually. This manual procedure was cumbersome and had to be repeated after robot restarts, as the copied script was no longer available inside the container.

An initial workaround used a shell script and a systemd service to copy the receiver into the robot-control container and start it automatically. However, since Eduard already had other containers that started automatically, including Node-RED, their startup configuration was examined to apply the same approach to the receiver.

Based on these findings, the receiver was integrated into a separate Docker Compose container with access to the Python script stored permanently on the robot. Its startup command loaded the required ROS2 environment and launched the receiver, while `restart: always` ensured automatic startup when Docker restarted.

The configuration and receiver script were stored under `/home/user/edukart_ros2_bridge/docker/iot2050`. The file `docker-compose.yaml` defined the bridge service as `edukart-ros2-receiver`. After this initial configuration, the container was created and started using the following commands:

```bash
cd /home/user/edukart_ros2_bridge/docker/iot2050
docker compose up -d
```

The bridge supports both publishing ROS2 messages and calling ROS2 services. In each case, the application specifies the interface name, its type, and the required data. Robot activation provides an example of a service call: selecting `Enable` causes the application to send a request to Eduard's `set_mode` service of type `edu_robot/srv/SetMode`. The JSON command in Listing @lst:remote-control-activation activates remote control with Mecanum kinematics.

```json
{
  "kind": "service",
  "service": "set_mode",
  "serviceType": "edu_robot/srv/SetMode",
  "request": {
    "mode": {
      "mode": 2.0,
      "drive_kinematic": 2.0,
      "feature_mode": 0.0
    },
    "disable_feature": 0.0
  }
}
```

: JSON command for activating remote control with Mecanum kinematics {#lst:remote-control-activation}

The receiver creates the specified service request, fills its fields with the supplied values, and calls the service within the configured robot namespace, `/eduard/blue3`. Here, `mode = 2.0` selects remote control and `drive_kinematic = 2.0` selects Mecanum kinematics. Selecting `Disable` uses the same request structure with `mode = 0.0` and `disable_feature = 1.0`. Movement commands use topic messages instead and are explained in the following section on robot movement.

The application accesses these robot-specific communication functions through *RobotController.swift*, which coordinates robot control across the application. It forwards control requests to *Eduard.swift* and maintains the connection and activation state displayed in the interface. To monitor the connection independently of command transmission, it also requests reachability checks through *Eduard.swift*, which uses the Pingx library. This helped distinguish interruptions of the network connection from problems with the robot's control functions.

Command transmission through the UDP bridge is unidirectional, which means that no status updates, service results, or error messages are sent back to the application. For the prototype, however, feedback about the robot's behavior was provided visually through Eduard's integrated lights during testing and operation instead of implementing an additional return channel. More detailed feedback within the application remains a possible extension for future versions. Table @tbl:robot-communication-components summarizes the responsibilities of the components involved.

| Component | Responsibility |
|----------------------------------|------------------------------------------------------------------|
| RobotController.swift | Coordinates robot control and maintains the connection and activation state used throughout the application. |
| Eduard.swift | Provides the interface to the physical Eduard and translates application requests into commands understood by the robot. |
| edukart_ros2_receiver.py | Runs on the robot and passes commands received from the application to the robot's ROS2 system. |

: Software components for robot communication and connection control {#tbl:robot-communication-components}

## Drive Modes: Controlling Eduard's Movement

The `Drive` panel within `Robot Remote` provides the joystick controls. During development, different control types, including joysticks and buttons, were explored in various arrangements and sizes. Informal testing and feedback from testers led to the joystick layout used in the current prototype. This layout assumes right-handed use. An option to exchange the positions of the controls could be evaluated in future versions to adapt the layout for left-handed users.

| ![[DriveModes_Doku.png\|35%]] | 60% |
|---|---|
| Joystick layout and wheel directions for Mecanum movement | The resulting layout uses a larger joystick on the right for forward, backward, lateral, and diagonal movement, and a smaller joystick on the left for rotation. The interface is visible in Figs. @fig:iphone-3-1–@fig:robot-remote-enabled. Figure @fig:drivemodes-doku shows the corresponding wheel directions for Eduard's Mecanum kinematics. The surrounding robot illustrations use arrows in place of the wheels to indicate their direction of rotation for each movement. For forward movement, shown above the larger joystick, all four arrows point forward. Lateral and diagonal movement require different combinations of wheel directions, while the illustration beside the smaller control shows the opposing wheel directions used to rotate the robot. |

The joystick controls are implemented in *JoystickView.swift*, using the SwiftUIJoystick library [@ellisSwiftUIJoystick] as a basis and adapting its input handling to EdukARt's movement and rotation controls. Finger movement determines the joystick input within a limited range, and releasing the control returns it to its neutral position with zero input. The same view is reused during gameplay, where active item and obstacle effects can modify how joystick input affects the robot's movement.

*RobotController.swift* uses separate control modes to determine whether joystick input controls the physical Eduard, its virtual representation, or both. If the physical robot is not connected or enabled, movement commands are routed to *EduardSimulation.swift*. Otherwise, the configured mode determines how commands are handled: the default real mode forwards them through *Eduard.swift* exclusively to the physical robot, while simulation mode controls only the virtual representation.

To allow the robots to be controlled and tested independently or together without disconnecting Eduard or interrupting its visual detection, the implementation also includes synchronization options. Synchronized mode sends movement commands to the physical robot and animates the virtual model's wheels. Live Sync can additionally align the virtual model with the localized position and orientation of the physical robot.

To send the joystick commands to the physical robot, *Eduard.swift* maps the shared drive command to a `geometry_msgs/msg/Twist` message. Forward and lateral movement are represented by `linear.x` and `linear.y`, while rotation uses `angular.z`. The JSON message in Listing @lst:forward-movement-command instructs the bridge to publish a command for forward movement to `/eduard/blue3/cmd_vel`.

```json
{
  "kind": "publish",
  "topic": "cmd_vel",
  "messageType": "geometry_msgs/msg/Twist",
  "message": {
    "linear": {
      "x": 0.1,
      "y": 0.0,
      "z": 0.0
    },
    "angular": {
      "x": 0.0,
      "y": 0.0,
      "z": 0.0
    }
   }
}
```

: JSON command for forward movement {#lst:forward-movement-command}

During development, the physical robot was observed to become disabled when command transmission stopped.  Its documentation describes a timeout of 200 ms without a new command and demonstrates repeated transmission at 10 Hz, including zero-velocity commands when the robot should remain stationary.[^1]

To maintain continuous transmission, *RobotController.swift* starts a command loop after enabling the robot with an interval of 0.05 seconds keeping the robot stationary and enabled. Input changes are also processed immediately. Table @tbl:robot-drive-components summarizes the components used for this shared control structure.

| Component | Responsibility |
|----------------------------------|------------------------------------------------------------------|
| JoystickView.swift | Provides the movement and rotation controls, drag handling, and return to the neutral position. |
| JoystickMonitor (SwiftUIJoystick) | Stores joystick positions and makes input changes available to the application. |
| RobotTypes.swift | Defines shared drive commands, control and drive modes, and robot poses. |
| RobotController.swift | Interprets joystick input and directs the resulting movement commands to the physical robot, the virtual robot, or both. |
| Eduard.swift | Sends movement commands to the physical Eduard through its ROS2 interface. |
| EduardSimulation.swift | Applies movement commands to the virtual Eduard and animates its wheels. |

: Software components for controlling the physical and virtual robot {#tbl:robot-drive-components}

## Lights: Configuring the Robot's Visual Feedback

The `Lights` panel within `Robot Remote` allows Eduard's lighting functions to be tested. Eduard has four integrated lighting modules, with two positioned at the front and two at the rear. These already indicate robot states during normal operation. EdukARt extends their use to provide physical feedback about interactions with virtual game elements. During development, visible changes to the lights also helped verify that commands were received and applied by the robot.

| ![[iphone-5-3.png\|23%]] | 72% |
|---|---|
| Light control | Figure @fig:iphone-5-3 shows the lighting controls in `Robot Remote`, implemented in *RobotRemoteView.swift*. `Car Mode` sets white lights at the front and red lights at the rear, resembling a car's lighting. `All Lights` provides blinking and running-light patterns for all four modules using a selected color. Its `Rainbow Running` option creates automatic color changes by repeatedly sending new RGB values to Eduard's existing running-light. `Blinker` activates the left or right lighting group using a separately selected signal color. Table @tbl:light-mode-mapping summarizes the mapping between the application controls and Eduard's ROS2 lighting modes.<br><br>The expandable `Camera` panel, also shown in Fig. @fig:iphone-5-3, displays the iPhone's live camera image through *CameraPreviewView.swift*. This allows the controls and the robot's response to be captured together in a screen recording. |

| EdukARt UI | ROS2 mode | Target group | Lighting behavior |
|--------------------|------------------|------------------|--------------------------------------------|
| Enabled Light | DIM (1) | `all` | Predefined white front lights and red rear lights. |
| Pulsation | PULSATION (3) | `all` | Predefined pulsating lighting pattern. |
| Slow Blinking | FLASH (2) | `all` | Slow blinking using the selected all-lights color. |
| Fast Blinking | ROTATION (4) | `all` | Fast blinking using the selected all-lights color. |
| Running Light | RUNNING (5) | `all` | Running-light pattern using the selected all-lights color. |
| Rainbow Running | RUNNING (5) | `all` | Running-light pattern with RGB values continuously changed by the application. |
| Left / Right | FLASH (2) | `left_side`<br> `right_side` | Blinking on the selected side using the separately selected signal color. |

: Mapping of EdukARt's lighting controls to Eduard {#tbl:light-mode-mapping .upright}

The ROS2 mode `ROTATION (4)` is labelled `Fast Blinking` in EdukARt to describe the lighting behavior observed on the tested robot.
The selected lighting mode is passed to *RobotController.swift*, while *Eduard.swift* translates it into the corresponding robot-specific lighting command. The command is transmitted through the UDP-to-ROS2 bridge described previously and published to `/eduard/blue3/set_lighting_color` using the message type `edu_robot/msg/SetLightingColor`. Each message specifies RGB values, a lighting mode, and the target group. The groups `all`, `left_side`, and `right_side` address either all four modules or the two modules on one side of the robot.

The same lighting functions are reused during gameplay. RobotController determines when an interaction should trigger visual feedback and requests the corresponding color and pattern from Eduard. Temporary effects can restore the previous lighting state after they end. This separates the purpose and timing of a game effect from the robot-specific command required to display it and avoids implementing a separate communication path for each item or obstacle. The individual lighting effects are described together with the corresponding game elements. Table @tbl:robot-light-components summarizes the responsibilities of the main lighting-control components.

| Component | Responsibility |
|----------------------------------|------------------------------------------------------------------|
| RobotController.swift | Forwards lighting-mode selections and coordinates visual feedback for game events, including temporary effects and restoration of previous lighting states. |
| Eduard.swift | Stores selected colors, maps lighting requests to Eduard and generates the rainbow effect. |

: Software components responsible for lighting control and visual game feedback {#tbl:robot-light-components}


[^1]: [EduArt Robotik: edu_simulation documentation, After the launch](https://github.com/EduArt-Robotik/edu_simulation\#after-the-launch)
