#!/usr/bin/env bash
# Synthesize every line of both introductions (general, pro) with every voice in
# voices.tsv, so that the viewer can choose a voice for each role. Needs a running
# AivisSpeech engine. Writes _build/<intro>/_choices/<voice>/ (overwritten).
# Takes about 15 minutes. Then run intro_site_build.sh.
#   platon_dir:  a PLATON checkout (for aivis_speech/platon_voice_kit)
#   engine_url:  e.g. http://127.0.0.1:10101
#   curl_command: curl, or curl.exe when the engine runs on Windows and WSL cannot reach it
set -euo pipefail
NAME="$(basename "$0")"
usage() { { echo "$NAME: $1"; echo "usage: $NAME <platon_dir> <engine_url> <curl_command>"; echo "example: $NAME ~/projects/platon http://127.0.0.1:10101 curl"; echo; awk 'NR>1 && /^#/ {sub(/^# ?/, ""); print; next} NR>1 {exit}' "${BASH_SOURCE[0]}"; } >&2; exit 2; }
[[ "${1:-}" == --* ]] && usage "Unknown option: $1"
(( $# < 3 )) && usage "Too few arguments"
(( $# > 3 )) && usage "Too many arguments"
kit="$1/aivis_speech/platon_voice_kit"; [[ -x "$kit/platon_voice_synthesize.sh" ]] || usage "Not a PLATON checkout with platon_voice_kit: $1"
cd "$(dirname "${BASH_SOURCE[0]}")"
voices=(); while IFS=$'\t' read -r v id; do [[ -z "$v" || "$v" == \#* ]] && continue; voices+=("$v"$'\t'"$id"); done < voices.tsv
echo "--- input: voices.tsv (${#voices[@]} voices), general/ pro/ (replay.json, readings.tsv)" >&2
echo "--- output: _build/{general,pro}/_choices/<voice>/ (overwritten)" >&2
total=$(( ${#voices[@]} * 2 )); n=0
for d in general pro; do
  roles="$(python3 -I -c 'import json,sys;e=json.load(open(sys.argv[1]))["events"];print("\n".join(dict.fromkeys([x["speaker"] for x in e]+["解説"])))' "$d/replay.json")"
  mkdir -p "_build/$d/_choices"
  for line in "${voices[@]}"; do
    v="${line%%$'\t'*}"; id="${line#*$'\t'}"; n=$((n+1))
    echo "$(TZ=Asia/Tokyo date '+%F %T') $n/$total $d $v" >&2
    while read -r role; do printf '%s\t%s\t1.0\n' "$role" "$id"; done <<< "$roles" > "_build/$d/_choices/$v.tsv"
    "$kit/platon_voice_synthesize.sh" "$2" "$3" "_build/$d/_choices/$v.tsv" "$d/readings.tsv" "_build/$d/_choices/$v" < "$d/replay.json" > /dev/null 2> "_build/$d/_choices/$v.log" \
      || { tail -3 "_build/$d/_choices/$v.log" >&2; echo "Next: fix the cause above (is AivisSpeech running?) and run again." >&2; exit 1; }
  done
done
echo "Done. Next: ./intro_site_build.sh $1" >&2
