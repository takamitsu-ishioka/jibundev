# jibundev_reality_observe.sh の中身。単独では実行しない。
import datetime, json, os, re, subprocess, sys
proj, ghost = sys.argv[1:]
REPO = {"jibundev": f"{proj}/jibundev", "llint": f"{proj}/llint", "platon": f"{proj}/platon", "ghost": ghost}
git = lambda r, *a: subprocess.run(["git", "-c", "core.quotepath=off", "-C", REPO[r], *a], check=True, capture_output=True, text=True).stdout.strip()
files = {r: git(r, "ls-files").splitlines() for r in REPO}
commit = {r: git(r, "rev-parse", "--short", "HEAD") + ("+未commit" if git(r, "status", "--porcelain", "--untracked-files=no") else "") for r in REPO}
ts = datetime.datetime.now().astimezone().isoformat(timespec="seconds")
out = []
# この道具自身は、ほかの部品の名前を含むだけで、呼び出してはいない
SELF = {"tools/jibundev_reality_observe.py", "tools/jibundev_reality_observe.sh", "tools/jibundev_model_render.py", "tools/jibundev_model_render.sh",
        "tools/jibundev_model_build.sh", "tools/jibundev_model_figure.py"}
def hits(r, path, pat):
    if path not in files[r]: return []
    with open(os.path.join(REPO[r], path), encoding="utf-8", errors="replace") as f:
        return [{"file": f"{r}/{path}", "line": n, "text": s.strip()[:300]} for n, s in enumerate(f, 1)
                if re.search(pat, re.sub(r"\s(#|//)\s.*$", "", s)) and not s.lstrip().startswith(("#", "//"))]   # 行末の注釈も呼び出しではない
def calls(pat, own):
    return [h for r in REPO if r != own for p in files[r] if p not in SELF and not p.startswith("tests/") and not p.endswith("replay_data.js") and (p.endswith((".sh", ".py", ".js")) or "/" + p in ("/Makefile", "/makefile") or p.startswith("bin/ghost"))
            for h in hits(r, p, pat) if not re.match(r'echo "(usage|example):|(echo|print)\b.*(>&2|file=sys\.stderr\))$', h["text"])]   # 使用例と、stderr への案内文は呼び出しではない
listed = lambda r, ps: [{"file": f"{r}/{p}"} for p in ps]
def add(path, value, text, ev=(), method=""):
    out.append({"ts": ts, "commits": commit, "path": path, "value": value, "text": text, "evidence": list(ev), "method": method})
J = "JibunDev"
parts = hits("jibundev", "linux/jibundev_env_build.sh", r"^get_part \w+ ")
add(J, "", "Claude Code に憲法・判例・道具を足した環境と、" + ("一緒に入る" if len(parts) == 3 else "別のリポジトリにある") + " 3 つの部品（LLint・Ghost・PLATON）", method="4 つのリポジトリ: " + "、".join(f"{r} {c}" for r, c in commit.items()))
wm = [p for p in files["jibundev"] if p.endswith((".wm", ".wm.jsonl"))]
def signed(p):   # 署名の無い .wm は案。正本ではない
    with open(os.path.join(REPO["jibundev"], p), encoding="utf-8") as f: s = f.read()
    return bool(re.search(r'"signed_by": *"[^"]+"', s) if p.endswith(".jsonl") else re.search(r'\(WM\s+\("[^"]*"\)\s+\("[^"]*"\)\s+\("[^"]+"\)', s))   # S 式は (WM (名前) (提案者) (署名者) ...)
