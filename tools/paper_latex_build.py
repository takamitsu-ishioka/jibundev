"""Convert paper/draft.md (the limited Markdown used there) to an IPSJ-journal LaTeX file.

argv: DRAFT_MD STYLE_DIR OUT_DIR
Writes OUT_DIR/paper.tex, copies the style files and figure sources, and leaves
compiling to the wrapper. Only the Markdown used in draft.md is supported;
anything else stops with an error so that nothing is silently dropped.
"""
import re
import shutil
import sys
from pathlib import Path

STYLE_FILES = ["ipsj.cls", "ipsjpref.sty"]


def front_matter(text):
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not m:
        raise SystemExit("draft has no front matter")
    meta = {}
    for line in m.group(1).splitlines():
        k, _, v = line.partition(":")
        v = v.strip()
        if v.startswith('"') and v.endswith('"'):
            v = v[1:-1]
        meta[k.strip()] = v
    return meta, text[m.end():]


SPECIAL = {"\\": r"\textbackslash{}", "{": r"\{", "}": r"\}", "%": r"\%", "&": r"\&",
           "#": r"\#", "$": r"\$", "_": r"\_", "~": r"\textasciitilde{}", "^": r"\textasciicircum{}",
           "↔": r"$\leftrightarrow$", "\u2015": "---", "\u2014": "---", "→": r"$\rightarrow$"}


def esc(s):
    s = s.replace("――", "\u2015")  # a doubled dash becomes one em dash
    return "".join(SPECIAL.get(c, c) for c in s)


def punct(s):
    return s.replace("、", "，").replace("。", "．")


def inline(s):
    """Escape and convert inline markup: code, bold, URLs, citations."""
    out = []
    pattern = re.compile(r"`([^`]+)`|\*\*(.+?)\*\*|(https?://[^\s）)]+)|((?:\[\d+\])+)")
    pos = 0
    for m in pattern.finditer(s):
        out.append(punct(esc(s[pos:m.start()])))
        if m.group(1) is not None:
            out.append(r"\texttt{" + esc(m.group(1)) + "}")
        elif m.group(2) is not None:
            out.append(r"\textbf{" + inline(m.group(2)) + "}")
        elif m.group(3) is not None:
            out.append(r"\url{" + m.group(3).replace("%", r"\%").replace("#", r"\#") + "}")
        else:
            keys = ",".join("r" + n for n in re.findall(r"\d+", m.group(4)))
            out.append(r"\cite{" + keys + "}")
        pos = m.end()
    out.append(punct(esc(s[pos:])))
    return "".join(out)


def table(caption, rows):
    cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
    head, body = cells[0], cells[2:]
    n = len(head)
    width = r"\dimexpr(\columnwidth-%d\tabcolsep)/%d\relax" % (2 * n, n)
    spec = "|".join([r">{\raggedright\arraybackslash}p{" + width + "}"] * n)
    lines = [r"\begin{table}[tb]", r"\caption{" + inline(caption) + "}", r"\small", r"\begin{tabular}{" + spec + "}", r"\hline"]
    lines.append(" & ".join(r"\textbf{" + inline(h) + "}" for h in head) + r" \\ \hline")
    for r in body:
        lines.append(" & ".join(inline(c) for c in r) + r" \\ \hline")
    lines += [r"\end{tabular}", r"\end{table}"]
    return "\n".join(lines)


