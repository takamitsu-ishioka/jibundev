# jibundev_ideal_reality_render.py が使う、概念図の部品。単独では実行しない。
import html, os, re, sys
h = html.escape
DEFS = '<defs><marker id="h" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path class="head" d="M0 0L10 5L0 10z"/></marker></defs>'
def ideal_svg(root):   # 解説ページの同心円をそのまま使う
    with open(os.path.join(root, "takamitsu-ishioka.github.io/systems/index.html"), encoding="utf-8") as f:
        m = re.search(r"<svg.*?</svg>", f.read(), re.S)
    if not m: sys.exit("jibundev_concept_figure: no <svg> in systems/index.html. Next: check the page")
    return m.group(0)
def reality_svg(R, ID):   # 観測の値から、箱と線を決める
    J = "JibunDev"; W = f"{J}/Ghost/世界モデルへの道"
    val = lambda p: R.get(p, {}).get("value")
    link = lambda p, t: f'<a href="#{ID[p]}">{t}</a>' if p in ID else t
    def box(p, x, y, label, sub, cls, dash=""):
        return link(p, f'<rect class="{cls}" x="{x}" y="{y}" width="140" height="46" rx="8"{dash}/><text x="{x+70}" y="{y+20}" text-anchor="middle" font-size="14" font-weight="bold">{h(label)}</text>'
                       f'<text x="{x+70}" y="{y+37}" text-anchor="middle" font-size="11" class="small">{h(sub)}</text>')
    o = ['<svg viewBox="0 0 360 420" role="img" aria-labelledby="t" xmlns="http://www.w3.org/2000/svg"><title id="t">JibunDev の現実</title>', DEFS]
    o.append(link(f"{J}/世界モデル", '<ellipse class="ring ring-k" cx="180" cy="50" rx="100" ry="40"/><text x="180" y="47" text-anchor="middle" font-size="14" font-weight="bold">世界モデル</text>'
             f'<text x="180" y="65" text-anchor="middle" font-size="11" class="small">憲法と判例（{h(val(J + "/世界モデル/正本の形式") or "?")}）</text>'))
    if val(f"{J}/実行環境/憲法の読み込み"):
        o.append('<path class="arrow" d="M130 86L92 148" marker-end="url(#h)"/><text x="98" y="118" text-anchor="end" font-size="11" class="small">そのまま読む</text>')
    if val(f"{W}/読むもの"):
        lab = "伏せ字を当てた写し" if val(f"{W}/伏せ字の検査") == "通る" else "写しを読む"
        o.append(f'<path class="arrow" d="M230 86L268 148" marker-end="url(#h)"/><text x="260" y="118" font-size="11" class="small">{lab}</text>')
    o.append(box(f"{J}/実行環境", 20, 152, "Claude Code", f'標準の道具 {val(J + "/実行環境/標準の道具") or "?"}', "actor"))
    o.append(box(f"{J}/Ghost", 200, 152, "Ghost", "読み取り専用の Claude", "ring ring-g"))
    for x, t in ((90, "ヒト"), (270, "質問者（ヒト・AI）")):
        o.append(f'<path class="arrow" d="M{x} 202V244" marker-start="url(#h)" marker-end="url(#h)"/><rect class="actor" x="{x-70}" y="248" width="140" height="34" rx="8"/><text x="{x}" y="270" text-anchor="middle" font-size="14">{t}</text>')
    o.append('<path d="M20 304H340" stroke="#888" stroke-dasharray="4 4"/><text x="180" y="326" text-anchor="middle" font-size="11" class="small">ほかの部品から呼ばれていない道具</text>')
    for n, x, c, p, v in (("LLint", 20, "l", "ほかの部品との間", "入っていない"), ("PLATON", 200, "p", "ほかの層との接続", "ない")):
        o.append(box(f"{J}/{n}", x, 340, n, "単独で動く" if val(f"{J}/{n}/{p}") == v else "接続は要確認", f"ring ring-{c}", ' stroke-dasharray="5 4"'))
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
