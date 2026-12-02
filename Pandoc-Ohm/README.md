# Pandoc-Ohm

In Obsidian schreibst du nur Markdown. Das Layout kommt beim Export aus einer LaTeX-Vorlage.

```
Pandoc-Ohm/
├── build.sh                    ← main.md → PDF
├── _pandoc/
│   ├── obsidian.lua            ← liest Obsidian-Markdown (Einbettungen, Glossar, …)
│   ├── vorlagen/
│   │   ├── Ohm Abschlussarbeit.md   ← eine Notiz = eine Vorlage (LaTeX im Codeblock)
│   │   └── Ohm Projektbericht.md
│   ├── csl/                    ← Zitierstile (ieee, din-1505-2, apa)
│   └── assets/ohm-eduArt-logo.png
└── Beispiel-Masterarbeit/      ← zum Kopieren
    ├── main.md                 ← Gerüst + Metadaten
    ├── Kurzfassung.md, Glossar.md, literatur.bib
    ├── content/, figures/, supplements/
```

## Einrichten

1. Pandoc installieren (LaTeX ist schon da): `brew install pandoc`
2. Test im Terminal:
   ```
   cd Pandoc-Ohm
   ./build.sh Beispiel-Masterarbeit/main.md
   ```
3. In Obsidian per Tastenkürzel bauen: Community-Plugin **Shell commands** installieren und diesen Befehl anlegen:
   ```
   "{{vault_path}}/Pandoc-Ohm/build.sh" "{{file_path:absolute}}"
   ```
   Dann `main.md` öffnen und den Befehl ausführen. Das PDF liegt neben `main.md`.
4. Für die Literatur: Zotero + Better BibTeX, „Keep updated“-Export als `literatur.bib` in den Arbeitsordner. Zum Zitieren in Obsidian gibt es das Plugin **Citations**.

## Bauen aus Obsidian

**Automatisch beim Speichern:** im Terminal einmal starten, dann läuft es im Hintergrund weiter:
```
./watch.sh Beispiel-Masterarbeit/main.md
```
Ein paar Sekunden nach jeder Änderung (Notizen, Bilder, .bib, Vorlage) wird neu gebaut. Beenden mit Ctrl+C. Das PDF in Obsidian in einem Tab daneben öffnen, es aktualisiert sich mit.

**Button / Tastenkürzel:**
1. Plugin **Shell commands** → neuer Befehl `"{{vault_path}}/Pandoc-Ohm/build.sh" "{{file_path:absolute}}"`, Alias „PDF bauen“. Unter *Output* „Notification balloon“ für stdout und stderr wählen.
2. Einstellungen → Tastenkürzel → „PDF bauen“ ein Kürzel geben (z. B. ⌘⇧B).
3. Für einen Button: Plugin **Commander** → *Ribbon* oder *Titlebar* → „Shell commands: PDF bauen“ hinzufügen.

**Terminal in Obsidian:** Plugin **Terminal** (von polyipseity) → Befehl „Terminal: Open terminal: Integrated“ öffnet ein Terminal als Tab; dort `watch.sh` starten.

## Eigene Arbeit anlegen

Kopiere `Beispiel-Masterarbeit` und benenne den Ordner um. Die Vorlage legst du im YAML-Kopf von `main.md` fest:

```yaml
vorlage: "[[Ohm Abschlussarbeit]]"   # Link auf die Vorlagen-Notiz (oder ohne [[ ]])
zweiseitig: true               # Checkbox: doppelseitig, innen 1 cm extra für die Bindung
```

## Spickzettel

| Was | In Obsidian schreibst du |
|---|---|
| Kapitel einbetten | `![[01 Einleitung]]` oder `[[01 Einleitung]]` allein auf einer Zeile (zeigt in Obsidian nur den Link, wie ein Inhaltsverzeichnis) |
| Inhaltsverzeichnis in main | `## Titel [[Notiz]]` → Überschrift von hier, Inhalt aus der Notiz (deren `#` entfällt) |
| … Titel aus der Notiz | `## [[Notiz]]` |
| Nur einen Abschnitt | `![[Notiz#Abschnitt]]` |
| Ebene der Einbettung | ergibt sich aus der letzten Überschrift davor |
| Gruppierung beenden | `---` direkt vor der Einbettung |
| Abbildung | `![[bild.png\|Beschriftung]]` → Label `fig:bild` |
| Bild ohne Beschriftung | `![[bild.png\|300]]` (Breite in px) |
| Tabelle | Markdown-Tabelle + Zeile `: Beschriftung {#tbl:name}` |
| Gleichung | `$$ U = R I $$ {#eq:ohm}` |
| Querverweis | `@fig:bild`, `@tbl:name`, `@eq:ohm` |
| Auf Kapitel verweisen | `[[02 Grundlagen]]` → „Kapitel 2“ |
| Link mit eigenem Text | `[[02 Grundlagen\|die Grundlagen]]` |
| Zitat | `[@ohm1827]`, `[@ohm1827, S. 12]` |
| Glossar / Abkürzung | `[[Glossar#API]]`, `[[Glossar#API\|APIs]]` |
| Box | `> [!warning] Titel` (note, tip, warning, danger, example, quote …) |
| Nicht ins PDF | `%% Kommentar %%`, `> [!todo]`, `#tags` |
| Anhang beginnt | `<!-- anhang -->` |
| Literaturverzeichnis hier | `<!-- literaturverzeichnis -->` (sonst am Ende) |
| Seitenumbruch | `<!-- seitenumbruch -->` |
| Unnummerierte Überschrift | `# Vorwort {-}` |
| LaTeX im Notfall | einfach hinschreiben, z. B. `\newpage` |

**Glossar-Notiz:** Jede Überschrift ist ein Eintrag. Ist die erste Zeile darunter komplett *kursiv*, wird daraus eine Abkürzung (Abkürzungsverzeichnis, beim ersten Vorkommen „Langform (KURZ)“). Sonst ist es ein Glossarbegriff. Im PDF erscheinen nur Einträge, die im Text vorkommen.

**YAML-Felder** (Vorlage „Ohm Abschlussarbeit“): `title`, `subtitle`, `author`, `matrikelnummer`, `art`, `studiengang`, `fakultaet`, `erstgutachter`, `zweitgutachter`, `betreuer`, `date`, `ort`, `kurzfassung`, `abstract`, `danksagung`, `sperrvermerk` (Felder mit `"[[Notiz]]"` holen sich den Inhalt der Notiz), `glossar`, `bibliography`, `csl` (`ieee` (Standard), `din-1505-2`, `apa` oder Pfad zu einer eigenen .csl), `toc`, `toc-depth`, `lof`, `lot`, `erklaerung`, `zweiseitig`, `verzeichnisse-hinten`, `fontsize`, `linestretch`.

## Neue Vorlage („Sina Info“ o. Ä.)

1. Notiz [[Ohm Projektbericht]] kopieren, z. B. als `Sina Info`, und den `latex`-Codeblock anpassen.
2. In `main.md`: `vorlage: "[[Sina Info]]"` oder `vorlage: Sina Info` (Groß-/Kleinschreibung, Leerzeichen und Bindestriche sind egal).

Mehr braucht es nicht. Alles andere (lualatex, Kapitel-Ebene, Literatur, Standardwerte) ist für alle Vorlagen gleich und steht in `build.sh` bzw. `obsidian.lua`.
