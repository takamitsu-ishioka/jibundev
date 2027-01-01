#!/bin/bash
# 公開用の Ghost のサーバー（Ubuntu 24.04）を、この PC から SSH で組み立てる。何度流しても同じ状態になる。
# サーバーには利用者 ghost を作り、その家に次を置く:
#   ghost/ platon/ llint/   GitHub の公開リポジトリの clone（毎回 pull する）
#   constitution/           LLint が発行した憲法の写し（この PC の <constitution_copy_dir> から送る。llint_bin は llint/bin を指す）
#   material/               資料（tools/ghost_material_build.sh でこの PC で作って送る。毎回作り直す）
#   material_first/         そのうち、Ghost に初めから渡す入口の文書だけ（紹介・始め方・作ったひと・docs/）。残りは棚にある
#   shelf.jsonl             公開の棚: 作者の公開済みの記事と文書（<shelf_file>）。Ghost が自分で探して読む
#   conversations/          問答の記録（サーバーにだけある。不変の一次情報）
#   bin/ntfy/               作者への知らせ（ntfy_notification_send.sh を送る。.env はヒトが書く）
# https は Caddy が受け、127.0.0.1:<api_port> の入口（PLATON の platon_web_serve.sh）へ渡す。入口は systemd で動かす。
# ghost/.env（ANTHROPIC_API_KEY）と bin/ntfy/.env は、ヒトがサーバーで書く。無ければ入口は起動しない。
set -euo pipefail

BASENAME="$(basename "$0")"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <ssh_target> <ssh_key> <domain> <api_port> <constitution_copy_dir> <note_articles_dir> <ntfy_dir> <shelf_file>"
    echo "example: $BASENAME jibundev-ghost ~/.ssh/id_ed25519_jibundev_ghost jibundev.ghost.starship.jp 8787 ~/.ghost_constitution ~/note-article-manager/articles ~/bin/ntfy ~/projects/ask-author/_shelf.jsonl"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 8 ]; then
  usage "Wrong number of arguments"
  exit 1
fi
target="$1"; key="$2"; domain="$3"; api_port="$4"; copy_dir="$5"; notes_dir="$6"; ntfy_dir="$7"; shelf="$8"
[ -r "$key" ] || { usage "cannot read ssh key: $key"; exit 1; }
[[ "$domain" =~ ^[a-z0-9.-]+$ ]] || { usage "bad domain: $domain"; exit 1; }
[[ "$api_port" =~ ^[0-9]+$ ]] || { usage "bad port: $api_port"; exit 1; }
[ -r "$copy_dir/llint_issue.json" ] || { usage "no LLint copy in: $copy_dir"; exit 1; }
[ -d "$notes_dir" ] || { usage "not a directory: $notes_dir"; exit 1; }
[ -x "$ntfy_dir/ntfy_notification_send.sh" ] || { usage "no ntfy_notification_send.sh in: $ntfy_dir"; exit 1; }
[ -s "$shelf" ] || { usage "no shelf: $shelf"; exit 1; }
# 憲法の正本と、そこから作ったファイルと、送る写しが、ズレていないか。ズレていれば、サーバーに触る前に止まる
# （2026-12-31 に、12-19 の古い写しを送っていた。2027-01-02 に気づいた）
C="$REPO_DIR/constitution"; fresh="$REPO_DIR/../llint/bin/llint_cache_fresh_check.sh"
[ -x "$fresh" ] || { echo "$BASENAME: not installed: $fresh" >&2; echo "Next: update llint (git pull)" >&2; exit 1; }
"$C/constitution_check.sh" "$C" text
"$fresh" "$copy_dir" "$C/CLAUDE.md" "$C/constitution.wm.jsonl" >&2 \
  || { echo "$BASENAME: nothing was sent. Next: issue the copy in $copy_dir again, then rerun" >&2; exit 1; }