ok = [p for p in wm if signed(p)]
con = hits("jibundev", "constitution/CLAUDE.md", r"^あなたの?は?、")[:1] or listed("jibundev", [p for p in files["jibundev"] if p == "constitution/CLAUDE.md"])
add(f"{J}/世界モデル", "", "jibundev リポジトリの憲法と判例", con)
gen = [p for p in files["jibundev"] if re.match(r"constitution/.*_md_(render|build)\.(sh|py)$", p)]   # .wm から CLAUDE.md を作る道具
add(f"{J}/世界モデル/正本の形式", ".wm" if ok and gen else "Markdown", f"jibundev にある .wm のファイル: {len(wm)}（うち署名あり: {len(ok)}）。.wm から CLAUDE.md を作る道具: {len(gen)}。Claude Code が読むのは CLAUDE.md", listed("jibundev", wm) or con, "git ls-files で拡張子を数え、署名者の欄を見た")
pre = [p for p in files["jibundev"] if re.match(r"precedents/\d+_.*(?<!\.en)\.md$", p)]
add(f"{J}/世界モデル/判例", "ある" if pre else "ない", f"判例は {len(pre)} 件", listed("jibundev", pre))
add(f"{J}/LLint", "", "文の食い違いを調べる道具と、憲法の行をヒトが認める画面", listed("llint", ["README.md"]))
chk = [p for p in ("bin/llint_meaning_check.sh", "bin/llint_contradiction_find.sh", "bin/llint_document_check.sh") if p in files["llint"]]
add(f"{J}/LLint/検査の部品", "ある" if chk else "ない", "部品があることだけを見た。検出の能力は見ていない", listed("llint", chk))
c = calls(r"(?i)(?<![a-z])llint(?![a-z])", "llint")
sign = [h for h in c if h["file"].startswith("jibundev/constitution/constitution_review")]   # 憲法の 1 行ずつの署名
strict = hits("ghost", "bin/ghost_ask.sh", r'^if \[ ! -e "\$persona_dir/llint_issue\.json" \]')   # 発行していない写しでは答えない
gate = [h for h in c if h["file"] == "ghost/bin/ghost_ask.sh"]   # 発行した写しを確かめ、答えを照らす
me = [h for h in c if h["file"].startswith(("jibundev/constitution/", "jibundev/bin/jibundev_ghost_ask", "jibundev/linux/")) and not h["file"].endswith("_test.sh")]   # 署名・眺める・選ぶ・写しの発行・設置
rest = [h for h in c if h not in me and h not in gate and not h["file"].endswith("_test.sh")]
start = hits("jibundev", "linux/jibundev_env_build.sh", r"claude_start_hook_add\.sh")   # 始めるときに、認めた憲法のままかを確かめる
add(f"{J}/LLint/ほかの部品との間", "入っていない" if not c else "呼び出しあり（要確認）" if rest or not (sign and gate and strict) else "憲法の署名と Ghost に入る",
    "Ghost は、LLint が発行した写しでしか答えない。Claude Code は憲法を直接読む" + ("が、会話を始めるたびに、ヒトが認めたままかを確かめる（違えば知らせる。止めはしない）" if start else "") + "。憲法の行を認める・選ぶ画面も LLint のもの",
    sign + gate + start, f"*.sh・*.py・*.js（PLATON が作る replay_data.js を除く）・Makefile・bin/ghost* を検索した。llint の語がある行: {len(c)}（うち、知らない使い方: {len(rest)}）")
