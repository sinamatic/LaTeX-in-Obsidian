# Mixed Reality in Games and Entertainment

MR in games and entertainment follows different requirements from its use in robotics. Instead of reproducing reality as accurately as possible, it primarily aims to create an engaging experience by extending or deliberately changing the physical world. This is why players encounter virtual Pokémon in parks rather than ordinary squirrels.

Niantic's Pokémon GO extends real locations with virtual content and was developed in Unity. Players move between locations in the physical world and encounter Pokémon along the way. In the game's camera view, these virtual characters can be placed within the player's surroundings and viewed from different positions.[@pokemonGoARMode; @pokemonGoUnityARKit]

A less location-dependent example is The Machines by Directive Games. The game places a virtual battlefield on a physical surface. Players view it through a mobile device and move around the surface to observe the battlefield from different perspectives. Their physical viewing position thereby becomes part of the game strategy.[@theMachinesAppStore]

The Game AR Robot by PlaySlide combines parts of both concepts by placing virtual fighting robots within the player's physical surroundings. Players can train and customize their robot before competing against other robots locally or online.[@arRobotReview]

In these examples, however, the physical environment primarily provides a spatial setting for the virtual content. Apart from moving through the environment or selecting a surface on which the content is placed, the physical surroundings have little influence on the game state.

Mario Kart Live: Home Circuit by Nintendo, extends this concept by making the physical environment part of the interaction instead of using it as a setting for virtual content. Players construct a course using physical gates and drive a camera-equipped kart through the real environment. The camera transmits a live image to the Nintendo Switch, where virtual opponents, items, and track elements are added. Events within the game also affect the physical kart: it accelerates when receiving a boost and stops temporarily when hit by an item.[@marioKartLiveNintendo]

BattleKart brings this principle to a larger and more equipment-intensive setting. Players sit in real electric karts and drive through a darkened hall in which tracks and game elements are projected onto the floor using multiple projectors. Sensors and electronic components installed throughout the hall and in the karts track the vehicles and allow players to collect virtual items and interact with other karts and projected game elements.[@battleKart]

Mario Kart Live and BattleKart go beyond placing virtual content within a physical setting. In both games, a real vehicle becomes part of the game state and reacts to virtual events. However, this interaction relies on hardware and environments designed specifically for the respective game. The following section reviews existing mixed-reality games and interaction frameworks involving physical robots.
