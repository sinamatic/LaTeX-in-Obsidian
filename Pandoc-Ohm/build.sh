#!/usr/bin/env bash
# build.sh – baut aus einer Obsidian-Hauptnotiz ein PDF (oder .tex)
#
#   ./build.sh Beispiel-Masterarbeit/main.md        → Beispiel-Masterarbeit/main.pdf
#   ./build.sh Beispiel-Masterarbeit/main.md tex    → …/main.tex (zum Debuggen)
#
# Die Vorlage steht im YAML-Kopf der Notiz:  vorlage: Ohm Abschlussarbeit
# (oder als Link "[[Ohm Abschlussarbeit]]") und ist die Notiz
# _pandoc/vorlagen/Ohm Abschlussarbeit.md – deren ```latex-Codeblock ist das Template.
set -euo pipefail

# Obsidian-Plugins starten Befehle oft mit minimalem PATH
export PATH="/opt/homebrew/bin:/usr/local/bin:/Library/TeX/texbin:$PATH"

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
vorlagen="$here/_pandoc/vorlagen"
main="${1:?Aufruf: build.sh pfad/zur/main.md [pdf|tex]}"
fmt="${2:-pdf}"

dir="$(cd "$(dirname "$main")" && pwd)"
file="$dir/$(basename "$main")"
name="$(basename "$file" .md)"

# "vorlage:" aus dem YAML-Kopf lesen
vorlage="$(awk '
  NR==1 && $0!="---" {exit}
  NR>1  && $0=="---" {exit}
  /^vorlage:/ { sub(/^vorlage:[ \t]*/, ""); gsub(/["\047]|\[\[|\]\]/, ""); sub(/\|.*/, ""); sub(/[ \t]+$/, ""); print; exit }
' "$file")"
vorlage="${vorlage:-Ohm Abschlussarbeit}"

# Passende Datei suchen – Groß-/Kleinschreibung, Leerzeichen, - und _ egal
norm() { tr '[:upper:]' '[:lower:]' | tr -d ' _-'; }
want="$(printf '%s' "$vorlage" | norm)"
vorlage_md=""
for f in "$vorlagen"/*.md; do
  if [[ "$(basename "$f" .md | norm)" == "$want" ]]; then vorlage_md="$f"; break; fi
done
if [[ -z "$vorlage_md" ]]; then
  echo "Vorlage '$vorlage' gibt es nicht. Verfügbar:" >&2
  for f in "$vorlagen"/*.md; do echo "  - $(basename "$f" .md)" >&2; done
  exit 1
fi

# ```latex-Codeblock aus der Vorlagen-Notiz als Template-Datei herausziehen
tmp="$(mktemp -d -t pandoc-ohm)"
trap 'rm -rf "$tmp"' EXIT
template="$tmp/template.latex"
awk '/^```latex[[:space:]]*$/ {on=1; next} on && /^```[[:space:]]*$/ {exit} on' \
  "$vorlage_md" > "$template"
if [[ ! -s "$template" ]]; then
  echo "In '$vorlage_md' fehlt der \`\`\`latex-Codeblock." >&2
  exit 1
fi

out="$dir/$name.$fmt"
cd "$dir"
echo "→ Vorlage: $(basename "$vorlage_md" .md)"
pandoc --from "$here/_pandoc/obsidian.lua" \
  --template "$template" \
  --pdf-engine lualatex \
  --top-level-division chapter \
  --number-sections \
  --citeproc \
  --standalone "$file" --output "$out"
echo "✓ $out"
