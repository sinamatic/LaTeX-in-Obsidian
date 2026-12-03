# Introduction and Motivation

Digital devices are part of everyday life, with people from the age of six spending considerable time in front of screens [@kimStudy2024]. Screen time is increasing even among children [@oecdChildrenDigitalAge2025], while physical inactivity among adults is increasing worldwide [@globalPhysicalInactivityStrain2024].

Digital games and apps can, however, encourage movement and social interaction. Pokémon GO requires players to move through the real world, increasing physical activity while also bringing people together at shared locations [@pokemonGoFitnessFitcraft; @pokemonGoPhysicalActivityDGE; @pokemonGoPlayerGatheringYouTube]. Mario Kart emphasizes shared play and is commonly enjoyed as a party game [@marioKartMultiplayerNordbayern], while fitness apps use digital elements to motivate physical activity [@gamificationFitnessAppsGQ]. Although these games can encourage physical activity and social interaction, they lack specific educational content.

The educational potential of games becomes particularly relevant as AI, automation and robotics play an increasingly important role in everyday life. Smart-home devices, for example, are already used in almost every second household [@smartHomeComputerBild]. Despite the growing market for game-based learning [@gameBasedLearningMarketFortuneBusinessInsights], student performance in international comparisons has declined [@pisaGermanyTagesschau], and Germany's education system faces calls for modernization and better integration of digital learning [@germanSchoolSystemWelt].

