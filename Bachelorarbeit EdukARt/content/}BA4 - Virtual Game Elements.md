# Virtual Game Elements: Creation and Interaction

The selected game elements connect virtual events with robot behavior through collection and transport tasks, temporary changes to the controls, and obstacles that restrict movement. The elements were developed as examples of possible interactions, with gameplay balance left for further development.

The prototype includes four placeable item types, four obstacles, and coins. In general, items disappear after being used or activated, while obstacles remain active in the game environment throughout the race. All of them trigger lighting feedback on the robot and haptic feedback on the iPhone, as described in the following sections.

## Creation and Preparation of 3D Assets

The creation of the game assets followed an iterative workflow. For the coin and itembox, two-dimensional designs were prepared in Adobe Illustrator and exported as DXF files. These designs were imported into Autodesk Fusion, where the shapes were extruded and their edges rounded. Parts requiring different colors or materials were kept as separate bodies so that they could be edited independently during subsequent preparation.

The models were exported as OBJ files and imported into Blender for material assignment and geometry optimization. Figures @fig:itembox-fusion, @fig:itembox-blender, and @fig:itembox-realitycomposer illustrate the preparation of the itembox across the three applications.

| ![[itembox_fusion.png\|30%]] | ![[itembox_blender.png\|30%]] | ![[itembox_realityComposer.png\|30%]] |
|---|---|---|
| Itembox in Autodesk Fusion | Itembox in Blender | Itembox in Reality Composer Pro |

Other elements were adapted from existing models. The tree, stone, egg, oil, and water lily assets were obtained through Envato [@envatoEdukart3DModels], while the egg cup and poop models were obtained from MakerWorld [@makerworldEggCupFriedrich; @makerworldMiniPoop].

Initial versions contained more geometry and texture data than were needed for their representation in the mobile application. The models were therefore modified and optimized in Blender according to their individual structure and the requirements of the application. Different approaches were tested, including the Decimate modifier, merging components, removing duplicate geometry, and adjusting materials and textures. The aim was to retain recognizable shapes while reducing the amount of data loaded and rendered by the application.

Some materials created in Blender did not appear as expected in the application. Reality Composer Pro was therefore used to adjust their appearance and prepare the final assets.
This also allowed simpler material configurations to replace parts of the original texture setup. The final models were included in EdukARt as USDZ files.

Table @tbl:asset-file-sizes shows the reductions achieved for selected assets during a documented optimization step. The same general workflow was also applied to the virtual Eduard model, whose detailed CAD geometry included many components unnecessary for its on-screen representation.

| Asset | Before | After |
|----------------------------------|---------------------------------|---------------------------------|
| Coin | 1.51 MB | 72.1 kB |
| Egg | 6.27 MB | 34.1 kB |
| Itembox | 1.80 MB | 301.6 kB |
| Oil | 2.40 MB | 194.3 kB |
| Tree | 11.74 MB | 254.2 kB |
| Water | 8.86 MB | 221.3 kB |

