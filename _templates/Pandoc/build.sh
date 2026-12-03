#!/usr/bin/env bash
# build.sh – baut aus einer Obsidian-Hauptnotiz ein PDF (oder .tex)
#
#   _templates/Pandoc/build.sh "Meine Arbeit/main.md"       → "Meine Arbeit/main.pdf"
#   _templates/Pandoc/build.sh "Meine Arbeit/main.md" tex   → …/main.tex (zum Debuggen)
#
# Die Vorlage steht im YAML-Kopf der Notiz:  vorlage: Ohm Abschlussarbeit
# (oder als Link "[[Ohm Abschlussarbeit]]") und ist eine Notiz in diesem Ordner
# (_templates/Pandoc/Ohm Abschlussarbeit.md) – deren ```latex-Codeblock ist das Template.
set -euo pipefail

# Obsidian-Plugins starten Befehle oft mit minimalem PATH
export PATH="/opt/homebrew/bin:/usr/local/bin:/Library/TeX/texbin:$PATH"

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
vorlagen="$here"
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
# Vorlage = Notiz in diesem Ordner mit einem ```latex-Codeblock
is_vorlage() { grep -q '^```latex[[:space:]]*$' "$1"; }
vorlage_md=""
for f in "$vorlagen"/*.md; do
  if [[ "$(basename "$f" .md | norm)" == "$want" ]] && is_vorlage "$f"; then
    vorlage_md="$f"; break
  fi
done
if [[ -z "$vorlage_md" ]]; then
  echo "Vorlage '$vorlage' gibt es nicht. Verfügbar:" >&2
  for f in "$vorlagen"/*.md; do
    is_vorlage "$f" && echo "  - $(basename "$f" .md)" >&2
  done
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
