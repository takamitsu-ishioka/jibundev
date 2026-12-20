#!/usr/bin/env bash
# Build the 1200x630 card image shown when a JibunDev page is shared on X,
# Facebook and so on: the icon on the left, the name and the text on the right.
# stdin: the text, one to three lines of at most 9 full-width characters each.
# stdout: the PNG. Needs ImageMagick and the font Noto Sans CJK JP.
set -euo pipefail

SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"

usage() {
  echo "$SCRIPT_NAME: $1" >&2
  echo "usage: $SCRIPT_NAME <icon_png> < text > card_png" >&2
  echo "example: printf 'line 1\nline 2\n' | $SCRIPT_NAME assets/icon/JibunDev2.png > assets/og/jibundev_card.png" >&2
  awk 'NR==1{next} /^#/{sub(/^# ?/, ""); print; next} {exit}' "${BASH_SOURCE[0]}" >&2
  echo "Next: fix the arguments and run it again." >&2
  exit 1
}

[ "$#" -eq 1 ] || usage "Wrong number of arguments"
[ -f "$1" ] || usage "File not found: $1"
[ ! -t 0 ] || usage "No text on stdin"
[ ! -t 1 ] || usage "Redirect stdout to a PNG file"
export LC_ALL=C.UTF-8
mapfile -t lines
[ "${#lines[@]}" -ge 1 ] && [ "${#lines[@]}" -le 3 ] || usage "The text must have one to three lines"
for line in "${lines[@]}"; do
  [ -n "$line" ] && [ "${#line}" -le 9 ] || usage "Empty or too long line: '$line'"
done
font="$(fc-match -f '%{file}' 'Noto Sans CJK JP:bold')"
case "$font" in *NotoSansCJK*) ;; *) usage "Font Noto Sans CJK JP not found" ;; esac

args=(-regard-warnings -size 1200x630 xc:white
  '(' "$1" -trim +repage -resize 516x516 ')' -gravity West -geometry +42+0 -composite
  -gravity NorthWest -font "$font" -fill '#1f2328' -pointsize 88 -annotate +600+115 JibunDev
  -pointsize 58)
y=245
for line in "${lines[@]}"; do
  args+=(-annotate "+600+$y" "$line")
  y=$((y + 78))
done
args+=(-fill '#57606a' -pointsize 30 -annotate +600+505 jibundev.starship.jp -strip -depth 8 png:-)
convert "${args[@]}"
echo "$SCRIPT_NAME: Wrote a 1200x630 card." >&2
echo "Next: look at the image, then commit it; sites may keep showing the old card for a while." >&2
