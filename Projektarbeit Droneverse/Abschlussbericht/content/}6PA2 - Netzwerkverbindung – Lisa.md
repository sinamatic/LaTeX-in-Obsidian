# Netzwerkverbindung

(Lisa Berbig)

Die Verbindung zwischen der Drohne und dem steuernden Computer sollte dieses Semester über ein eigenes Netzwerk erfolgen.

## Probleme durch einen zu langsamen Router
Bei dem Router, einem Netgear WNR2000v3, welcher zunächst für Testzwecke verwendet wurde, traten immer wieder Probleme bei der Steuerung der Drohne auf. Die Drohne reagierte nicht auf die Steuerungsbefehle des Computers. Bei der Fehlersuche stellte sich heraus, dass es sich sehr wahrscheinlich um ein Problem mit der Geschwindigkeit des Routers handelt. Dieser ist mit 14 Jahren schon relativ alt und nicht besonders schnell, weshalb es relativ lange dauerte, bis das Steuersignal bei der Drohne ankam. Dies dauerte in manchen Fällen so lange, dass die Drohne wegen fehlendem Steuersignal wieder landete oder gar nicht erst startete.

Dieses Problem konnte schließlich durch einen anderen Router behoben werden. Wir konnten für das Projekt einen ASUS RT-AX55 von der Hochschule ausleihen. Nach erfolgreicher Einrichtung des Routers konnten die Drohnen in das Netzwerk eingebunden und auch zuverlässig darüber gesteuert werden.

## Statische IP-Adressen
Im Code werden die Tello Drohnen ([[}6PA - Main#Tello Dronecontrol]]) dafür über ihre IP-Adresse aufgerufen. Um diese IP-Adresse nicht nach jedem Einschalten der Drohne überprüfen zu müssen, wird den Drohnen im Router je eine statische IP-Adresse zugewiesen.

## Mögliche Vorteile der 5 GHz Frequenz
Um eine noch stabilere Verbindung zwischen Computer und Drohne zu gewährleisten, wäre die Verwendung der 5 GHz Frequenz von Vorteil gewesen, welche auch vom ASUS-Router unterstützt wird. Gerade wenn viele Personen mit Endgeräten im Raum sind, wie beispielsweise bei der Präsentation, gibt es viele Geräte, die die 2,4 GHz Frequenz stören. Auf 5 GHz hätten wir das verhindern können, jedoch unterstützen die Tello Drohnen leider nur 2,4 GHz.

## Vorteile der Drohnensteuerung über einen Router
Über dieses Netzwerk ist es nun also möglich, mehrere Drohnen auf einmal zu steuern. Für den Parcours, für dessen Umsetzung sich dieses Semester entschieden wurde, ist das zwar nicht unbedingt notwendig, bietet aber trotzdem Vorteile.

Einerseits müssen die Tello Drohnen nicht mehr ihr eigenes Netzwerk aufbauen, was sich zumindest etwas positiv auf die nicht besonders lange Akkulaufzeit der Drohnen auswirkt. Andererseits ist das Netzwerk des Routers auch stärker als das der Drohnen, was auch auf 2,4 GHz für eine etwas stabilere Verbindung sorgt.

## Verwendung der Netzwerkverbindung für OSC
Außer für die Steuerung der Drohnen wurde das Netzwerk auch für die Handysteuerung ([[}6PA - Main#Handyausrichtungserkennung (OSC)]]) der Drohne genutzt. Diese übermittelt Daten des im Handy verbauten Gyroskops und sendet dies über OSC an den Computer, wo sie dann für die Drohnensteuerung verarbeitet werden. Um die OSC-Daten an den Computer zu übermitteln, wurde dasselbe Netzwerk, über welches auch die Drohnen gesteuert werden, verwendet.

Dies ermöglichte es, dem Computer, der die Gyroskopdaten empfängt, eine feste IP-Adresse zuzuweisen. Dadurch kann, egal von welchem Handy aus die Drohne gesteuert wird, immer dieselbe IP-Adresse angegeben werden, an welche die Daten dann mit OSC gesendet werden.
