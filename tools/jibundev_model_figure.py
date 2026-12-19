# jibundev_model_render.py が使う、概念図の部品。単独では実行しない。
import html, os, re, sys
h = html.escape
DEFS = '<defs><marker id="h" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path class="head" d="M0 0L10 5L0 10z"/></marker></defs>'
def ideal_svg(root):   # 解説ページの同心円をそのまま使う
    with open(os.path.join(root, "takamitsu-ishioka.github.io/systems/index.html"), encoding="utf-8") as f:
        m = re.search(r"<svg.*?</svg>", f.read(), re.S)
    if not m: sys.exit("jibundev_model_figure: no <svg> in systems/index.html. Next: check the page")
    return m.group(0)
def reality_svg(R, ID):   # 箱の文字も、線を引くかどうかも、観測の値から決める
    J = "JibunDev"; W = f"{J}/Ghost/世界モデルへの道"
    val = lambda p: R.get(p, {}).get("value")
    link = lambda p, t: f'<a href="#{ID[p]}">{t}</a>' if p in ID else t
    small = lambda x, y, t, a="middle": f'<text x="{x}" y="{y}" text-anchor="{a}" font-size="11" class="small">{h(t)}</text>'
    arrow = lambda d, both=False: f'<path class="arrow" d="{d}"{" marker-start=" + chr(34) + "url(#h)" + chr(34) if both else ""} marker-end="url(#h)"/>'
    def box(p, x, y, label, sub, cls, alone=False):   # alone: どこにもつながっていない
        dash = ' stroke-dasharray="5 4"' if alone else ""
        return link(p, f'<rect class="{cls}" x="{x}" y="{y}" width="140" height="46" rx="8"{dash}/><text x="{x+70}" y="{y+20}" text-anchor="middle" font-size="14" font-weight="bold">{h(label)}</text>' + small(x + 70, y + 37, sub))
    o = ['<svg viewBox="0 0 360 420" role="img" aria-labelledby="t" xmlns="http://www.w3.org/2000/svg"><title id="t">JibunDev の現実</title>', DEFS]
    o.append(link(f"{J}/世界モデル", '<ellipse class="ring ring-k" cx="92" cy="50" rx="86" ry="40"/><text x="92" y="47" text-anchor="middle" font-size="14" font-weight="bold">世界モデル</text>'
             + small(92, 65, f'憲法と判例（{val(J + "/世界モデル/正本の形式") or "?"}）')))
    ll = val(f"{J}/LLint/ほかの部品との間")
    gate = ll == "憲法の署名と Ghost に入る"; sign = gate or ll == "憲法の署名のときだけ入る"
    state = "署名の画面と、Ghost の検査" if gate else "署名のときだけ動く" if sign else "単独で動く" if ll == "入っていない" else "接続は要確認"
    if val(f"{J}/LLint/WorldModelExplorer") == "ある":   # 画面は LLint の中にある部品
        o.append(link(f"{J}/LLint", f'<rect class="ring ring-l" x="206" y="4" width="150" height="92" rx="8"{"" if sign else " stroke-dasharray=" + chr(34) + "5 4" + chr(34)}/><text x="281" y="22" text-anchor="middle" font-size="14" font-weight="bold">LLint</text>' + small(281, 38, state)))
        o.append(link(f"{J}/LLint/WorldModelExplorer", '<rect class="actor" x="214" y="46" width="134" height="42" rx="6"/><text x="281" y="64" text-anchor="middle" font-size="11.5" font-weight="bold">WorldModelExplorer</text>' + small(281, 80, "ヒトが 1 行ずつ認める")))
    else: o.append(box(f"{J}/LLint", 211, 27, "LLint", state, "ring ring-l", not sign))
    if sign: o.append(arrow("M205 50H182"))
    if gate: o.append(arrow("M290 98V148") + small(298, 127, "発行・検査", "start"))
    if val(f"{J}/実行環境/憲法の読み込み"):
        o.append(arrow("M90 90V148") + small(82, 124, "そのまま読む", "end"))
    if val(f"{W}/読むもの") == "~/.claude の写し":   # LLint を通らない道
        o.append(arrow("M155 82L240 148") + small(*((206, 140) if gate else (212, 112)), "伏せ字を当てた写し" if val(f"{W}/伏せ字の検査") == "通る" else "写しを読む", "end" if gate else "start"))
    o.append(box(f"{J}/実行環境", 20, 152, "Claude Code", f'標準の道具 {val(J + "/実行環境/標準の道具") or "?"}', "actor"))
    o.append(box(f"{J}/Ghost", 200, 152, "Ghost", "読み取り専用の Claude", "ring ring-g"))
    o.append(arrow("M90 202V244", True) + '<rect class="actor" x="20" y="248" width="140" height="34" rx="8"/><text x="90" y="270" text-anchor="middle" font-size="14">ヒト</text>')
    if val(f"{W}/入口") == "Ghost に直接":
        o.append(box(f"{W}/入口", 20, 344, "内部の主体", "ヒト・AI・プログラム", "actor") + arrow("M164 367H180V175H196", True) + small(172, 320, "Ghost に直接", "end"))
    joined = val(f"{J}/PLATON/内側の相手") == "Ghost だけ"
    o.append(box(f"{J}/PLATON", 200, 248, "PLATON", "質問の口と、対話の再生", "ring ring-p", not joined))
    if joined: o.append(arrow("M270 202V244", True))
    who = val(f"{J}/PLATON/相手") or "?"
    o.append(box(f"{J}/PLATON/相手", 200, 344, "内部または外部" if who == "内部または外部の情報処理主体" else who[:10], "PLATON 経由の主体", "actor") + arrow("M270 298V340", True))
    return "".join(o) + "</svg>"
def figure(svg, key):   # 同じ図を各ページに置くので、id が重ならないようにする
    svg = re.sub(r'\bid="(\w+)"', lambda m: f'id="{key}{m[1]}"', svg)
    svg = re.sub(r'url\(#(\w+)\)', lambda m: f'url(#{key}{m[1]})', svg)
    svg = re.sub(r'aria-labelledby="([^"]*)"', lambda m: 'aria-labelledby="' + " ".join(key + i for i in m[1].split()) + '"', svg)
    return f"<figure>{svg}</figure>"
CSS = '''figure{margin:0 0 .8em}figure svg{display:block;width:100%;max-width:400px;margin:0 auto}svg text{fill:currentColor}svg .small{opacity:.8}
svg .ring{stroke:#888;stroke-width:1.5}svg .ring-p{fill:light-dark(#e6d4ef,#4f3b5c)}svg .ring-g{fill:light-dark(#bcd3ea,#2d4a66)}svg .ring-l{fill:light-dark(#b9dcc7,#2f5a44)}svg .ring-k{fill:light-dark(#f3d98b,#6b5a22)}
svg .actor{fill:light-dark(#fff,#1f2226);stroke:#888;stroke-width:1.5}svg .arrow{stroke:light-dark(#2f6f8f,#7cc0e0);stroke-width:2.5;fill:none}svg .head{fill:light-dark(#2f6f8f,#7cc0e0)}svg a:hover{opacity:.75}
'''