The idea behind EdukARt is to bring together the aspects outlined above in a mobile [[}BA - Glossary#MR|MR]] racing game that combines physical movement, as in Pokémon GO, with shared and social play, as in Mario Kart. By using a physical robot as an active game element that players can control, EdukARt aims to introduce players to robotics and spark interest that could lead them to join school initiatives such as RobotsUnite [@robotsUnitePrintables], continue in university teams such as autonOhm [@autonOhmTeam], and eventually work in robotics or establish a company such as EduArt Robotik [@eduArtRobotikWebsite].

RobotsUnite provided a particular source of inspiration by bringing teams with different robots together in shared challenges. Within this initiative, groups of students work with motivated teachers outside regular school hours to build, program, and test robots before competing against one another [@robotsUnitePrintables]. Similar to Mario Kart, their robots must overcome obstacles and complete different tasks [@robotsUnitePrintables], such as reaching and bursting balloons placed in difficult-to-access locations [@robotsUniteFrancor2023].

EdukARt aims to give existing robots an additional playful use by making them active game elements, particularly those already built or operated by school teams, university teams, and robotics companies for competitions, leagues, or applications such as RoboCup [@roboCupFederation; @roboCup2026Seoul; @rmrcRoboCupGermany]. The game could allow teams to compete against other robots at robotics events, engage visitors at trade fairs, or simply play together in a schoolyard.

This thesis investigates how an existing mobile robot can be integrated into such a game without extensive modifications to its hardware or existing control software. The resulting prototype is used to explore the technical implementation and its practical limitations. Whether EdukARt can motivate people in the long term to be more physically active, develop robotics skills, or interact more socially lies beyond the scope of this first proof of concept and requires further investigation.

The next chapter, [[}BA - Main#Background and Related Work|Background and Related Work]], introduces relevant robotics foundations, [[}BA - Glossary#MR|MR]] applications in robotics and entertainment, and existing games involving physical robots. Based on these foundations, [[}BA - Main#Technical Foundations and Technology Selection]], [[}BA - Main#Technical Foundations and Technology Selection|Technical Foundations and Technology Selection]], explains the selection of the development technologies and robot platform. [[}BA - Main#Design and Implementation of EdukARt]], [[}BA - Main#Design and Implementation of EdukARt|Design and Implementation of EdukARt]], presents the game concept, development process, and implementation of EdukARt.

It should be noted that large parts of the prototype's underlying software were developed using AI-assisted tools, which is discussed in more detail in [[}BA - Main#Design and Implementation of EdukARt]]. [[}BA - Main#Results and Discussion]], [[}BA - Main#Results and Discussion|Results and Discussion]], discusses the developed integration approach in relation to the research question, drawing on testing observations and user feedback to identify its practical limitations. [[}BA - Main#Conclusion]], [[}BA - Main#Conclusion|Conclusion]], summarizes the findings and contribution of the thesis, while [[}BA - Main#Future Work]], [[}BA - Main#Future Work|Future Work]], outlines further development and research opportunities.

%% Entwürfe aus 1_intro.tex (\begin{comment}), erscheinen nicht im PDF:

\begin{comment}
    
 could therefore bring these different aspects together.

This is the basic idea behind EdukARt: a \gls{mr} game in which movement within the real world remains part of the experience. Players control a vehicle along a track, overcome obstacles, collect items and compete against one another. The game is intended to be playable during a lunch break at work, in a schoolyard or at a trade fair: in principle, wherever sufficient space is available.

But where does the learning effect come from? 

The general idea behind EdukARt is therefore not only to develop an \gls{mr} game, but also to motivate people to build, improve, and modify their own fleet of robots for it, rather than developing a vehicle specifically for the game. Ideally, this can be done collaboratively in groups, with or without a teacher, thereby also supporting social interaction. Robots Unite has already demonstrated that a robotics project can motivate and inspire groups of students to work together outside regular school hours and even during their holidays \cite{robotsUniteLoeheschule2024}.

EdukARt is intended to build on this enthusiasm and motivation, not only among Robots Unite participants but among anyone who already owns a robot. This includes school students, hobbyists and developers, as well as RoboCup student teams and companies such as EduArt that may want to demonstrate their robots through an accessible and playful application. Like Mario Kart and Pokémon GO, EdukARt is intended to be accessible to different age groups and types of users.

The educational value of EdukARt therefore does not primarily arise from the content of the game itself. Instead, it arises from the motivation to build, program, adapt and improve a robot for use within the game. In this way, the game provides a recurring practical application for previously acquired knowledge and skills.


The next chapter~\ref{chap:background}, \nameref{chap:background}, first examines the relevant technological foundations. It introduces technologies commonly used by robotics developers, \gls{mr} in robotics and game development, and existing projects that integrate physical robots into \gls{mr} environments. Based on these foundations, Chapter~\ref{chap:technology_selection}, \nameref{chap:technology_selection}, explains which technological components were included in EdukARt and which were not. Chapter~\ref{chap:implementation}, \nameref{chap:implementation} then presents the implementation and game concept of EdukARt.

It should already be noted that large parts of the underlying software for this prototypical proof of concept were implemented using AI-assisted tools. Their use is discussed in more detail at the beginning of chapter~\ref{chap:implementation}. Finally, Chapter~\ref{chap:results-discussion}, \nameref{chap:evaluation} examines whether EdukARt can answer the research questions introduced in this chapter and identifies questions for future research.
\end{comment}





\begin{comment}
    Digitate Geräte sind heutzutage kaum noch wegzudenken. Im Alter von 6 Jahren aufwärts verbringen Menschen unsummen an Zeit vor Bildschirmen. Nicht nur für die Arbeit, auch für Unterhaltung. Die Bildschirmzeit steigt, sogar bei Kindern \cite{oecdChildrenDigitalAge2025}.Most of these activities are sedentary and physical activity is decreasing \cite{sedentaryLifestyleApothekenUmschau}. Pokémon GO demonstrated that screen-based entertainment and movement do not have to be mutually exclusive: by requiring players to move through the real world to interact with virtual content, the game increased physical activity among its players \cite{pokemonGoFitnessFitcraft,pokemonGoPhysicalActivityDGE}. Aber Pokemon Go ist eben auch nur ein Spiel das nur zur Unterhaltung dient und bei dem man nichts lernt.

Cool wäre es doch, so ein zur Bewegung motivierendes Spiel zu haben, bei dem man auch noch was lernt und vielleicht sogar mit Freunden oder neuen Menschen in Kontakt kommt, so wie es bei Pokemon Go der Fall ist, wenn sich viele Spieler an einem Ort treffen \cite{pokemonGoPlayerGatheringYouTube}. Für letzteres gibt es auch wieder Apps \cite{gamificationFitnessAppsGQ}, sogar einen stark wachsenden Markt \cite{fitnessAppMarketFortuneBusinessInsights} der Fitnessapps auf mobil geräten, aber hier fehlt meist der Spiel- und vor allem auch der Lernaspekt. Den sozialen Aspekt fördern aber auch einige andere Spiele wie z.B. Mario Kart, das auch als Partyspiel bekannt ist \cite{marioKartMultiplayerNordbayern}.

Gerade in unseren heutigen Zeiten, wo KI, automation und robotik immer mehr an bedeutung gewonnen und jeder 2. Haushalt bereits mit Smart Home geräten ausgestattet ist \cite{smartHomeComputerBild}, wo der Markt für game based learning immer schneller wächst \cite{gameBasedLearningMarketFortuneBusinessInsights} allerdings gleichzeitig die deutsche Bildungslandschaft nicht besonders toll aufgestellt ist \cite{germanSchoolSystemWelt} und deutsche schüler immer schlechter werden \cite{pisaGermanyTagesschau}, wäre doch ein Spiel, das ähnlich wie Pokemon Go Menschen zur Bewegung verhilft, ähnlich wie mario kart partys und soziale aktivität aufpeppeln und dann auch noch in irgendeiner Form einen Lerneffekt mit inne hätte.

Das ist basically die Idee hinter edukARt, ein mixed reality spiel – mixed Reality, damit die Bewegung im realen Raum vorhanden ist – bei dem man mit einem Fahrzeug eine Strecke entlang fährt, dabei Hindernisse überwinden und Items einsammeln muss und gegeneinander antreten kann. In der Mittagspause der Firma, im Pausenhof oder auf der nächsten Messe, egal wo. 
Aber wo ist hierbei nun der Lerneffekt? Diese Idee kam von einem hier in der Nürnberger region seit kurzem ins Leben gerufenen Initiative namens RobotsUnite, bei der Schülergruppen gemeinsam mit einem motivierten Lehrer auch außerhalb der regulären Schulzeiten Roboter bauen, programmieren und testen und diese dann in Challenges gegeneinander antreten lassen \cite{programmingAIInSchoolsFraunhofer}. Wie bei Mario Kart auch müssen diese Roboter hindernisse überwinden und, zwar keine Items einsammeln, aber Aufgaben erledigen  \cite{robotsUnitePrintables} wie z.B. Luftballons, die schwierig zu erreichen sind, erreichen und zerplatzen lassen \cite{robotsUniteFrancor2023}. Die Teams treten dann nciht nur in lokalen challanges mit ihrem Roboter an, sondern auch beispielsweise auf der jährlich Stattfinden RoboCup weltmeisterschaft \cite{roboCupFederation,roboCup2026Seoul,rmrcRoboCupGermany}. Da diese wettbewerbe allerdings nur selten stattfinden, bietet edukARt die Möglichkeit, auch außerhalb dieser wettbewerbe mit dem eigenen Roboter zu spielen und sich mit anderen zu messen.
Generell ist die Idee hinter EdukARt also nicht nur ein MR spiel zu entwickeln, sondern auch Menschen gezielt dazu zu motivieren, für dieses Spiel ihren eigenen Fuhrpark zu bauen, zu verbessern und zu modifizieren. Idealerweise wie bei Robots Unite auch gemeinsam in Gruppen, mit oder ohne Lehrer, um so auch den sozialen aspekt zu fördern. RobotsUnite beweist bereits, dass es möglich ist, Schülergruppen mit einem Roboter-Projekt auch außerhalb der regulären Schulzeiten in ihren Ferien zu motivieren und zu begeistern \cite{robotsUniteLoeheschule2024}. 
EdukARt soll diese begeisterung und motivation nicht nur von RobotsUnite teilnehmern aufgreifen, sondern von allen, die bereits einen Roboter besitzen. Ob das nun Schüler sind, RoboCup Teams allgemein, Hobbybastler oder Entwickler in Firmen: edukARt soll hier wie Mario Kart und Pokemon Go auch altersunabhängig und für alle zugänglich sein. Diese thesis beschäftigt sich daher noch nicht mit der Entwicklung eines eigenen ROboters für das Spiel sondern nutzt bereits vorhandene für ein erstes Proof of concept, in dem ein realer ROboter als Element in einem mobilen MR spiel eingesetzt wird. Und nicht nur das, der reale Roboter soll auch ein wichtiges und zentrales Element sein und nicht nur ein ersetzbares Element, das auch durch einen virtuellen Roboter ersetzt werden könnte. 
Im folgenden Kapitel \ref{chap:background} werden daher zunächst die relevanten technologischen Grundlagen untersucht. Robotertechnologien, mit denen Robotikentwickler in der praxis vertraut sind, mixed reality in der Robotik sowie in der Spieleentwicklung und Projekte, die bereits physische Roboter in mixed-reality-Umgebungen einsetzen, werden vorgestellt. Anschließend wird basierend auf diesen Grundlagen im Kapitel \ref{chap:technology_selection} erläutert, welche dieser technologischen Komponenten edukARt aufgegriffen hat und welche nicht und schließlich wird die implementierung und das Spielkonzept von edukARt im Kapitel \ref{chap:implementation} selbst erläutert. An dieser Stelle soll bereits erwähnt werden, dass großteile der zugrundeliegenden Software von diesem prototypischen Proofs of Concept mithilfe von KI-gestützten tools umgesetzt wurde, die im Kapitel \ref{chap:implementation} noch genauer erläutert werden. Abschließend wird in der \ref{chap:evaluation} erläutert, ob edukARt die in der Einleitung aufgestellten Forschungsfragen beantworten kann und welche zukünftigen Forschungsfragen sich daraus ergeben.


















Pokémon GO shows that digital entertainment can also encourage movement by requiring players to move through the real world, thereby increasing physical activity among its players \cite{pokemonGoFitnessFitcraft,pokemonGoPhysicalActivityDGE}. 

A game that encourages movement while also allowing players to learn and interact with friends or meet new people could combine these aspects. Pokémon GO already demonstrates the social potential of such games when many players gather at the same location \cite{pokemonGoPlayerGatheringYouTube}. Other applications also use digital elements to encourage physical activity \cite{gamificationFitnessAppsGQ}, and the market for mobile fitness applications continues to grow rapidly \cite{fitnessAppMarketFortuneBusinessInsights}. However, these applications often lack a strong game element and, in particular, an educational component. Other games promote social interaction more directly and are even commonly played as party games, with Mario Kart being one example \cite{marioKartMultiplayerNordbayern}.



\end{comment}
%%
