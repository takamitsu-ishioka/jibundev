#!/usr/bin/env bash
# Build the two introductions from _build/<intro>/_choices (made by
# intro_voices_synthesize.sh) and replace the site's intro/general, intro/pro and
# intro/onion.svg. The default voice of each role is in <intro>/defaults.tsv.
# Adds the click signal of the "listen" button (click_general / click_pro).
#   platon_dir: a PLATON checkout (main)
set -euo pipefail
NAME="$(basename "$0")"
usage() { { echo "$NAME: $1"; echo "usage: $NAME <platon_dir>"; echo "example: $NAME ~/projects/platon"; echo; awk 'NR>1 && /^#/ {sub(/^# ?/, ""); print; next} NR>1 {exit}' "${BASH_SOURCE[0]}"; } >&2; exit 2; }
[[ "${1:-}" == --* ]] && usage "Unknown option: $1"
(( $# < 1 )) && usage "Too few arguments"
(( $# > 1 )) && usage "Too many arguments"
[[ -r "$1/scripts/build.py" ]] || usage "Not a PLATON checkout: $1"
platon="$(cd "$1" && pwd)"; cd "$(dirname "${BASH_SOURCE[0]}")"; site="$(cd .. && pwd)/intro"
for d in general pro; do [[ -d "_build/$d/_choices" ]] || { echo "$NAME: _build/$d/_choices is missing" >&2; echo "Next: run ./intro_voices_synthesize.sh first" >&2; exit 1; }; done
echo "--- input: general/ pro/ (replay.json, defaults.tsv, credit.txt), _build/*/_choices, onion.svg" >&2
echo "--- output: $site/general, $site/pro (replaced), $site/onion.svg" >&2
mkdir -p "$site"; cp onion.svg "$site/onion.svg"
for d in general pro; do
  b="_build/$d"; rm -rf "$b/media" "$b/_p.zip"; mkdir -p "$b/media"; cp onion.svg "$b/media/onion.svg"
  "$platon/aivis_speech/platon_voice_kit/platon_voice_choices_attach.sh" "$b/_choices" "$d/defaults.tsv" "$b/media" 64 "$d/credit.txt" < "$d/replay.json" > "$b/replay_voice.json" 2> "$b/attach.log" \
    || { tail -2 "$b/attach.log" >&2; exit 1; }
  python3 -B "$platon/scripts/build.py" "$b/replay_voice.json" "$b/_p.zip" >&2
  rm -rf "$site/$d"; python3 -m zipfile -e "$b/_p.zip" "$site/$d"
  python3 -I - "$site/$d/index.html" "$d" <<'P'
import sys
p, name = sys.argv[1:]; t = open(p, encoding="utf-8").read(); a = "</head>"
assert t.count(a) == 1
t = t.replace(a, '<style>/* JibunDev: 「声で聞く」が押されたことを数える。見た目は変わらない */#listen:active{background-image:url(https://www.starship.jp/c/jibundev/click_' + name + '.gif)}</style>' + a)
open(p, "w", encoding="utf-8").write(t)
P
done
du -sh "$site" >&2; echo "Done. Next: git -C .. status intro, check the page, then commit." >&2
