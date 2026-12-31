#!/usr/bin/env bash
# 公開用の Ghost のサーバーで、侵入の兆しを見張り、作者に ntfy で知らせる。systemd のタイマーが毎分流す。
# 前回からの差を見る:
#   - 初めて見る IP からの SSH ログイン成功（同じ所から何度入っても一度きり。新しい所からは必ず知らせる）
#   - 想定外の listen ポート（既知の集合の外に口が開いた）
#   - ghost/.env（ANTHROPIC_API_KEY）の中身の変化（sha256 の変化）
# 状態は <state_dir> に置く。root で動く（認証ログ・ss・.env を読むため）。知らせは ghost 利用者として送る。
# 既製品(fail2ban)を使わず自作する（安全保障戦略 2: 標準を避けて自作し、攻撃者の使い回しを効かなくする）。
# 初回は基準を作るだけで知らせない（過去のログインの IP を既知に取り込み、あふれさせない）。
set -euo pipefail

BASENAME="$(basename "$0")"
usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <state_dir> <ntfy_send> <env_file> <known_ports>"
    echo "example: $BASENAME /home/ghost/_attack_watch /home/ghost/bin/ntfy/ntfy_notification_send.sh /home/ghost/ghost/.env '22 53 80 443 2019 8787'"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}
if [ "$#" -ne 4 ]; then usage "Wrong number of arguments"; exit 1; fi
STATE="$1"; NTFY="$2"; ENVFILE="$3"; KNOWN="$4"
[ -x "$NTFY" ] || { usage "cannot run ntfy: $NTFY"; exit 1; }
mkdir -p "$STATE"
touch "$STATE/known_ips"

# ghost 利用者として知らせる（ntfy の .env は ghost の家にある）。stderr にも残す。
tell() { echo "$(date '+%F %T') ALERT: $1" >&2; sudo -u ghost -H "$NTFY" "$1" >/dev/null 2>&1 || true; }

first_run=0
[ -e "$STATE/.started" ] || first_run=1

# 1) 初めて見る IP からの SSH ログイン成功
hits="$(journalctl --cursor-file="$STATE/journal.cursor" _COMM=sshd -o cat 2>/dev/null \
        | grep -E 'Accepted (publickey|password|keyboard-interactive)' || true)"
new_from=""
if [ -n "$hits" ]; then
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    pair="$(printf '%s' "$line" | sed -E 's/.*Accepted [a-z-]+ for ([^ ]+) from ([0-9.]+).*/\1@\2/')"
    ip="${pair##*@}"
    [ -n "$ip" ] && [ "$ip" != "$pair" ] || continue
    if ! grep -qxF "$ip" "$STATE/known_ips"; then
      printf '%s\n' "$ip" >> "$STATE/known_ips"
      case " $new_from " in *" $pair "*) ;; *) new_from="$new_from $pair" ;; esac
    fi
  done <<EOF
$hits
EOF
fi
if [ "$first_run" -eq 0 ] && [ -n "$new_from" ]; then
  tell "Ghost サーバーに新しい所からのSSHログイン:${new_from}。心当たりが無ければ確認してください。"
fi

# 2) 想定外の公開 listen ポート。127.0.0.1/[::1] の loopback は無視する（Caddy の裏で動く入口はここで待つ。外からは届かない）。
#    脅威は、外から届く公開ポート（0.0.0.0 等）が勝手に開くこと。loopback の裏口は、外から届かないので見張らない。
now_ports="$(ss -ltnH 2>/dev/null | awk '$4 !~ /^127\./ && $4 !~ /^\[::1\]/ {print $4}' | sed 's/.*://' | sort -un | tr '\n' ' ' | sed 's/ *$//')"
extra=""
for p in $now_ports; do case " $KNOWN " in *" $p "*) ;; *) extra="$extra $p" ;; esac; done
if [ "$first_run" -eq 0 ] && [ -n "$extra" ]; then
  tell "Ghost サーバーに想定外の listen ポートが開きました:${extra}（既知:${KNOWN}）。"
fi

# 3) ghost/.env（API キー）の中身の変化
if [ -r "$ENVFILE" ]; then
  cur="$(sha256sum <"$ENVFILE" | cut -d' ' -f1)"
  if [ -e "$STATE/env.sha" ]; then
    old="$(cat "$STATE/env.sha")"
    if [ "$first_run" -eq 0 ] && [ "$cur" != "$old" ]; then
      tell "Ghost サーバーの ghost/.env（API キー）が変わりました。身に覚えが無ければ、キーを失効させてください。"
    fi
  fi
  printf '%s' "$cur" > "$STATE/env.sha"
fi

touch "$STATE/.started"
