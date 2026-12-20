#!/usr/bin/env bash
# 正本（<constitution.sexpr>）の、まだ語に切っていない文（直した文・足した文）を、LLM（LLint の llint_prop_tree.sh）で語の木にする。
# しなくても憲法は使える。切るのは AI の案で、ヒトが認めるのは文。文は 1 文字も変わらないので、署名もほかの形もそのまま。
# 終了コード: 0 = できた・することが無い、1 = 切れなかった（何も変えない）、2 = 引数の誤り
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 3 ] || [ ! -x "${1:-}/llint_prop_tree.sh" ] || [ ! -f "${2:-}" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint, the S-expression file, and a model"
    echo "usage: $BASENAME <llint_bin_dir> <constitution.sexpr> <model>"
    echo "example: $BASENAME ~/projects/llint/bin constitution/constitution.sexpr opus"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
X="$SCRIPT_DIR/constitution_source_export.sh"
"$X" uncut < "$2" > "$W/uncut"; "$X" tsv < "$2" > "$W/tsv"; "$X" tree < "$2" > "$W/trees"
[ -s "$W/uncut" ] || { echo "$BASENAME: every sentence is cut. Next: nothing to do" >&2; exit 0; }
echo "input/output: $2 ($(wc -l < "$W/uncut") sentences to cut with $3)" >&2
"$1/llint_prop_tree.sh" "$3" < "$W/uncut" >> "$W/trees" || { echo "$BASENAME: some sentences could not be cut; nothing was changed. Next: run it again" >&2; exit 1; }
"$SCRIPT_DIR/constitution_source_import.sh" "$W/trees" < "$W/tsv" > "$W/new"
at="$(stat -c %Y "$2")"; cat "$W/new" > "$2"; touch -d "@$at" "$2"   # 文は変わらないので、一覧より新しいことにしない
echo "$BASENAME: OK. Next: look at git diff, then commit" >&2
