# Pandoc – zentrale Vorlagen

In Obsidian schreibst du nur Markdown. Das Layout kommt beim Export aus einer Vorlage in diesem Ordner. Jede Arbeit im Vault kann sie nutzen.

```
_templates/Pandoc/
├── Ohm Abschlussarbeit.md      ← eine Notiz = eine Vorlage (LaTeX im Codeblock)
├── Ohm Projektbericht.md
├── Ohm EduArt Thesis EN.md            ← englisch, aus der LaTeX-Vorlage der BA EdukARt
├── Ohm Projektarbeit DE.md            ← deutsch, Deckblatt + Code-Stil der Projektberichte DroneVerse
├── build.sh                    ← Hauptnotiz → PDF
├── watch.sh                    ← baut bei jeder Änderung automatisch neu
└── _pandoc/
    ├── obsidian.lua            ← liest Obsidian-Markdown (Einbettungen, Glossar, …)
    ├── csl/                    ← Zitierstile (ieee, din-1505-2, apa)
    └── assets/ohm-eduArt-logo.png
```

Beispiele: `Plugin Tests/Pandoc-Ohm/Beispiel-Masterarbeit` (alle Funktionen), `Bachelorarbeit EdukARt` (echte Arbeit).

## Einrichten

1. Pandoc installieren (LaTeX ist schon da): `brew install pandoc`
2. Test im Terminal (vom Vault-Ordner aus):
   ```
   _templates/Pandoc/build.sh "Plugin Tests/Pandoc-Ohm/Beispiel-Masterarbeit/main.md"
   ```
   Das PDF liegt danach neben der Hauptnotiz.
3. Für die Literatur: Zotero + Better BibTeX, „Keep updated“-Export als `.bib` in den Arbeitsordner. Zum Zitieren in Obsidian gibt es das Plugin **Citations**.

## Bauen aus Obsidian

**Automatisch beim Speichern:** im Terminal einmal starten, dann läuft es weiter:
```
_templates/Pandoc/watch.sh "Bachelorarbeit EdukARt/{BA - Main.md"
```
Ein paar Sekunden nach jeder Änderung (Notizen, Bilder, .bib, Vorlage) wird neu gebaut. Beenden mit Ctrl+C. Das PDF in Obsidian in einem Tab daneben öffnen.

**Button / Tastenkürzel:**
1. Plugin **Shell commands** → neuer Befehl `"{{vault_path}}/_templates/Pandoc/build.sh" "{{file_path:absolute}}"`, Alias „PDF bauen“. Unter *Output* „Notification balloon“ für stdout und stderr wählen. Ausführen, während die Hauptnotiz offen ist.
2. Einstellungen → Tastenkürzel → „PDF bauen“ ein Kürzel geben (z. B. ⌘⇧B).
3. Für einen Button: Plugin **Commander** → *Ribbon* oder *Titlebar* → „Shell commands: PDF bauen“ hinzufügen.

**Terminal in Obsidian:** Plugin **Terminal** (von polyipseity) → „Terminal: Open terminal: Integrated“ öffnet ein Terminal als Tab; dort `watch.sh` starten.

## Neue Arbeit anlegen

Ordner anlegen, eine Hauptnotiz darin (Name egal), im YAML-Kopf die Vorlage wählen:

```yaml
vorlage: "[[Ohm Abschlussarbeit]]"   # Link auf eine Vorlagen-Notiz hier (oder ohne [[ ]])
zweiseitig: true                     # Checkbox: doppelseitig mit Bindungsrand
```

Darunter das Inhaltsverzeichnis mit `# Titel [[Notiz]]`. Die Notizen, Bilder und die `.bib` können irgendwo im Vault liegen, sie werden über den Namen gefunden.

## Spickzettel

