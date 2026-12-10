#!/bin/bash
# 英語版の文書（ファイル名の一覧を stdin から 1 行に 1 つ）に、対訳表で「使わない訳」(avoid) とした言葉がないかを探す。
# 見つけたものを TSV（ファイル、行、使わない訳、使う訳、日本語）で stdout に出す。大文字・小文字は区別しない。
# 終了コード: 0 = 見つからない、2 = 見つかった、1 = エラー。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <glossary_json> < file_list"
    echo "example: git ls-files '*.en.md' | $BASENAME docs/glossary.json"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 1 ]; then
  usage "Wrong number of arguments"
  exit 1
fi
if [ ! -f "$1" ]; then
  usage "Glossary not found: $1"
  exit 1
fi
if [ -t 0 ]; then
  usage "No file list on stdin"
  exit 1
fi

set +e
python3 -I "$SCRIPT_DIR/glossary_terms_check.py" "$1"
rc=$?
set -e
case "$rc" in
  0) echo "$BASENAME: OK, no avoided terms. Next: nothing to do" >&2 ;;
  2) echo "$BASENAME: Found avoided terms. Next: replace them with the 'en' term, or add the wording to the glossary if it is fine" >&2 ;;
  *) echo "$BASENAME: Error. Next: check the glossary JSON and the file list" >&2 ;;
esac
exit "$rc"
