# Quadcopter Dronecontrol

(Tobias Schwarz)

Als weitere Option neben den Tello Drohnen kann man mithilfe des Quadcoptermoduls auch die Luftschiffe steuern. Im letzten Semester war die Steuerung eben jener nur per mitgelieferten Controller möglich, doch nun wurde die Steuerung des ESP mit in die Softwarearchitektur aufgenommen.
Hierbei verlief die Implementierung parallel zu den Tello Drohnen, mit einem einzigen Unterschied in der Richtungsmethode und der Verwendung der „Telnetlib“-Bibliothek.
Es werden hier per Telnet Verbindung die einzelnen Buchstaben bzw. Befehle an das Luftschiff gesendet. In folgenden Beispiel wird beim Befehl für „rechts“ der String „d“ versendet, bei „vorwärts“ ein „w“ – basierend auf der verbreiteten WASD-Steuerung für Tastatur ([[}6PA - Main#Keyboard Erkennung]]). Die Verarbeitung der empfangenen Befehle erfolgt auf dem ESP ([[}6PA2 - Quadcopter Hardware#ESP32-Versuche]]).

```python
def right(self):                
        tn.write("d".encode('ascii') + b"\n") 
        print("Quad: Right")

    def forward(self):
        tn.write("w".encode('ascii') + b"\n") 
        print("Quad: Forward")
```

: Telnet Richtungsanweisung

Die Telnet-Verbindung muss anfangs initialisiert werden. Dabei werden Host-Netzwerk und Port angegeben und damit ein Verbindungsversuch mit dem Telnet-Server auf dem ESP gestartet.

```python
import telnetlib

HOST = "192.168.43.133" 
PORT = 23  
print("Connecting to Telnet server...")
tn = telnetlib.Telnet(HOST, PORT) # Verbindung zum Telnet-Server herstellen
if not telnetlib.Telnet: print("Telnet-Verbindung konnte nicht hergestellt werden.")
```

: Telnet Initialisierung