| Was | In Obsidian schreibst du |
|---|---|
| Kapitel einbetten | `![[01 Einleitung]]` oder `[[01 Einleitung]]` allein auf einer Zeile (zeigt in Obsidian nur den Link, wie ein Inhaltsverzeichnis) |
| Inhaltsverzeichnis in main | `## Titel [[Notiz]]` → Überschrift von hier, Inhalt aus der Notiz (deren `#` entfällt) |
| … Titel aus der Notiz | `## [[Notiz]]` |
| Nur einen Abschnitt | `![[Notiz#Abschnitt]]` |
| Ebene der Einbettung | ergibt sich aus der letzten Überschrift davor |
| Gruppierung beenden | `---` direkt vor der Einbettung |
| Abbildung | Abbildungs-Tabelle (siehe unten) oder kurz `![[bild.png\|Beschriftung]]` → Label `fig:bild` (aus dem Dateinamen) |
| Verweis mit eigenem Wort | `Figure @fig:bild` → „Figure 3.1“ (sonst setzt `@fig:bild` das Wort selbst) |
| Bildgröße | `![[bild.png\|Beschriftung\|5cm]]` (auch `mm`, `50%`, Pixel) |
| Fußnote | `Text[^1]` und am Notizende `[^1]: [Linktext](https://…)` |
| Zeilenumbruch in Tabellenzelle | `<br>` |
| Bild ohne Beschriftung | `![[bild.png\|300]]` (Breite in px) |
| Tabelle | Markdown-Tabelle + Zeile `: Beschriftung {#tbl:name}` |
| Gleichung | `$$ U = R I $$ {#eq:ohm}` |
| Querverweis | `@fig:bild`, `@tbl:name`, `@eq:ohm` |
| Auf Kapitel verweisen | `[[02 Grundlagen]]` → „Kapitel 2“ (fehlt das Kapitel im Dokument: „??“) |
| Link mit eigenem Text | `[[02 Grundlagen\|die Grundlagen]]` |
| Zitat | `[@ohm1827]`, `[@ohm1827, S. 12]` |
| Glossar / Abkürzung | `[[Glossar#API]]`, `[[Glossar#API\|APIs]]` |
| Box | `> [!warning] Titel` (note, tip, warning, danger, example, quote …) |
| Nicht ins PDF | `%% Kommentar %%`, `> [!todo]`, `#tags` |
| Anhang beginnt | `<!-- anhang -->` |
| Literaturverzeichnis hier | `<!-- literaturverzeichnis -->` (sonst am Ende) |
| Abbildungs-/Tabellenverzeichnis, Glossar hier | `<!-- abbildungsverzeichnis -->`, `<!-- tabellenverzeichnis -->`, `<!-- glossar -->` |
| Seitenumbruch | `<!-- seitenumbruch -->` |
| Unnummerierte Überschrift | `# Vorwort {-}` |
| LaTeX im Notfall | einfach hinschreiben, z. B. `\newpage` |

**Abbildungen als Tabelle** (Standard): Die Kopfzeile enthält die Bilder, die Zeile darunter die Beschriftungen. In Obsidian sieht das schon fast aus wie im PDF.

```markdown
| ![[a.png\|47%]] | ![[b.png\|5cm]] |
|---|---|
| Beschriftung A | Beschriftung B |

| ![[kim.png\|40%]] | 51% |
|---|---|
| Kinematics Kit Kim | Text neben dem Bild … |

| ![[einzeln.png\|60%]] |
|---|
| Beschriftung |
```

