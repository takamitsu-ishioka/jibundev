#!/bin/bash
# 論文の原稿（<draft_md>）の版を、git の履歴から新しい順に並べた Markdown を stdout に出す。
# 各版は、その commit の時点の原稿を GitHub で開くリンクにする。<submitted_commit> の版には「投稿した版」の印を付ける。
# 出力は二次情報。版が増えたら、実行し直して paper/versions.md（ja）・paper/versions.en.md（en）を作り直す。
# 例: tools/paper_versions_build.sh paper/draft.md 87a7dba ja > paper/versions.md
set -euo pipefail

BASENAME="$(basename "$0")"
REPO_URL="https://github.com/takamitsu-ishioka/jibundev"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <draft_md> <submitted_commit> <ja|en>"
    echo "example: $BASENAME paper/draft.md 87a7dba ja > paper/versions.md"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 3 ]; then
  usage "Wrong number of arguments"
  exit 1
fi
DRAFT="$1"; SUBMITTED="$2"; LANG_OUT="$3"
case "$LANG_OUT" in ja|en) ;; *) usage "Language must be ja or en: $LANG_OUT"; exit 1 ;; esac
if ! git ls-files --error-unmatch "$DRAFT" >/dev/null 2>&1; then
  echo "$BASENAME: not tracked by git: $DRAFT" >&2
  echo "$BASENAME: Next: run it from the repository root with a tracked path, e.g. paper/draft.md" >&2
  exit 1
fi
SUBMITTED_FULL="$(git rev-parse --verify --quiet "$SUBMITTED^{commit}")" || {
  echo "$BASENAME: unknown commit: $SUBMITTED" >&2
  echo "$BASENAME: Next: give the commit of the submitted version (see paper/README.md)" >&2
  exit 1
}

if [ "$LANG_OUT" = ja ]; then
  echo "[English](versions.en.md)"
  echo
  echo "# 論文の版"
  echo
  echo "「世界モデルを核とする知的生産支援環境 JibunDev ―― ボトムアップに自生した 4 層構造」の原稿の版を、新しい順に並べています。いちばん上が最新版です。原稿は、投稿するかどうかにかかわらず、常にその時点の最新版にしています。"
  echo
  echo "**投稿した版**は、2026-12-15 に論文誌デジタルプラクティス（情報処理学会）へ投稿した版です（査読中）。それより上は、その後に直した版です。"
  echo
  echo "| 日時 | 版 | 変えたこと |"
  echo "|---|---|---|"
else
  echo "[日本語](versions.md)"
  echo
  echo "# Versions of the Paper"
  echo
  echo "The versions of the manuscript \"JibunDev, an Intellectual Production Support Environment Centered on a World Model: A Four-Layer Structure That Emerged Bottom-Up\", newest first. The top one is the latest. The manuscript is always kept at its latest version, whether or not it is submitted. The manuscript and the change notes are in Japanese."
  echo
  echo "**Submitted** marks the version submitted to the journal Digital Practice (Information Processing Society of Japan) on 2026-12-15 (under review). The versions above it were revised afterward."
  echo
  echo "| Date | Version | What changed (in Japanese) |"
  echo "|---|---|---|"
fi

n=0
while IFS=$'\t' read -r full short date subject; do
  n=$((n + 1))
  label="\`$short\`"
  [ "$n" -eq 1 ] && { [ "$LANG_OUT" = ja ] && label="$label **最新版**" || label="$label **Latest**"; }
  [ "$full" = "$SUBMITTED_FULL" ] && { [ "$LANG_OUT" = ja ] && label="$label **投稿した版**" || label="$label **Submitted**"; }
  subject="${subject//|/\\|}"
  echo "| $date | [$label]($REPO_URL/blob/$full/$DRAFT) | $subject |"
done < <(git log --follow --format='%H%x09%h%x09%ad%x09%s' --date=format:'%Y-%m-%d %H:%M' -- "$DRAFT")

echo
if [ "$LANG_OUT" = ja ]; then
  echo "<small>この一覧は、git の履歴から \`tools/paper_versions_build.sh\` で作っています。</small>"
else
  echo "<small>This list is generated from the git history by \`tools/paper_versions_build.sh\`.</small>"
fi

echo "$BASENAME: listed $n versions of $DRAFT ($LANG_OUT)" >&2
echo "$BASENAME: Next: write it to paper/versions.md or paper/versions.en.md and link it from the top page" >&2
