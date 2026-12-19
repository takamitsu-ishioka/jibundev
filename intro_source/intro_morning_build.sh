#!/usr/bin/env bash
# Build the real dialogue "one hour on a Saturday morning" (no recorded voices)
# from morning/replay.json and replace the site's intro/morning.
# Adds the click signal of the play button (click_morning).
#   platon_dir: a PLATON checkout (main)
set -euo pipefail
NAME="$(basename "$0")"
usage() { { echo "$NAME: $1"; echo "usage: $NAME <platon_dir>"; echo "example: $NAME ~/projects/platon"; echo; awk 'NR>1 && /^#/ {sub(/^# ?/, ""); print; next} NR>1 {exit}' "${BASH_SOURCE[0]}"; } >&2; exit 2; }
(( $# == 1 )) || usage "Wrong number of arguments"
[[ -r "$1/scripts/build.py" ]] || usage "Not a PLATON checkout: $1"
platon="$(cd "$1" && pwd)"; cd "$(dirname "${BASH_SOURCE[0]}")"; site="$(cd .. && pwd)/intro/morning"
echo "--- input: morning/ (replay.json, media)" >&2
echo "--- output: $site (replaced)" >&2
mkdir -p _build; zip="_build/morning.zip"; rm -f "$zip"
python3 -B "$platon/scripts/build.py" morning/replay.json "$zip" >&2
rm -rf "$site"; python3 -m zipfile -e "$zip" "$site"
python3 -I - "$site/index.html" <<'P'
import sys
p = sys.argv[1]; t = open(p, encoding="utf-8").read(); a = "</head>"
assert t.count(a) == 1
t = t.replace(a, '<style>/* JibunDev: 「再生」が押されたことを数える。見た目は変わらない */#play:active{background-image:url(https://www.starship.jp/c/jibundev/click_morning.gif)}</style>' + a)
open(p, "w", encoding="utf-8").write(t)
P
echo "Done. Next: check intro/morning/index.html, then commit." >&2