g = [p for p in ("bin/llint_review.sh", "bin/llint_view.sh", "bin/llint_choice_review.sh") if p in files["llint"]]   # WorldModelExplorer: 命題を 1 行ずつ認める画面
add(f"{J}/LLint/WorldModelExplorer", "ある" if len(g) == 3 else "ない", "憲法の行をヒトが 1 行ずつ認めるか直す画面。眺めるだけの画面と、自分の文と作者の新しい文から選ぶ画面もある" if len(g) == 3 and sign else "命題を 1 行ずつ読む画面の有無", listed("llint", g) + sign)
ASK, SYNC = "bin/ghost_ask.sh", "bin/ghost_persona_sync.sh"
LAN, FILTER = "lan/bin/platon_lan_entry.sh", "scripts/platon_unix_filter.sh"   # 外部の主体の入口は PLATON にある
W = f"{J}/Ghost/世界モデルへの道"
add(f"{J}/Ghost", "", "届いた質問に、読み取り専用の Claude が答える", hits("ghost", ASK, r"^claude -p"))
n = [h for p in files["ghost"] if p.startswith(("bin/", "codex/")) for h in hits("ghost", p, r"^\s*(AuthenticationMethods none|PermitEmptyPasswords yes)")]
e = hits("ghost", ASK, r'"\$asker_name" == "\$\(id -un\)"') + hits("ghost", ASK, r'^question="\$\(cat\)"')
if n: add(f"{J}/Ghost/相手", "LAN の誰でも（login 不要）", "Ghost に、鍵もパスワードも求めない入口がある", n)
else: add(f"{J}/Ghost/相手", "内部の情報処理主体" if len(e) == 2 else "不明", "Ghost に直接聞けるのは、ログインしているユーザーだけ。名前はログインの名前で、自己申告はできない。鍵もパスワードも求めない入口は Ghost に無い（PLATON にある）", e, "ghost の bin/・codex/ で AuthenticationMethods none・PermitEmptyPasswords yes を検索した")
add(W, "", "質問 → ghost_ask.sh → 憲法の写しを読んだ Claude", e[1:])
add(f"{W}/入口", "Ghost に直接" if len(e) == 2 else "不明", "ログインしているユーザーの質問を stdin で受け取る。名前は自己申告できない", e)
l = [h for r, p in (("ghost", ASK), ("ghost", SYNC), ("platon", LAN), ("platon", FILTER)) for h in hits(r, p, r"(?i)(?<![a-z])llint(?![a-z])")]
add(f"{W}/LLint の検査", ("通る" if strict else "LLint が発行した写しなら通る") if any("llint_answer_check.sh" in h["text"] for h in l) and any("llint_cache_check.sh" in h["text"] for h in l) else "呼び出しあり（要確認）" if l else "通らない", "答える前に写しを確かめ、答えた後に憲法と照らす。" + ("発行していない写しでは答えない。" if strict else "ほかの写しでは「照らしていない」と知らせる。") + f"道の上の 4 ファイルで、注釈以外に llint の語がある行: {len(l)}", l, f"ghost の {ASK}・{SYNC}、platon の {LAN}・{FILTER} を検索した")
r = hits("ghost", ASK, r'cat "\$persona_dir/CLAUDE\.md"|--add-dir "\$persona_dir"')
if r: add(f"{W}/読むもの", "LLint が発行した写し" if strict else "~/.claude の写し", "憲法を指示に足し、写しの全体を読めるようにする", r)
s = hits("ghost", SYNC, r"(?i)redactions")
if s: add(f"{W}/伏せ字の検査", "~/.claude の写しだけ" if strict else "通る", "~/.claude の写しを作るとき、ヒトが決めた伏せ字表を当てる。LLint が発行するまで、Ghost はその写しでは答えない" if strict else "写しを作るとき、ヒトが決めた伏せ字表を当てる", s[:3])
w = hits("ghost", ASK, r'--tools "Read,Grep,Glob"')
if w: add(f"{W}/書き込み", "できない", "使える道具は Read・Grep・Glob だけ", w)
x = hits("platon", "scripts/platon_unix_filter.sh", r'^exec "\$2" "ext-')
b = hits("platon", "scripts/build.py", r"json\.loads\(source|build\(Path")
q = hits("platon", "scripts/platon_file_interface.sh", r'^exec .*platon_unix_filter\.sh') if x else []   # ファイルで受けた質問を Ghost に渡す行
both = "PlatonUnixFilter は stdin、PlatonFileInterface はファイルの URI で質問を受け、どちらも Ghost に渡す" if q else "PlatonFileInterface は、どこにもつながっていない"
add(f"{J}/PLATON", "", "JSON から静的な再生ページを作る道具" + ("と、質問を Ghost に渡す口" if x else ""), listed("platon", ["README.md"]))
F = f"{J}/PLATON/PlatonFileInterface"
add(F, "", "JSON のファイルから再生ページの ZIP を作る" + ("。質問のファイルの URI を受け、答えのファイルを返す" if q else ""), b + q)
add(f"{F}/向き", "受けと出しの両方" if b and q else "出すだけ" if b else "不明", "再生ページを作って見せる。" + ("質問のファイルの URI を受け、答えのファイルを置いて URI を返す。開くのは、この PC の受け渡しフォルダーの中だけ" if q else "ファイルで届いた質問を Ghost に渡す行が無い"), b + q)
add(f"{F}/対話の再生", "ある" if b else "不明", "対話を編集した JSON を渡すと、ページの ZIP ができる", b)
y = hits("platon", LAN, r'exec "\$FILTER"')
add(f"{J}/PLATON/相手", ("内部または外部の情報処理主体" if x and y else "ページを見るヒトと、stdin で質問する主体" if x else "ページを見るヒト") if b else "不明",
    "ページを見るヒト、stdin で質問する主体、LAN から SSH で質問する主体。LAN の入口は platon_unix_filter.sh を通る" if y else "LAN の SSH の入口が PLATON に無い", b + x + y)
