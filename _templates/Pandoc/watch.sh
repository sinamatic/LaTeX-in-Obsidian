#!/usr/bin/env bash
# watch.sh – baut das PDF automatisch neu, sobald sich etwas ändert
#
#   _templates/Pandoc/watch.sh "Meine Arbeit/main.md"
#
# Beobachtet den Ordner der main.md (inkl. Unterordner) und _templates/Pandoc/
# (Vorlagen, Reader).
# Obsidian speichert automatisch, also wird ein paar Sekunden nach dem Tippen
# neu gebaut. Beenden mit Ctrl+C.
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
main="${1:?Aufruf: watch.sh pfad/zur/main.md}"
dir="$(cd "$(dirname "$main")" && pwd)"
file="$dir/$(basename "$main")"
stamp="$(mktemp -t pandoc-ohm-watch)"
trap 'rm -f "$stamp"; echo; echo "Watcher beendet."; exit 0' INT TERM

build() {
  echo "── $(date +%H:%M:%S) baue …"
  if "$here/build.sh" "$file" 2>&1 | grep -v 'Missing character'; then :; fi
}

changed() {
  [[ -n "$(find "$dir" "$here" -type f -newer "$stamp" \
    \( -name '*.md' -o -name '*.bib' -o -name '*.latex' -o -name '*.lua' \
       -o -name '*.csl' -o -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' \
       -o -name '*.svg' -o -name '*.pdf' \) \
    ! -name "$(basename "$file" .md).pdf" -print -quit)" ]]
}

echo "Beobachte $dir – Ctrl+C zum Beenden"
touch "$stamp"
build
while true; do
  sleep 2
  if changed; then
    touch "$stamp"
    sleep 1   # kurz warten, falls Obsidian noch weitere Dateien schreibt
    build
  fi
done