{
  echo "== $BASENAME"
  echo "   server      : $target (key $key)"
  echo "   https       : https://$domain/ -> 127.0.0.1:$api_port"
  echo "   constitution: $copy_dir"
  echo "   material    : built now from $REPO_DIR and $notes_dir"
  echo "   shelf       : $shelf ($(wc -l <"$shelf") documents)"
  echo "   page origin : https://jibundev.starship.jp (limits 10 per person, 30 in all, per day)"
} >&2

SSH=(ssh -i "$key" -o ConnectTimeout=15 "$target")
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT

# 1. パッケージと利用者と clone
"${SSH[@]}" bash -s <<'E'
set -euo pipefail
if ! command -v caddy >/dev/null || ! command -v pip3 >/dev/null; then
  sudo DEBIAN_FRONTEND=noninteractive apt-get -qq update
  sudo DEBIAN_FRONTEND=noninteractive apt-get -qq install -y caddy python3-pip git rsync >/dev/null
fi
id ghost >/dev/null 2>&1 || sudo useradd -m -s /usr/sbin/nologin ghost
for r in ghost platon llint; do
  if sudo test -d /home/ghost/$r/.git; then sudo -u ghost git -C /home/ghost/$r pull -q --ff-only
  else sudo -u ghost git clone -q https://github.com/takamitsu-ishioka/$r.git /home/ghost/$r; fi
done
sudo -u ghost mkdir -p /home/ghost/conversations /home/ghost/bin/ntfy
sudo chmod 700 /home/ghost/conversations
if ! sudo test -d /home/ghost/ghost/_pylib/anthropic; then
  sudo -u ghost python3 -m pip install -q --target /home/ghost/ghost/_pylib anthropic==2.23.0
fi
E