add(f"{J}/PLATON/内側の相手", "Ghost だけ" if x else "つながっていない", "platon_unix_filter.sh が、質問を Ghost に渡す。" + both if x else "PLATON から Ghost を呼ぶ行が無い", x + q)
u = [(r, p) for r in REPO for p in files[r] if os.path.basename(p).startswith("platon_unix_filter")]
add(f"{J}/PLATON/PlatonUnixFilter", "ある" if u else "ない", f"platon_unix_filter という名前のファイル: {len(u)}", [{"file": f"{r}/{p}"} for r, p in u], "4 つのリポジトリの git ls-files で名前を探した")
add(f"{J}/PLATON/ほかの層との接続", "ある" if x and q else "一部だけある" if x else "ない", both if x else "PLATON から Ghost を呼ぶ行が無い", x + q)
i = hits("jibundev", "linux/jibundev_env_build.sh", r"^IMPORT_LINE=|IMPORT_LINE\" >>")
t = [p for p in files["jibundev"] if re.match(r"bin/.*\.sh$", p)]
add(f"{J}/実行環境", "", "インストールすると入るもの", listed("jibundev", ["linux/jibundev_env_build.sh"]))
add(f"{J}/実行環境/憲法の読み込み", "Claude Code が読む", "~/.claude/CLAUDE.md に、憲法を読み込む行を足す", i)
mi = hits("jibundev", "linux/jibundev_env_build.sh", r"constitution_mine_update\.sh")
if mi: add(f"{J}/実行環境/利用者の憲法", "作者の憲法と別に持てる", "利用者が直した憲法は constitution/_mine/ に置き、作者の更新を 1 行ずつ取り込む。両方が変えた行は、利用者が選ぶ", mi)
up = hits("jibundev", "windows/JibunDev_install.cmd", r"jibundev_update\.sh")
if up: add(f"{J}/実行環境/更新", "利用者が直したところを残す", "JibunDev_install.cmd をもう一度動かすと最新版になる。利用者が直した道具と憲法は残る", up)
add(f"{J}/実行環境/一緒に入る部品", "、".join(h["text"].split()[1] for h in parts) or "なし", "それぞれのリポジトリのまま、隣のフォルダーに置く。LAN への公開はしない", parts)
add(f"{J}/実行環境/標準の道具", f"{len(t)} 個", "PATH に入るスクリプト", listed("jibundev", t))
for o in out: print(json.dumps(o, ensure_ascii=False))
print(f"jibundev_reality_observe: {len(out)} observations. Next: append them to observations.jsonl", file=sys.stderr)
