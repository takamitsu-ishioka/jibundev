# jibundev_model_render.sh の中身。単独では実行しない。
import html, json, os, re, sys
import jibundev_model_figure as cf
ideal_file, obs_file, terms_file, root, fmt = sys.argv[1:]
load = lambda p: [json.loads(s) for s in open(p, encoding="utf-8") if s.strip()]
I = {r["path"]: r for r in load(ideal_file)}
allobs = load(obs_file)
if not allobs: sys.exit("jibundev_model_render: no observations. Next: run jibundev_reality_observe.sh")
latest = max(o["ts"] for o in allobs)
R = {o["path"]: o for o in allobs if o["ts"] == latest}
for r in I.values():
    if "source" in r:
        with open(os.path.join(root, r["source"]), encoding="utf-8") as f:
            n = [(i, s.strip()) for i, s in enumerate(f, 1) if r["find"] in s]
        if len(n) != 1: sys.exit(f"jibundev_model_render: source of '{r['path']}' found {len(n)} times. Next: fix 'find' in {ideal_file}")
        r["evidence"] = [{"file": r["source"], "line": n[0][0], "text": n[0][1]}]
    if "note" in r: r["method"] = r["note"]
    elif "source" not in r: sys.exit(f"jibundev_model_render: '{r['path']}' has neither source nor note. Next: fix {ideal_file}")
for X in (I, R):
    for p in X:
        if "/" in p and p.rpartition("/")[0] not in X: sys.exit(f"jibundev_model_render: no parent for '{p}'")
paths = list(dict.fromkeys([*I, *R]))
kids = lambda X, p: [q for q in X if q.rpartition("/")[0] == p]
both = lambda p: [q for q in paths if q.rpartition("/")[0] == p]
def leaf_state(p):
    if p in I and p in R: return "同じ" if I[p]["value"] == R[p]["value"] else "違う"
    return "理想だけ" if p in I else "現実だけ"
def count(p):
    if not both(p): return {leaf_state(p): 1}
    d = {}
    for k in both(p):
        for s, n in count(k).items(): d[s] = d.get(s, 0) + n
    return d
if fmt == "tsv":
    print("path\tideal\treality\tstate")
    for p in paths:
        if not both(p): print(p, I.get(p, {}).get("value", "-"), R.get(p, {}).get("value", "-"), leaf_state(p), sep="\t")
    sys.exit()
h = html.escape
TERMS = {t["term"]: t["text"] for t in load(terms_file)}
TERM_RE = re.compile("|".join(re.escape(h(t)) for t in sorted(TERMS, key=len, reverse=True)) or r"(?!)")
def ht(text, focus=True):   # 言葉に、マウスを載せる・タップする・Tab で選ぶと出る説明を付ける。リンクの中では Tab の止まる所を増やさない
    tab = ' tabindex="0"' if focus else ""
    return TERM_RE.sub(lambda m: f'<span class="t"{tab}>{m[0]}<span class="pop" role="tooltip">{h(TERMS[html.unescape(m[0])])}</span></span>', h(text))
ID = {p: f"p{i}" for i, p in enumerate(paths)}
KEY = {"同じ": "same", "違う": "diff", "理想だけ": "ionly", "現実だけ": "ronly"}
def badges(p):
    c = count(p); one = not both(p)
    return "".join(f'<b class="b {KEY[s]}">{s}{"" if one else " " + str(c[s])}</b>' for s in KEY if s in c)
IDEAL, REAL = cf.ideal_svg(root), cf.reality_svg(R, ID)
def tree(X, p, cur):
    name = ht(p.rpartition("/")[2], False)
    here = ' class="here" aria-current="page"' if p == cur else ""
    v = f' <span class="tv">{ht(X[p]["value"])}</span>' if X[p]["value"] else ""
    mark = f' <span class="{KEY[leaf_state(p)]}">{"=" if leaf_state(p) == "同じ" else "≠" if leaf_state(p) == "違う" else "＋"}</span>' if not both(p) else ""
    sub = "".join(tree(X, q, cur) for q in kids(X, p))
    return f'<li><a href="#{ID[p]}"{here}>{name}</a>{v}{mark}{"<ul>" + sub + "</ul>" if sub else ""}</li>'
