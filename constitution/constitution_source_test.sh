#!/usr/bin/env bash
# 正本（constitution.sexpr）の読み書きの試験。LLM は使わない。憲法の写しを一時フォルダーに作って試す。
# 見ること: 正本から作り直すと今の形と同じ。LLint の C++ の芯と同じに読み書きできる。片方だけ直した理由・壊れた括弧で止まる。
# exit code: 0 = 全部通った、1 = 落ちたものがある。
set -uo pipefail
BASENAME="$(basename "$0")"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ "$#" -ne 1 ] || [ ! -x "$1/llint_sexpr_canon.sh" ]; then
  { echo "$BASENAME: Needs the bin directory of LLint"
    echo "usage: $BASENAME <llint_bin_dir>"
    echo "example: $BASENAME ~/projects/llint/bin"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
LL="$(cd "$1" && pwd)"; W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
C="$W/c"; mkdir "$C"; cp "$DIR"/constitution* "$DIR/CLAUDE.md" "$C/"
fails=0; t() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fails=$((fails+1)); fi; }
build() { "$C/constitution_build.sh" "$C" jibundev_constitution "$C/constitution.accept.jsonl" 2> "$W/err"; }
edits() { "$C/constitution_edit.sh" "$C" "$C/constitution.sexpr" jibundev_constitution "$C/constitution.accept.jsonl" 2> "$W/err"; }
same() { for f in "$@"; do cmp -s "$C/$f" "$DIR/$f" || return 1; done; }
reset() { for f in constitution.sexpr constitution.tsv CLAUDE.md constitution.wm.jsonl; do cat "$DIR/$f" > "$C/$f"; done; }
ALL="constitution.sexpr constitution.tsv CLAUDE.md constitution.wm.jsonl"
X="$C/constitution_source_export.sh"
t "everything built from the S-expressions is what is shipped" 'build && same $ALL'
t "no edits change nothing" 'edits < /dev/null && same $ALL'
t "the C++ core of LLint reads and writes it byte for byte" '"$LL/llint_sexpr_canon.sh" < "$C/constitution.sexpr" 2>/dev/null | cmp -s - "$C/constitution.sexpr"'
"$X" tree < "$C/constitution.sexpr" > "$W/trees"; printf '目的に適う\t(PHRASE ("目的に適う"))\n' >> "$W/trees"; "$X" uncut < "$C/constitution.sexpr" | awk '{print $0 "\t(PHRASE (\"" $0 "\"))"}' >> "$W/trees"
"$LL/llint_wm_sexpr.sh" "$W/trees" < "$C/constitution.wm.jsonl" > "$W/c.wm" 2>/dev/null
t "LLint can turn it into its own world model" '"$LL/llint_wm_same.sh" "$C/constitution.wm.jsonl" "$W/c.wm" > /dev/null 2>&1'
"$C/constitution_source_import.sh" /dev/null < "$C/constitution.tsv" > "$W/uncut"
t "sentences not cut into words give the same list" '"$X" tsv < "$W/uncut" | cmp -s - "$C/constitution.tsv"'
U="$(awk -F'\t' '$5=="更新は危険も増やす"{print $1}' "$C/constitution.tsv")"
echo "{\"op\":\"text\",\"id\":\"$U\",\"old\":\"更新は危険も増やす\",\"text\":\"更新は、危険も増やす\"}" | edits
t "a sentence used as a reason is fixed in every place" '[ "$(grep -c "更新は、危険も増やす" "$C/constitution.sexpr")" = 2 ] && ! grep -q "更新は危険も増やす" <("$X" tsv < "$C/constitution.sexpr")'
t "only that sentence lost its word tree" '[ "$("$X" uncut < "$C/constitution.sexpr")" = "$(printf "更新は、危険も増やす\n%s" "$("$X" uncut < "$DIR/constitution.sexpr")" | sed "/^$/d")" ] || [ "$("$X" uncut < "$C/constitution.sexpr" | wc -l)" = "$(( $("$X" uncut < "$DIR/constitution.sexpr" | wc -l) + 1 ))" ]'
reset; cat "$W/uncut" > "$C/constitution.sexpr"; build
python3 - "$C/constitution.sexpr" <<'P'
import sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read(); open(p, "w", encoding="utf-8").write(s.replace("更新は危険も増やす", "更新は、危険も増やす", 1))
P
t "fixed in one place only: stops, names the sentence, changes nothing" '! build && grep -q "only one of the two places" "$W/err" && same constitution.tsv CLAUDE.md constitution.wm.jsonl'
for x in 's/("b17")/("b16")/' '$d' 's/(FACT ("AI/(FACT AI ("AI/' 's/(RULE /(RULES /'; do
  sed "$x" "$W/uncut" > "$C/constitution.sexpr"; t "broken by $x: stops, changes nothing" '! cmp -s "$W/uncut" "$C/constitution.sexpr" && ! build && same constitution.tsv CLAUDE.md constitution.wm.jsonl'
done
Z="$(tail -1 "$DIR/constitution.tsv" | cut -f1)"; put() { python3 -c 'import json,sys; print(json.dumps({"op":"put","after":sys.argv[1],"row":{"id":sys.argv[2],"sec":"八","kind":"fact","text":sys.argv[3]}}))' "$@"; }
reset; { put "$Z" q1 '彼は "はい" と言った'; put q1 q2 'C:\Work\taro の下'; } | edits
t "quotes and Windows paths survive" 'grep -qF "彼は \"はい\" と言った" "$C/constitution.tsv" && grep -qF "C:\\Work\\taro の下" "$C/CLAUDE.md"'
t "the C++ core agrees on quotes and paths" '"$LL/llint_sexpr_canon.sh" < "$C/constitution.sexpr" 2>/dev/null | cmp -s - "$C/constitution.sexpr"'
reset; cp "$C/constitution.sexpr" "$W/s"
t "a sentence it cannot write (a backslash at the end) is refused" '! put "$Z" q3 "C:\\Users\\" | edits && cmp -s "$W/s" "$C/constitution.sexpr"'
for e in '{"op":"text","id":"nobody","text":"x"}' '{"op":"text","id":"p2","old":"ちがう文","text":"x"}' '{"op":"fly","id":"p2"}' 'not json' '{"op":"rename","id":"p1","to":"p2"}'; do
  t "a bad edit is refused, nothing changed: $e" '! edits <<< "$e" && same $ALL'
done
reset
t "the same sentence in two rows is allowed when no reason points to it" 'put "$Z" q4 "AI は、生物ではない知性体である" | edits'
if [ "$fails" = 0 ]; then echo "$BASENAME: all passed" >&2; else echo "$BASENAME: $fails failed" >&2; exit 1; fi