: File sizes of selected USDZ assets before and after optimization {#tbl:asset-file-sizes}

## Spatial Representation and Interaction

*CameraARView.swift* loads the corresponding models and places them relative to the shared map reference. Their two-dimensional map positions become horizontal positions within the AR scene, while height offsets and animations determine their visual presentation. The same placement data are used for both views, with three-dimensional models in the AR environment and simplified icons on the minimap. Changes during gameplay, such as collecting an item or revealing a hidden obstacle, update the AR representation, while the minimap retains the original object arrangement.

Interaction detection uses the shared two-dimensional map coordinates described in Section [[}BA4 - Courses#EdukARt's Coordinate System and 2D Minimap|EdukARt's Coordinate System and 2D Minimap]] instead of collisions between models in the AR scene. *CollissionManager.swift* checks whether the robot overlaps an object's interaction area within this shared coordinate system. An overlap triggers the corresponding interaction, such as removing a collected item from the AR view or applying an effect to the robot.

The implementation distinguishes between entering and leaving an interaction area, preventing a single overlap from continuously generating new entry events. Blocking obstacles additionally restrict movement commands that would lead into their blocking area.

*GameController.swift* maintains the active game elements and processes the resulting events. Depending on the element, this can remove an object, change its state, update the recorded result, or request a temporary movement effect. *GameView.swift* connects these requests to the shared *RobotController.swift*, which coordinates movement and lighting feedback using the robot-control functions described previously. New lighting effects can replace ongoing ones without restoring them afterwards. Haptic feedback on the iPhone also helps players notice interactions. During a race, the robot's speed is normally limited to 80 % of the configured maximum. Items and obstacles can change this limit.

Visual overlap with the physical robot is handled separately through a simplified Eduard model with an occlusion material. This model follows the detected robot pose and hides virtual content behind its geometry. As discussed in [[}BA4 - Courses#Draw Road: Creating the Virtual Race Track|Draw Road: Creating the Virtual Race Track]], delays in its alignment were noticeable during movement.

The responsibilities for representation, interaction detection, game state, and robot feedback are divided between the components listed in Table @tbl:game-element-components.

| Component | Responsibility |
|----------------------------------|------------------------------------------------------------------|
| GameMap.swift | Defines placed-object data and object-specific properties, including models, scales, and interaction radii. |
| CameraARView.swift | Loads, positions, and animates virtual elements and updates their representation when the game state changes. |
| CollissionManager.swift | Detects entry and exit events within two-dimensional interaction areas and checks movement against blocking obstacles. |
| GameController.swift | Maintains the active game state, processes interactions, and coordinates their gameplay effects and haptic feedback. |
| RobotController.swift | Applies movement restrictions, temporary control effects, speed changes, and lighting feedback through the shared robot controls. |
| EduardSimulation.swift | Includes the simplified robot representation and the occlusion component used to hide virtual content behind Eduard. |

: Software components responsible for representing game elements and processing their interactions {#tbl:game-element-components}

## Itembox: From Item Generator to Bonus Item

The itembox was the first item implemented and was originally intended to reveal a random usable item after collection. This would have required collected items to be used in some way, which only seemed meaningful in the intended concept if there were opponents or other players. This functionality was therefore initially set aside. However, as one of only two EduArt-specific items, the itembox was still intended to remain in the game and was given the role of a bonus item that provides a 20 s time bonus. It therefore acts as a counterpart to the coin, which is described in more detail later.

Ultimately, developing the itembox led to the realization that items should be directly visible on the track, making their effects immediately apparent. Driving over an item should feel appealing and trigger an effect that players would want to experience. This led to the development of the poop item described next.

Figure @fig:iphone-item-itembox shows the itembox representation in the game environment together with its main properties (Table @tbl:item-item-box-properties).

| ![[iphone_item_itembox.png\|23%]] | ![[iphone_item_itembox2.png\|23%]] | 50% |
|---|---|---|
| Itembox |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | 12 cm (object radius) |
| Lighting | Duration: 0.8 s<br> Mode: Fast blinking<br> Color: Purple |
| Effect | Collected and removed from the AR view |
| Impact | Time bonus of 20 s per collected itembox |

: Properties of the itembox {#tbl:item-item-box-properties}

## Poop: Triggering a Zigzag Movement

The poop item was the first attempt to introduce a humorous, emoji-inspired game element that players would want to activate. The initial appeal was the idea of having a track filled with wiggling poop emojis in the living room. Its function followed naturally from the imagined consequences of stepping in something similar: slipping, moving awkwardly, and leaving a trail.

When the robot collides with the item, it automatically moves in a zigzag pattern at reduced speed for 5 s. During this effect, the player cannot influence its movement through the joysticks. The disable control described in [[}BA4 - Robot Remote#Communication: Establishing a Connection to the Physical Robot|Communication: Establishing a Connection to the Physical Robot]] remains available if the robot needs to be stopped to prevent a collision. The movement also suggests an attempt to wipe dirt off a shoe, while the virtual brown trail left behind visually contaminates the track. The item disappears from the AR view when triggered.

Figure @fig:iphone-item-shit shows the poop item and its virtual trail in the game environment together with its main properties (Table @tbl:item-poop-properties).

| ![[iphone_item_shit.png\|23%]] | ![[iphone_item_shit2.png\|23%]] | 50% |
|---|---|---|
| Poop item and its virtual trail |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | 12 cm (object radius) |
| Lighting | Duration: 5 s<br> Mode: Fast blinking<br> Color: Orange |
| Effect | Removed from the AR view when triggered |
| Impact | Slow zigzag movement for 5 s; virtual brown trail |

: Properties of the poop item {#tbl:item-poop-properties}

## Egg and Egg Cup: Transporting Virtual Objects
After the poop item introduced a direct effect on robot control, the next idea was to give items a purpose beyond changing movement behavior. Inspired by transport tasks in the RoboCup SML league, objects were to be collected and delivered to a designated location. Eggs and an egg cup were chosen as a playful reference to contemporary humor, with the eggs serving as transport objects and the egg cup as their destination.

The initial idea was to carry up to three eggs simultaneously on the robot's back. However, animating and positioning three separate eggs was considered too complex for the prototype. Instead, the number of carried eggs is unlimited, with a single visible egg moving with the robot to represent the entire collection.

Future versions could develop this approach into a separate task-based mode with manual or autonomous collection and delivery. Towards the end of development, the interaction was given a function within the racing prototype: delivering eggs repairs the simulated damage accumulated through obstacle interactions and restores the robot's normal gameplay speed.

Figure @fig:iphone-item-eier shows the egg and egg cup representations in the game environment together with their main properties (Table @tbl:item-egg-and-egg-cup-properties).

| ![[iphone_item_eier.png\|23%]] | ![[iphone_item_eier2.png\|23%]] | 50% |
|---|---|---|
| Eggs and Egg Cup |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | 10 cm for both objects |
| Lighting | Duration: 0.55 s (Egg), 1.5 s (Egg Cup)<br> Mode: Fast blinking<br> Color: Green |
| Effect | Egg: Collected and transported by Eduard<br> Egg Cup: Receives the carried eggs |
| Impact | Successful egg delivery restores normal gameplay speed to $80\%$; can be repeated |

: Properties of eggs and egg cup {#tbl:item-egg-and-egg-cup-properties}

## Coins: A Visible Guide Along the Track

Together with the itembox, the coin was among the first game elements developed for EdukARt. It was initially intended to be placed manually along the track, with collected coins counted and displayed at the end of the race. However, this did not yet provide a clear reason to collect them. The other items raised a similar question: if players could see which effect awaited them, why would they interact with it instead of driving around it and reach the finish more quickly? Coins were therefore placed automatically along the track to guide players, as originally intended for the centerline described in [[}BA4 - Courses#Draw Road: Creating the Virtual Race Track|Draw Road: Creating the Virtual Race Track]]. Their collection was initially evaluated through a point-based scoring system that also deducted points for collisions with obstacles, but this approach was discarded due to its complexity. For the final prototype, performance was evaluated using the race time instead, with a time penalty added for each uncollected coin to encourage players to follow the track.

Unlike the manually placed items, coins are generated automatically by *GameController.swift*. Their positions are calculated along the processed track, with the first coin placed 50 cm from the start and subsequent coins at 50 cm intervals. The `ARCoinRenderer` contained in *CameraARView.swift* displays them rotating around the vertical axis and moving slightly up and down. When a coin is collected, Eduard provides yellow lighting feedback and the coin disappears from the AR view.

To encourage collection, coins also temporarily increase the gameplay speed multiplier to 90 % for 2 s. Further collection events can extend the boost duration.

Figure @fig:iphone-item-coin shows the coin representation in the game environment together with its main properties (Table @tbl:properties-of-coins).

| ![[iphone_item_coin.png\|23%]] | ![[iphone_item_coin2.png\|23%]] | 50% |
|---|---|---|
| Coin representations during development and gameplay |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | 3.5 cm (object radius) |
| Lighting | Duration: 0.55 s<br> Mode: Fast blinking<br> Color: Yellow |
| Effect | Collected and removed from the AR view |
| Impact | Speed increased to 90 % for 2 s; +5 s for each uncollected coin |

: Properties of coins {#tbl:properties-of-coins}

## Oil: A Persistent Obstacle with a Slipping Effect

Oil was the first obstacle implemented and is represented by a barrel standing in an oil spill. Like the poop item, oil temporarily takes control of the robot's movement. Instead of moving in a zigzag pattern, Eduard rotates on the spot for 5 s, which results in an approximately 180° turn. Unlike poop, the oil obstacle remains in place after the interaction, but a cooldown of 20 s begins when the effect is triggered, preventing immediate repeated activation and giving the player time to move away once control is restored.

Joystick input is disabled during this effect, so the player must wait before regaining control. The barrel also acts as a blocking obstacle: movement commands that would lead into its blocking area are prevented and can cause simulated damage by reducing the normal gameplay speed by ten percentage points, while movement away from it remains possible. A separate 10 s damage cooldown prevents further speed reductions from the same barrel during this interval.

Figure @fig:iphone-item-oil shows the oil obstacle in the game environment together with its main properties (Table @tbl:obstacle-oil-properties).

| ![[iphone_item_oil.png\|23%]] | ![[iphone_item_oil2.png\|23%]] | 50% |
|---|---|---|
| Oil |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | Trigger: 18 cm<br> Blocking: 7 cm |
| Lighting | Duration: 5 s<br> Mode: Slow blinking<br> Color: Light red |
| Effect | Automatic rotation for 5 s |
| Impact | Blocks movement into the barrel; -10 percentage points of speed per collision; 20 s rotation cooldown; 10 s damage cooldown |

: Properties of the oil obstacle {#tbl:obstacle-oil-properties}

## Stone: Blocking Eduard's Path

The stone follows the blocking principle introduced with the oil barrel, but without an additional automatic movement effect. The initial idea was to draw continuous virtual walls on the map, represented in AR by boxes similar to those used in the early road-boundary experiments. However, the robot sometimes became trapped and could no longer move, so individual blocking objects were used instead. Since simple grey cubes appeared visually uninteresting in AR, an adapted Stonehenge model was used for the prototype. Different stone models could be introduced in future versions and combined to form walls or other barriers. Registered blocking collisions reduce the normal gameplay speed by ten percentage points, with a 10 s damage cooldown per stone.

Figure @fig:iphone-item-stone shows the stone obstacle in the game environment together with its main properties (Table @tbl:obstacle-stone-properties).

| ![[iphone_item_stone.png\|23%]] | ![[iphone_item_stone2.png\|23%]] | 50% |
|---|---|---|
| Stone |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | Blocking: 15 cm (object radius) |
| Lighting | Duration: 0.8 s<br> Mode: Slow blinking<br> Color: Dark red |
| Effect | Persistent obstacle; movement into its blocking area is prevented |
| Impact | Normal gameplay speed reduced by ten percentage points per collision; 10 s damage cooldown per stone |

: Properties of the stone obstacle {#tbl:obstacle-stone-properties}

## Tree: An Unexpected Obstacle

While the stone was intended primarily as a visible track boundary, the tree was designed as a less obvious obstacle that surprises the player. It was inspired by *Trees Hate You* by Tykenn, in which trees confront players and interfere with their progress [@treesHateYou].

During course creation, the player places the tree's trigger on the minimap instead of positioning the tree directly. Both the trigger, shown as a green circle, and the tree are aligned with the track's centerline to obstruct the robot's path. When the trigger is activated, the tree quickly grows out of the ground and reduces the robot's normal gameplay speed by ten percentage points if the robot collides with it.

Figure @fig:iphone-item-baum shows the tree trigger and the appearing obstacle in the game environment together with their main properties (Table @tbl:obstacle-tree-properties).

| ![[iphone_item_baum.png\|23%]] | ![[iphone_item_baum2.png\|23%]] | 50% |
|---|---|---|
| Tree trigger and tree |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | Trigger: 18 cm<br> Tree blocking: 10 cm |
| Lighting on appearance | Duration: 3 s<br> Mode: Fast blinking<br> Color: Green |
| Lighting on damage | Duration: 0.8 s<br> Mode: Slow blinking<br> Color: Dark red |
| Effect | Grows out of the ground when triggered |
| Impact | Normal gameplay speed reduced by ten percentage points; 10 s damage cooldown per tree |

: Properties of the tree obstacle {#tbl:obstacle-tree-properties}

## Water: Switching to Swimming Controls

The final obstacle represents a large puddle of water on the track. While the robot remains within the water's interaction area, it responds differently to joystick input. Instead of moving continuously while the joystick is held, Eduard moves approximately 5 cm forward per stroke, while lateral strokes cover considerably less distance. This difference was deliberately retained as a playful analogy to sideways swimming being less efficient than swimming forward. The joystick must return to its neutral position before another movement can be triggered. Repeated joystick movements therefore resemble swimming strokes and require more active input to cross the puddle.

Figure @fig:iphone-item-water shows the water obstacle in the game environment together with its main properties (Table @tbl:obstacle-water-properties).

| ![[iphone_item_water.png\|23%]] | ![[iphone_item_water2.png\|23%]] | 50% |
|---|---|---|
| Water |  |  |

| Property | Specification |
|----------------------------|------------------------------------------------------------------------|
| Interaction radius | Trigger: 40 cm (object radius) |
| Lighting | Duration: While water mode is active<br> Mode: Fast blinking<br> Color: Blue |
| Effect | Short swimming strokes of approximately 5 cm; joystick must return to neutral between strokes |
| Impact | Repeated input required while inside the puddle |

: Properties of the water obstacle {#tbl:obstacle-water-properties}

Attempts were also made to reproduce the described item and obstacle effects for the virtual AR robot. Most effects, including lighting feedback and movements such as rotation, could be implemented with approximately comparable behavior, while adapting the swimming controls used for water remained difficult and requires further refinement.

Overall, the implemented items and obstacles show some of the possibilities for connecting virtual game events with physical robot behavior. With the course and its interactive elements defined, the following section concludes the implementation chapter by describing the gameplay accessed through the `Start Game` menu button and revisiting individual implementation components in the context of a race.