def body_to_latex(body, src_dir, out_dir):
    body = re.sub(r"<!--.*?-->", "", body, flags=re.S)
    lines = body.split("\n")
    out, abstract, ack, bib = [], [], [], []
    section = None
    i = 0
    para = []

    def flush():
        if para:
            target = {"abstract": abstract, "ack": ack}.get(section, out)
            target.append(inline(" ".join(para)))
            target.append("")
            para.clear()

    while i < len(lines):
        line = lines[i]
        if line.startswith("> "):  # draft notice for web readers only
            i += 1
            continue
        h = re.match(r"(#{1,3}) (.*)", line)
        if h:
            flush()
            level, title = len(h.group(1)), h.group(2).strip()
            title = re.sub(r"^\d+(\.\d+)*\.? ", "", title)
            if title == "概要":
                section = "abstract"
            elif title == "謝辞":
                section = "ack"
            elif title == "参考文献":
                section = "bib"
            else:
                section = "body"
                out.append(("\\section{" if level == 1 else "\\subsection{" if level == 2 else "\\subsubsection{") + inline(title) + "}")
            i += 1
            continue
        if section == "bib":
            m = re.match(r"(\d+)\. (.*)", line)
            if m:
                bib.append(r"\bibitem{r" + m.group(1) + "}\n" + inline(m.group(2)))
            elif line.strip():
                raise SystemExit("unexpected line in references: " + line)
            i += 1
            continue
        fig = re.match(r'<figure[^>]*><img src="([^"]+)\.svg"[^>]*><figcaption>(.*)</figcaption></figure>', line)
        if fig:
            flush()
            name = fig.group(1)
            shutil.copy(src_dir / (name + ".tex"), out_dir / (name + ".tex"))
            cap = re.sub(r"^図 \d+：", "", fig.group(2))
            out += [r"\begin{figure}[tb]", r"\centering", r"\resizebox{0.9\columnwidth}{!}{\input{" + name + ".tex}}",
                    r"\caption{" + inline(cap) + "}", r"\label{fig:" + name + "}", r"\end{figure}", ""]
            i += 1
            continue
        tcap = re.match(r"表 \d+：(.*)", line)
        if tcap:
            flush()
            j = i + 1
            while j < len(lines) and not lines[j].strip():
                j += 1
            rows = []
            while j < len(lines) and lines[j].startswith("|"):
                rows.append(lines[j])
                j += 1
            if len(rows) < 3:
                raise SystemExit("table caption without table: " + line)
            out += [table(tcap.group(1), rows), ""]
            i = j
            continue
        lm = re.match(r"(\s*)(-|\d+\.) (.*)", line)
        if lm and section == "body":
            flush()
            env = "itemize" if lm.group(2) == "-" else "enumerate"
            items = []
            while i < len(lines):
                m2 = re.match(r"(\s*)(-|\d+\.) (.*)", lines[i])
                if not m2:
                    break
                if len(m2.group(1)) > 0 and items:
                    items[-1] += r" \\ " + inline(m2.group(3))  # nested item folded into the parent
                else:
                    items.append(inline(m2.group(3)))
                i += 1
            out.append(r"\begin{" + env + "}")
            out += [r"\item " + it for it in items]
            out += [r"\end{" + env + "}", ""]
            continue
        if line.startswith("|") or line.startswith("<"):
            raise SystemExit("unsupported line: " + line[:60])
        if line.strip():
            para.append(line.strip())
        else:
            flush()
        i += 1
    flush()
    return out, abstract, ack, bib


def main():
    draft, style_dir, out_dir = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
    meta, body = front_matter(draft.read_text(encoding="utf-8"))
    out_dir.mkdir(parents=True, exist_ok=True)
    for f in STYLE_FILES:
        shutil.copy(style_dir / f, out_dir / f)
    content, abstract, ack, bib = body_to_latex(body, draft.parent, out_dir)
    author = meta["author"].split("　")[0]
    tex = [
        r"\documentclass[submit]{ipsj}",
        r"\usepackage[dvipdfmx]{graphicx}", r"\usepackage[dvipdfmx]{xcolor}", r"\usepackage{array}", r"\usepackage{url}",
        r"\def\pgfsysdriver{pgfsys-dvipdfmx.def}", r"\usepackage{tikz}",
        r"\begin{document}",
        r"\title{" + inline(meta["title"]) + "}",
        r"\etitle{" + esc(meta["etitle"]) + "}",
        r"\affiliate{AFF}{" + esc(meta["affiliation"]) + r"\\" + esc(meta["eaffiliation"]) + "}",
        r"\author{" + esc(author) + "}{" + esc(meta["eauthor"]) + "}{AFF}[" + esc(meta["email"]) + "]",
        r"\begin{abstract}", "\n".join(abstract).strip(), r"\end{abstract}",
        r"\begin{jkeyword}", inline(meta["jkeyword"]), r"\end{jkeyword}",
        r"\begin{eabstract}", esc(meta["eabstract"]), r"\end{eabstract}",
        r"\begin{ekeyword}", esc(meta["ekeyword"]), r"\end{ekeyword}",
        r"\maketitle", "",
    ] + content + [
        r"\begin{acknowledgment}", "\n".join(ack).strip(), r"\end{acknowledgment}",
        r"\begin{thebibliography}{99}", "\n\n".join(bib), r"\end{thebibliography}",
        r"\end{document}", "",
    ]
    (out_dir / "paper.tex").write_text("\n".join(tex), encoding="utf-8")
    print(out_dir / "paper.tex")


if __name__ == "__main__":
    main()