# 2. 資料・憲法の写し・知らせの道具を送る（受け口は ubuntu の書ける所、そこから ghost へ移す）
"$REPO_DIR/tools/ghost_material_build.sh" "$notes_dir" "$W/material"
mkdir -p "$W/constitution" "$W/ntfy" "$W/material_first"
cp -r "$W"/material/{index.md,start.md,author.md,docs} "$W/material_first/"
cp "$shelf" "$W/shelf.jsonl"
cp "$copy_dir"/CLAUDE.md "$copy_dir"/llint_issue.json "$copy_dir"/*.jsonl "$W/constitution/"
cp "$ntfy_dir/ntfy_notification_send.sh" "$W/ntfy/"
[ -f "$ntfy_dir/.env.template" ] && cp "$ntfy_dir/.env.template" "$W/ntfy/"
mkdir -p "$W/sbin"
cp "$REPO_DIR/tools/ghost_attack_watch.sh" "$W/sbin/"
rsync -a --delete -e "ssh -i $key" "$W/" "$target:ghost_in/"

# 3. 置き換え、Caddy と systemd を設定して、起動できるなら起動する
"${SSH[@]}" DOMAIN="$domain" PORT="$api_port" bash -s <<'E'
set -euo pipefail
G=/home/ghost
sudo rsync -a --delete ~/ghost_in/material/ $G/material/
sudo rsync -a --delete ~/ghost_in/material_first/ $G/material_first/
sudo install -o ghost -g ghost -m 600 ~/ghost_in/shelf.jsonl $G/shelf.jsonl.new && sudo mv $G/shelf.jsonl.new $G/shelf.jsonl
sudo rsync -a --delete ~/ghost_in/constitution/ $G/constitution/
sudo ln -sfn $G/llint/bin $G/constitution/llint_bin
sudo rsync -a ~/ghost_in/ntfy/ $G/bin/ntfy/
sudo chown -R ghost:ghost $G/material $G/material_first $G/constitution $G/bin
sudo install -o root -g root -m 0755 ~/ghost_in/sbin/ghost_attack_watch.sh /usr/local/sbin/ghost_attack_watch.sh
rm -rf ~/ghost_in

# のろい接続を待ち続けない（小さなサーバーが、黙った接続で埋まるのを防ぐ）。
# 要求ごとの記録（訪問者の IP が入る）は書かない。ページで「IP は保存しない」と約束しているため。証明書などの記録は残す
# Caddy は conf.d 方式。本体は全体の設定と site ファイルの読み込みだけ。各サービス（古い ghost と新しい ask front）が自分の site ファイルを置く。
sudo mkdir -p /etc/caddy/sites
printf '{\n\tlog default {\n\t\texclude http.log.error http.log.access\n\t}\n\tservers {\n\t\ttimeouts {\n\t\t\tread_header 10s\n\t\t\tread_body 10s\n\t\t}\n\t}\n}\n\nimport /etc/caddy/sites/*.caddy\n' | sudo tee /etc/caddy/Caddyfile >/dev/null
printf '%s {\n\trequest_body {\n\t\tmax_size 16KB\n\t}\n\treverse_proxy 127.0.0.1:%s\n}\n' "$DOMAIN" "$PORT" | sudo tee /etc/caddy/sites/ghost.caddy >/dev/null
sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile 2>&1 | tail -1 >&2
sudo systemctl reload-or-restart caddy

sudo tee /etc/systemd/system/ghost-entrance.service >/dev/null <<U
[Unit]
Description=JibunDev Ghost entrance (PLATON platon_web_serve -> Ghost ghost_shelf_answer)
After=network-online.target
ConditionPathExists=$G/ghost/.env

[Service]
User=ghost
WorkingDirectory=$G
ExecStart=$G/platon/scripts/platon_web_serve.sh $PORT https://jibundev.starship.jp 10 30 $G/bin/ntfy/ntfy_notification_send.sh $G/ghost/bin/ghost_shelf_answer.sh $G/constitution $G/material_first $G/shelf.jsonl claude-sonnet-5-5 $G/conversations
Restart=on-failure
RestartSec=10
NoNewPrivileges=true
ProtectSystem=strict
ReadWritePaths=$G/conversations
PrivateTmp=true
TasksMax=100
# メモリーが足りないときは、答えている 1 件だけが止まる。入口まで止めると、回数の数え直しになる
OOMPolicy=continue

[Install]
WantedBy=multi-user.target
U
sudo systemctl daemon-reload
sudo systemctl enable -q ghost-entrance
if sudo test -r $G/ghost/.env; then
  sudo systemctl restart ghost-entrance
  echo "entrance: restarted" >&2
else
  echo "entrance: not started (no $G/ghost/.env yet)" >&2
fi
sudo -u ghost $G/constitution/llint_bin/llint_cache_check.sh $G/constitution >&2 || echo "LLINT CHECK FAILED" >&2

# 侵入の見張り（自作、fail2ban は使わない）。冪等: 無ければ入れ、状態が無ければ基準を作る（過去 IP を学習、知らせない）
WATCH_ARGS="/var/lib/ghost_attack_watch $G/bin/ntfy/ntfy_notification_send.sh $G/ghost/.env \"22 53 80 443 2019 $PORT\""
sudo tee /etc/systemd/system/ghost-attack-watch.service >/dev/null <<U
[Unit]
Description=Ghost server intrusion watch (self-made)
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/ghost_attack_watch.sh $WATCH_ARGS
U
sudo tee /etc/systemd/system/ghost-attack-watch.timer >/dev/null <<U
[Unit]
Description=Run the Ghost intrusion watch every minute
[Timer]
OnBootSec=2min
OnUnitActiveSec=60s
AccuracySec=10s
[Install]
WantedBy=timers.target
U
sudo mkdir -p /var/lib/ghost_attack_watch
sudo test -e /var/lib/ghost_attack_watch/.started || sudo bash -c "/usr/local/sbin/ghost_attack_watch.sh $WATCH_ARGS" || true
sudo systemctl daemon-reload
sudo systemctl enable -q --now ghost-attack-watch.timer
echo "attack-watch: on" >&2
E

echo "$BASENAME: OK." >&2
echo "Next: if not done yet, write /home/ghost/ghost/.env (ANTHROPIC_API_KEY) and /home/ghost/bin/ntfy/.env on the server as a human, then run this again" >&2
