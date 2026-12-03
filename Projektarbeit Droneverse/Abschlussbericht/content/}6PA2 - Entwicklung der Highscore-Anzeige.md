# Entwicklung der Highscore-Anzeige

(Anusha Kanagarasa)

**Entwicklung des GUIs für die Top-10-Liste**

Im Rahmen des Projekts war es wichtig, eine benutzerfreundliche und visuell ansprechende Benutzeroberfläche (GUI) zu gestalten. Diese sollte es den Benutzern ermöglichen, die Zeitmessung der Drohne zu steuern und die besten Flugzeiten in einer Top-10-Liste anzuzeigen. Die GUI wurde in Python mithilfe der tkinter-Bibliothek entwickelt und kommuniziert über eine serielle Schnittstelle mit einem Arduino, der die Zeitmessung übernimmt.

**Zielsetzung:**

Die Hauptziele dieser Implementierung waren:

- Echtzeit-Timer: Ein Timer, der die Flugzeit der Drohne misst und diese in Echtzeit auf der GUI anzeigt.
- Serielle Kommunikation: Eine zuverlässige Datenübertragung zwischen dem Arduino und der GUI, um die gemessenen Zeiten darzustellen.
- Top-10-Liste: Eine automatische Sortierung und Anzeige der zehn besten Zeiten, die von den Benutzern erzielt wurden.
- Benutzerinteraktion: Einfache und intuitive Funktionen zur Steuerung des Timers und zum Speichern der Ergebnisse.

**Implementierung der Benutzeroberfläche**

1. Gestaltung des Hauptfensters

Die GUI wurde mit tkinter, einer in Python integrierten Bibliothek zur Erstellung von grafischen Benutzeroberflächen, implementiert. Das Hauptfenster wurde so gestaltet, dass es nicht nur funktional, sondern auch ansprechend aussieht.

```python

# Hauptfenster erstellen
root = tk.Tk()
root.title("Droneverse Timer")

# Fenstergröße festlegen
root.geometry("1500x800")

# Bild laden und als Hintergrund anzeigen
background_image = PhotoImage(file="bg_new.png")
label = tk.Label(root, image=background_image)
label.place(x=0, y=0, relwidth=1, relheight=1)
\end{verbatim}

```

: Benutzeroberfläche

Hier wird das Hauptfenster erstellt und ein Hintergrundbild geladen, das den gesamten Bildschirm ausfüllt. Dieses Hintergrundbild wurde passend zu unsererm Spiel gestaltet und trägt maßgeblich zur optischen Attraktivität der Benutzeroberfläche bei. Es verleiht der Anwendung eine professionelle und klare visuelle Ästhetik.

**2. Anzeige des Timers**

Der Timer, der die Flugzeit der Drohne misst, wird innerhalb eines abgerundeten Rechtecks angezeigt, das auf dem Canvas-Element der GUI gezeichnet wird. Dieses Design wurde gewählt, um die Zeitmessung optisch hervorzuheben und ihr einen zentralen Platz auf der Benutzeroberfläche zu geben.

```python

# Zeitlabel innerhalb des Rechtecks hinzufügen
time_label = canvas.create_text(
    (rect_x0 + rect_x1) // 2,
    (rect_y0 + rect_y1) // 2,
    text="00:00:00.000",
    font=("Helvetica", 40, "bold"),
    fill="#192632"
)
```

: Anzeige des Timers

Das time_label zeigt die aktuelle Zeit in einem großen, gut lesbaren Format an. Die Anzeige wird regelmäßig aktualisiert, sobald neue Daten vom Arduino empfangen werden.

**3. Serielle Kommunikation mit Arduino**

Ein zentrales Element der Implementierung ist die Kommunikation mit dem Arduino über eine serielle Schnittstelle. Hierbei wird die gemessene Zeit vom Arduino an die GUI gesendet und dort angezeigt.

```python
# Serielle  Verbindung zum Arduino herstellen
ser = serial.Serial('COM5', 9600)

# Arduino Timer auslesen und aktualisieren
def read_from_arduino():
    if ser and ser.in_waiting > 0:
        try:
            line = ser.readline().decode('utf-8').rstrip()
            canvas.itemconfig(time_label, text=line)
except:
            pass
    root.after(100, read_from_arduino)
```