def half(X, p, title, none):
    r = X.get(p)
    title += "</h2>" + cf.figure(IDEAL if X is I else REAL, ID[p] + ("i" if X is I else "r")) + "<ul class=\"tree\">" + "".join(tree(X, q, p) for q in X if "/" not in q) + "</ul><h2 hidden>"
    if not r: return f'<section><h2>{title}</h2><p class="none">{none}</p></section>'
    value = f'<p class="v">{ht(r["value"])}</p>' if r["value"] else ""
    ev = "".join(f'<li><code>{h(e["file"])}{":" + str(e["line"]) if "line" in e else ""}</code>{"<pre>" + h(e["text"]) + "</pre>" if "text" in e else ""}</li>' for e in r.get("evidence", []))
    if r.get("method"): ev += f'<li>{h(r["method"])}</li>'
    return f'<section><h2>{title}</h2>{value}<p>{ht(r["text"])}</p><details{"" if kids(X, p) else " open"}><summary>証拠</summary><ul>{ev}</ul></details></section>'
PATH = {i: p for p, i in ID.items()}
def deeper_in_new_tab(page_html, cur):   # 今のページより深い階層へのリンクは、別のタブで開く
    return re.sub(r'<a href="#(p\d+)"', lambda m: m[0] + (' target="_blank"' if PATH[m[1]].count("/") > cur.count("/") else ""), page_html)
def page(p):
    parts = p.split("/")
    crumb = " › ".join(f'<a href="#{ID["/".join(parts[:i])]}">{h(parts[i-1])}</a>' for i in range(1, len(parts))) 
    return deeper_in_new_tab(f'<article id="{ID[p]}"><nav>{crumb or "全体"}</nav><h1>{ht(parts[-1])} {badges(p)}</h1><div class="two">'
            f'{half(I, p, "理想", "理想には書かれていない")}{half(R, p, "現実", "現実には見つからない")}</div></article>', p)
print(f'''<!DOCTYPE html><html lang="ja"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>jibundevモデル（理想と現実）</title><style>
:root{{color-scheme:light dark}}body{{font:16px/1.6 sans-serif;max-width:1100px;margin:1.5em auto;padding:0 1em}}
article{{display:none}}article:target{{display:block}}body:not(:has(article:target)) #p0{{display:block}}
.two{{display:grid;grid-template-columns:1fr 1fr}}section{{padding:0 1.5em;min-width:0}}section+section{{border-left:3px solid #8888}}h2{{text-align:center;margin:.2em}}
{cf.CSS}.t{{position:relative;text-decoration:underline dotted;text-underline-offset:.25em;cursor:help}}a .t{{cursor:pointer}}
.pop{{display:none;position:absolute;z-index:9;left:0;top:100%;width:17em;max-width:80vw;padding:.6em .8em;border:1px solid #888;border-radius:.5em;background:light-dark(#fff,#1f2226);color:light-dark(#222,#eee);font-size:.9rem;font-weight:normal;line-height:1.5;box-shadow:0 3px 10px #0005}}
section+section .pop{{left:auto;right:0}}.t:hover>.pop,.t:focus>.pop{{display:block}}
.tree,.tree ul{{list-style:none;margin:0;padding:0}}.tree{{font-size:.9em;padding-bottom:.8em;margin-bottom:.8em;border-bottom:1px solid #8888}}
.tree ul{{margin-left:.5em}}.tree ul li{{position:relative;padding-left:1.2em;border-left:1px solid #888}}.tree ul li:last-child{{border-left-color:transparent}}
.tree ul li::before{{content:"";position:absolute;left:-1px;top:0;width:1em;height:.8em;border-left:1px solid #888;border-bottom:1px solid #888}}
.tree a{{color:inherit}}.tree .here{{font-weight:bold;background:#fd08;padding:0 .3em;border-radius:.2em}}.tv{{opacity:.75}}.tv::before{{content:"： "}}
.n{{font-weight:bold}}.v{{font-size:1.15em;font-weight:bold;color:#36a}}.none,footer{{opacity:.65}}details{{margin-top:1em}}summary{{cursor:pointer}}ul{{padding-left:1.2em}}
pre{{white-space:pre-wrap;overflow-wrap:anywhere;margin:.2em 0;font-size:.85em}}code{{overflow-wrap:anywhere}}
.b{{font-size:.75rem;font-weight:normal;padding:.1em .6em;border-radius:1em;border:1px solid;margin-right:.3em;white-space:nowrap}}
.same{{color:#2a8a4a}}.diff{{color:#d33}}.ionly{{color:#b70}}.ronly{{color:#47c}}</style>''')
print("".join(map(page, paths)) + f"<footer><p>木の印: = 同じ、≠ 違う、＋ 片方だけ。黄色は今見ているページ。点線の言葉にマウスを載せるかタップすると、説明が出る。今より深い階層へのリンクは、別のタブで開く。</p><p>現実の観測: {h(latest)}</p></footer></html>")