- Kopfzeile: pro Spalte ein Bild **oder** – für eine Textspalte – nur die Breite (`51%`) bzw. leer.
- `\|47%` = Spaltenbreite in % der Textbreite, `\|5cm` / `\|300` = Bildgröße in der Spalte, beides kombinierbar (`\|47%\|5cm`). Spalten ohne Angabe teilen sich den Rest.
- Zeile darunter: Beschriftung (leer = ohne Nummer) bzw. der Text der Textspalte (`<br>` Zeilenumbruch, `<br><br>` Absatz).
- 1, 2, 3 … Spalten. Label je Bild: `fig:<dateiname>`. Nur Bilder → unten bündig; mit Text → oben bündig, Abbildung bleibt an Ort und Stelle.
- In Obsidian-Tabellen das `|` im Link immer als `\|` schreiben.
- **Gemeinsame Beschriftung:** leere Beschriftungszelle direkt rechts neben einer ausgefüllten → die Bilder teilen sich diese Beschriftung (eine Nummer).
- **Nur Nummer:** Beschriftung in eckigen Klammern `[Text]` → unter dem Bild nur „Fig. 4.3“, „Text“ steht im Abbildungsverzeichnis.
- **Tabelle neben Bildern:** leere Textspalte (Kopfzeile nur Breite, Zelle darunter leer) und direkt danach eine normale Tabelle mit `: Beschriftung {#tbl:…}` → die Tabelle steht in dieser Spalte, wird automatisch auf Bildhöhe gestreckt, beide Beschriftungen auf einer Linie.
- Weitere Bildoptionen: `\|trim=45 0 45 0,clip` (wird an `\includegraphics` weitergegeben).

**Tabellen** (`tabellenstil: linien`): Die Bindestriche der Trennzeile bestimmen die Spaltenbreiten (letzte Spalte füllt den Rest). `{#tbl:… .upright}` = erste Spalte nicht kursiv.

**Code-Listings** (`codestil: listings`): Codeblock mit Sprache, darunter wie bei Tabellen `: Beschriftung {#lst:name}`; Verweis mit `Listing @lst:name`.

**Verweise mit eigenem Wort:** `Figure @fig:a`, `Figs. @fig:a–@fig:b`, `Tables @tbl:a and @tbl:b` → nur Nummern, das Wort steht schon da. Auf Abschnitte verweist man mit `[[Notiz#Überschrift]]` (→ „Section 4.3.1“).

**Glossar-Notiz:** Jede Überschrift ist ein Eintrag. Ist die erste Zeile darunter komplett *kursiv*, wird daraus eine Abkürzung (Abkürzungsverzeichnis, beim ersten Vorkommen „Langform (KURZ)“). Sonst ist es ein Glossarbegriff. Im PDF erscheinen nur Einträge, die im Text vorkommen.

Optional direkt unter der Überschrift eine Liste mit Feldern wie in LaTeX-`glossaries`:
```markdown
## MR
- Name: Mixed Reality (MR)
- First: mixed reality (MR)
- Plural: …

Systems in which physical and virtual elements …
```
Im Text: `[[Glossar#MR|MR]]` → `\gls`, `[[Glossar#Bluetooth beacon|Bluetooth beacons]]` (Plural) → `\glspl`, Großschreibung am Satzanfang → `\Gls`.

**YAML-Felder** (Vorlage „Ohm Abschlussarbeit“): `title`, `subtitle`, `author`, `matrikelnummer`, `art`, `studiengang`, `fakultaet`, `erstgutachter`, `zweitgutachter`, `betreuer`, `date`, `ort`, `kurzfassung`, `abstract`, `danksagung`, `sperrvermerk` (Felder mit `"[[Notiz]]"` holen sich den Inhalt der Notiz), `glossar`, `bibliography`, `csl` (`ieee` (Standard), `ieee-gruppiert` (Mehrfachzitate als [4, 5, 6]), `din-1505-2`, `apa` oder Pfad zu einer eigenen .csl), `toc`, `toc-depth`, `lof`, `lot`, `erklaerung`, `zweiseitig`, `verzeichnisse-hinten`, `fontsize`, `linestretch`, `tabellenstil: linien` (Tabellen mit grauer Kopfzeile und Linien, „Ohm EduArt Thesis EN“ und „Ohm Projektarbeit DE“).

## Neue Vorlage („Sina Info“ o. Ä.)

1. Eine Vorlagen-Notiz hier kopieren, z. B. als `Sina Info`, und den `latex`-Codeblock anpassen.
2. In der Hauptnotiz: `vorlage: "[[Sina Info]]"` oder `vorlage: Sina Info`.

Mehr braucht es nicht. Alles andere (lualatex, Kapitel-Ebene, Literatur, Standardwerte) ist für alle Vorlagen gleich und steht in `build.sh` bzw. `_pandoc/obsidian.lua`.