: Serielle Kommunikation mit Arduino

Die Funktion read_from_arduino() liest kontinuierlich die Daten von der seriellen Schnittstelle und aktualisiert die Timer-Anzeige auf der GUI. Dies ermöglicht eine Echtzeitübertragung der Messwerte.

**Implementierung der Top-10-Liste**

**1. Aufbau und Anzeige der Liste**

Die Top-10-Liste wurde implementiert, um die besten Flugzeiten in einer sortierten Reihenfolge anzuzeigen. Die Liste wird dynamisch aktualisiert, wenn neue Zeiten eingegeben werden.

```python
# Top 10 Spielerliste
top10_list = []

def update_top10():
    for widget in root.place_slaves():
        if isinstance(widget, tk.Label) and "Top 10 Player" 
        not in widget.cget("text"):
            widget.destroy()
    top10_sorted = sorted(top10_list, key=lambda x: x[1])
    for i, (name, time) in enumerate(top10_sorted[:10]):
        y_pos = rect_y0 - 20 + (i + 1) * 33
        tk.Label(root, text=f"{i+1}. {name} {time}", font=
        ("Helvetica", 20, "bold"), fg="#192632", 
        bg="white").place(x=810, y=y_pos)
```

: Top 10 Liste

In dieser Funktion wird zunächst die bestehende Anzeige der Liste gelöscht, um Platz für die aktualisierten Daten zu schaffen. Anschließend wird die Liste nach den Zeiten sortiert, sodass die schnellsten Zeiten oben stehen.

**2. Benutzerinteraktion: Namen und Zeiten speichern**

Neben der automatischen Anzeige der Top-10-Zeiten ermöglicht die GUI den Benutzern, ihren Namen und die erreichte Zeit in die Liste einzutragen.

```python
def save_time():
    name = name_var.get()
    time_text = canvas.itemcget(time_label, "text")
    if name and time_text != "00:00:00.000":
        top10_list.append((name, time_text))
        update_top10()
```

: Speicherung der Namen \& Zeiten

Mit der Funktion save_time() können die Benutzer ihren Namen und die gemessene Zeit in die Top-10-Liste aufnehmen. Dies wird nur dann ausgeführt, wenn ein Name eingegeben wurde und eine gültige Zeit vorliegt.

**Steuerung des Timers**

Neben der Anzeige der Zeit und der Verwaltung der Top-10-Liste bietet die GUI auch Funktionen zur Steuerung des Timers, einschließlich Starten, Stoppen und Zurücksetzen.

```python
def start_timer():
    ser.write(b's')  # Signal an Arduino senden, um die Messung
    zu starten
    canvas.itemconfig(time_label, text="00:00:00.000")  
    # Timer zurücksetzen

def stop_timer():
    ser.write(b'p')  # Signal an Arduino senden, um die Messung 
    sofort abzubrechen

def reset_timer():
    canvas.itemconfig(time_label, text="00:00:00.000")

\vspace{0.5cm} %
```

: Steuerung des Timers

**Start-Timer:** Sendet ein Signal an den Arduino, um die Messung zu starten und setzt den Timer zurück.

**Stop-Timer:** Stoppt die laufende Zeitmessung.

**Reset-Timer:** Setzt die Timer-Anzeige auf den Anfangswert zurück.

| ![[GUI-Top 10 List.jpg\|80%]] |
|---|
| GUI-Top 10 List |

**Fazit**

Die Entwicklung dieser GUI zur Steuerung und Anzeige der Drohnenflugzeiten erfüllte alle gestellten Anforderungen. Durch die serielle Kommunikation mit dem Arduino wurde eine Echtzeit-Überwachung der Flugzeiten ermöglicht, und die Top-10-Liste bot den Benutzern einen zusätzlichen Anreiz, ihre besten Zeiten zu erreichen und zu speichern. Die intuitive Benutzeroberfläche sorgte dafür, dass die Anwendung einfach zu bedienen war und gleichzeitig die Funktionalität und Ästhetik gewährleistete.
