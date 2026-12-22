#!/bin/bash
# Claude Code の会話を、対話ログの原本（TSV、1 行 1 発言）にして ~/_dialogue_log/ に
# <会話を始めた日時>_<session_id>.tsv で保存する。Claude Code の生の記録は約 30 日で
# 消えるが、原本は消えない。読む用の Markdown は、原本からいつでも作れる:
#   dialogue_tsv_md.sh Claude < ~/_dialogue_log/<file>.tsv
# 探すときは grep: grep -h <言葉> ~/_dialogue_log/*.tsv | dialogue_tsv_text.sh
# latest は、最後に更新されたヒトとの会話。同じ会話を保存し直すと、新しい内容で置き換える。
# 原本には会話の全文（私的な話も）が入る。人に渡す前に必ず確かめる。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <latest|session_id> [--dry-run]"
    echo "example: $BASENAME latest"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

dry_run=false
args=()
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=true ;;
    -*) usage "Unknown option: $arg"; exit 1 ;;
    *) args+=("$arg") ;;
  esac
done
if [ "${#args[@]}" -ne 1 ]; then
  usage "Expected exactly one session"
  exit 1
fi

record="$(python3 "$SCRIPT_DIR/claude_session_save.py" "${args[0]}")"
IFS=$'\t' read -r session_id started path <<< "$record"
log_dir="$HOME/_dialogue_log"
original="$log_dir/${started}_$session_id.tsv"

echo "Input:    $path" >&2
echo "Original: $original ($([ -e "$original" ] && echo replace || echo new))" >&2
if [ "$dry_run" = true ]; then
  echo "$BASENAME: dry run, nothing written. Next: run without --dry-run." >&2
  exit 0
fi
mkdir -p "$log_dir"
# 変換に失敗したとき、前に保存した原本を壊さないように、書き終えてから置き換える
tmp="$original.tmp"
trap 'rm -f "$tmp"' EXIT
"$SCRIPT_DIR/claude_session_to_tsv.sh" "$session_id" > "$tmp"
[ -s "$tmp" ] || { echo "$BASENAME: empty result, nothing saved. Next: check claude_session_to_tsv.sh $session_id" >&2; exit 1; }
mv -f "$tmp" "$original"
echo "$original"
echo "$BASENAME: saved $(wc -l < "$original") utterances. Next: grep $log_dir/*.tsv to search." >&2
