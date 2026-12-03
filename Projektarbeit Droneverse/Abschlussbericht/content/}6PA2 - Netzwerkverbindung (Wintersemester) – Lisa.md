# Netzwerkverbindung

(Lisa Berbig)

Die Verbindung zwischen der Tello Drohne und dem Computer erfolgt normalerweise über ein Netzwerk, das die Drohne selbst aufbaut. Mit diesem kann sich dann mit einem Endgerät verbunden und der Drohne die Steuerungsbefehle übermittelt werden.

Dies führte im letzten Semester zu dem Problem, dass von einem Computer nur eine Drohne auf einmal angesteuert werden konnte, da sich der Computer nicht mit mehreren Netzwerken gleichzeitig verbinden kann.

Um trotzdem mehrere Drohnen gleichzeitig ansteuern zu können, wurde im letzten Semester an verschiedenen Lösungen gearbeitet. Es wurde versucht, eine Verbindung zwischen der Drohne und einem ESP32 herzustellen, der dann über USB an den Computer angeschlossen werden kann. Des Weiteren gab es Versuche mit dem Promiscuous-Mode, der es ermöglichen sollte, sich mit mehreren Netzwerken gleichzeitig zu verbinden.

Schließlich konnte eine gute Lösung darin gefunden werden, die Tello Edus in ein externes Netzwerk einzubinden. Dies ist zwar leider nur eine Eigenschaft der Edu Version der Tello Drohnen, ermöglicht es aber mit dem Aufruf eines kurzen Python-Programmes, die Drohne in ein Netzwerk einzubinden. Mit diesem Netzwerk bleibt die Drohne auch verbunden, wenn sie aus- und wieder eingeschalten wird. Wenn die Drohne doch wieder über ihr eigenes Netzwerk gesteuert werden soll, kann sie durch langes Drücken des Einschalteknopfes wieder auf Werkseinstellungen zurückgesetzt werden.

Ende letzten Semesters war es also möglich, Drohnen in ein externes Netzwerk einzubinden, was zunächst über einen kleinen, älteren Router getestet wurde.

# Kollisionserkennung

(Lisa Berbig)

Im letzten Semester wurden bereits erste Ideen zur Kollisionserkennung entwickelt. Damals wurde noch mit mehreren gleichzeitig fliegenden Drohnen geplant, die sowohl vor einer Kollision miteinander, also auch einer Kollision mit den Rändern des Flugbereiches, also Wand oder Netz, geschützt werden müssen.

Es wurde geplant, die Position der Drohnen auf der horizontalen Ebene anhand der Farbe des leuchtenden Ballons, der an den Drohnen befestigt werden sollte, zu ermitteln und ihre Höhe auf der vertikalen Achse anhand des Barometers der Drohne zu bestimmen.

Durch das Anfang diesen Semesters erstellte Konzept eines Hindernis-Parcours war es nicht mehr nötig, eine Kollision von zwei Drohnen zu erkennen und zu verhindern, da nur eine Drohne gleichzeitig durch den Parcours fliegen sollte. Anstatt über die Farbe des Ballons wird die Position der Drohne nun durch Differenzbilder bestimmt, da nicht mehr zwischen mehreren Drohnen unterschieden werden muss.
