// LifeLog の画面の部品。LifeLogExplorer(life_log_explorer.html)と側用人が、同じものを使う。
//   life_log_view(box, server): box の中に、判断待ちと木を出す。server は {read(): 木, write(events): 書き足した後の木}
//   戻り値の add(title, link): その題名で候補を足す所から始める。refresh(): 読み直す(書いている途中なら何もしない)
// 変わった枝には印を付ける。この画面で書いたことは、Ctrl+Z かボタンで、新しい順に取り消せる。
// 判断した人の名前と時刻は、サーバーが書く。文字はすべて、ただの文字として出す。
"use strict";
function life_log_view(box, server) {
  if (!document.getElementById("life_log_style")) {
    const s = document.createElement("style"); s.id = "life_log_style";
    s.textContent = `
.ll-ask{border:2px solid var(--main,#1f5a48);border-radius:12px;padding:16px 18px;margin:0 0 22px;background:var(--card,#fff)}
.ll-ask b{font-size:1.2em}.ll-dim{color:var(--dim,#6b756f);font-size:.88em}.ll-bad{color:var(--red,#a63a2b)}
.ll-row{display:flex;flex-wrap:wrap;gap:8px;margin:12px 0 0}
.ll-row button,.ll-sheet button{font:inherit;padding:7px 14px;border-radius:8px;border:1px solid var(--line,#dcd9ce);background:var(--card,#fff);color:inherit;cursor:pointer}
.ll-row button.ll-go{background:var(--main,#1f5a48);border-color:var(--main,#1f5a48);color:var(--card,#fff)}
.ll-tree ul{list-style:none;margin:0;padding:0 0 0 13px;border-left:1px solid var(--line,#dcd9ce);margin-left:11px}
.ll-tree>ul{border:0;padding:0;margin:0}
.ll-node{display:flex;align-items:flex-start}
.ll-node button{font:inherit;background:none;border:0;color:inherit;cursor:pointer;text-align:left;padding:4px 6px;border-radius:6px}
.ll-node button:hover,.ll-node button:focus-visible{background:var(--line,#dcd9ce)}
.ll-fold{flex:none;width:26px;color:var(--dim,#6b756f)!important}.ll-gap{flex:none;width:26px}
.ll-off{color:var(--dim,#6b756f)!important}
.ll-new{background:color-mix(in srgb,var(--main,#1f5a48) 20%,transparent)!important;box-shadow:inset 4px 0 var(--main,#1f5a48);font-weight:700!important}
.ll-tag{align-self:center;flex:none;margin-left:8px;padding:0 8px;border-radius:9px;background:var(--main,#1f5a48);color:var(--card,#fff);font-size:.74em}
.ll-told{display:flex;flex-wrap:wrap;align-items:center;gap:6px 14px;margin:0 0 14px;padding:8px 14px;border-left:4px solid var(--main,#1f5a48);background:var(--card,#fff)}
.ll-told p{margin:0;overflow-wrap:anywhere}.ll-told .ll-row{margin:0}
.ll-sheet{border:1px solid var(--line,#dcd9ce);border-radius:10px;padding:12px 16px;margin:4px 0 12px 26px;background:var(--card,#fff)}
.ll-sheet p,.ll-ask p{margin:4px 0;overflow-wrap:anywhere}
.ll-ask textarea,.ll-sheet textarea,.ll-box textarea{display:block;width:100%;box-sizing:border-box;font:inherit;padding:8px 10px;margin:8px 0 0;border-radius:8px;border:1px solid var(--line,#dcd9ce);background:var(--bg,#f3f1ea);color:inherit}`;
    document.head.append(s);
  }
  const el = (tag, cls, text) => { const e = document.createElement(tag); if (cls) e.className = cls; if (text) e.textContent = text; return e; };
  const button = (name, act, main) => { const b = el("button", main ? "ll-go" : "", name); b.type = "button"; b.onclick = act; return b; };
  const row = (...list) => { const r = el("div", "ll-row"); r.append(...list); return r; };
  const minute = ts => (ts || "").slice(0, 16).replace("T", " ");
  const SIGNS = {"●": "通った道", "✓": "終えた", "○": "まだ試していない", "✕": "やめた", "・": "見えたこと", "？": "判断待ち"};
  let nodes = [], by_id = {}, open = null, later = new Set(), folded = new Set(), message = "", bad = false, start = null, sending = false, changed = new Set(), done_here = [];
  const STORE = "life_log_done";                           // この画面で書いた出来事の番号。再読み込みしても取り消せるように、タブが覚える
  try { done_here = JSON.parse(sessionStorage.getItem(STORE)) || []; } catch (e) {}
  const keep_done = () => { try { sessionStorage.setItem(STORE, JSON.stringify(done_here)); } catch (e) {} };
  // 枝の開け閉めは、このブラウザーに残す。画面を閉じても、PC を再起動しても、前の形で開く
  const FOLDS = "life_log_folded", keep_folds = () => { try { localStorage.setItem(FOLDS, JSON.stringify([...folded])); } catch (e) {} };
  const kept_folds = () => { try { const a = JSON.parse(localStorage.getItem(FOLDS)); return Array.isArray(a) ? a : null; } catch (e) { return null; } };
  const top = el("div", "ll-box"), tree = el("div", "ll-tree"); box.replaceChildren(top, tree);

  const path = n => { const names = []; for (let p = by_id[n.parent]; p; p = by_id[p.parent]) names.unshift(p.title); return names.join(" › "); };
  const face = n => JSON.stringify([n.title, n.mark, n.status, n.history, n.premises, n.proposed]);
  function take(list) {
    for (const n of list) if (n.status === "open" && !n.proposed && n.title.startsWith("観測")) n.mark = "・";   // 試すかどうかを決めるものではない
    if (nodes.length) {                                    // 前と違う枝に印を付け、閉じてあれば開く
      changed = new Set(list.filter(n => !by_id[n.id] || face(n) !== face(by_id[n.id])).map(n => n.id));
      const now = Object.fromEntries(list.map(n => [n.id, n]));
      for (const id of changed) for (let p = now[now[id].parent]; p; p = now[p.parent]) folded.delete(p.id);
    } else if (kept_folds()) { folded = new Set(kept_folds());
    } else if (list.length > 40) {                          // 大きな木は、はじめは大きな枝だけを見せる
      const at = Object.fromEntries(list.map(n => [n.id, n])), deep = n => (at[n.parent] ? 1 + deep(at[n.parent]) : 0);
      for (const n of list) if (n.children.length && deep(n) >= 2) folded.add(n.id);
    }
    nodes = list; by_id = Object.fromEntries(list.map(n => [n.id, n]));
  }
  async function run(act, done, after) {
    if (sending) return;                                   // 1 回押したら 1 回だけ
    sending = true;
    try { take(await act()); after?.(); message = done; bad = false; open = start = null; } catch (e) { message = e.message; bad = true; }
    sending = false; draw();
  }
  // 書いた出来事の番号は、その枝の最後の番号。取り消すときに使う
  const write = (event, done) => run(() => server.write([event]), done, () => { const n = by_id[event.id || event.ids[0]]; if (n) { done_here.push({event: n.event, title: n.title}); done_here = done_here.slice(-50); keep_done(); } });
  const undo = () => {
    const last = done_here.at(-1); if (!last) return;
    return run(async () => { try { return await server.write([{op: "undo", event: last.event}]); } catch (e) { throw new Error("取り消せませんでした。その枝の先に、後から足したものがあるのかもしれません（" + e.message + "）"); } },
      "取り消して、前に戻しました: " + last.title, () => { done_here.pop(); keep_done(); });
  };
  document.addEventListener("keydown", e => {              // 文字を書いている間は、文字の取り消しに使う
    if (e.key.toLowerCase() !== "z" || !(e.ctrlKey || e.metaKey) || e.shiftKey || e.altKey || !done_here.length || box.offsetParent === null || ["INPUT", "TEXTAREA"].includes(e.target?.tagName)) return;
    e.preventDefault(); undo();
  });
  const judge = (n, status, reason, done) => write({op: "status", id: n.id, status, ...(reason && {reason})}, done + ": " + n.title);
  const lose = (n, premise, reason) => write({op: "break", premise, ids: [n.id], ...(reason && {reason})}, "やめたことと、壊れた前提を記録しました。同じ前提に乗るほかの枝があれば、上でお聞きします");

  // 1 つだけ書いてもらう所。空でもよいときは、空のまま押せる
  function form(ask, name, act, back, empty_ok, first) {
    const f = el("div"), t = el("textarea"), send = () => { const v = t.value.trim(); if (v || empty_ok) act(v); else t.focus(); };
    t.rows = 2; t.value = first || "";
    t.onkeydown = e => { if (e.isComposing) return; if (e.key === "Enter" && (e.ctrlKey || e.metaKey)) { e.preventDefault(); send(); } if (e.key === "Escape") { e.preventDefault(); e.stopPropagation(); back(); } };
    f.append(el("p", "", ask), t, row(button(name, send, true), button("戻る", back))); f.typing = t;
    return f;
  }
  const show = (place, f) => { place.replaceChildren(f); f.typing?.focus(); };

  // ---- 判断待ち。一度に 1 つだけ聞く。答えを勧めないよう、ボタンはどれも同じ見た目にする ----
  function question(n) {
    const c = el("div", "ll-ask"), p = n.proposed, waiting = nodes.filter(x => x.proposed && !x.cut).length;
    const words = {done: "これは、終わりましたか？", chosen: "これに決めますか？", open: "これを、もう一度考えますか？",
      abandoned: p.broken ? "これも、やめますか？" : p.premise ? "この前提は、壊れましたか？" : "これは、やめますか？"};
    const first = () => {
      const refuse = () => show(c, form("いいえの理由（書かなくてもかまいません）", "記録して", v => judge(n, n.status, `「${p.word}」の提案を断った` + (v && "。" + v), "「いいえ」と記録しました"), first, true));
      const accept = () => p.to === "abandoned" && p.premise && !p.broken ? lose(n, p.premise, p.text.replace(`「${p.premise}」`, "").trim())
        : judge(n, p.to, p.text, "「はい」と記録しました");
      c.replaceChildren(el("p", "ll-dim", "判断をお願いします（" + waiting + " 件）"), el("p", "ll-dim", path(n)), el("b", "", n.title), ...(p.premise ? [el("p", "", "前提: " + p.premise)] : []),
        el("p", "", words[p.to]), el("p", "ll-dim", "聞いた理由: " + (p.text || "書かれていません")),
        row(button("はい", accept), button("いいえ", refuse), button("どちらでもない（あとで）", () => { later.add(n.id); draw(); })));
    };
    first(); return c;
  }

  // ---- 押した枝の中身と、できること ----
  function sheet(n) {
    const c = el("div", "ll-sheet");
    const first = () => {
      const acts = [], add = (name, act, main) => acts.push(button(name, act, main));
      if (n.status === "open") add("これに決めた", () => judge(n, "chosen", "", "決めたことを記録しました"), true);
      if (n.status === "chosen") add("終わった", () => judge(n, "done", "", "終わったことを記録しました"), true);
      if (n.status === "done" || n.status === "abandoned") add("もう一度考えたい", () => show(c, form("何が変わりましたか？（書かなくてもかまいません）", "記録して", v => judge(n, "open", v, "もう一度考えることを記録しました"), first, true)));
      if (n.status !== "abandoned") add("やめたい", stop);
      add("この先の候補を足したい", () => show(c, form("この先に、どんな候補がありますか？", "足して", v => create(n.id, v), first)));
      c.replaceChildren(...(n.cut ? [el("p", "ll-dim", "上の枝をやめたので、今は行けません")] : []), ...(n.note ? [el("p", "", n.note)] : []), ...(n.link ? [el("p", "ll-dim", "出どころ: " + n.link)] : []),
        ...n.premises.map(p => el("p", "", "前提" + (p.hidden ? "（後から見えた）" : "") + ": " + p.text)),
        ...n.history.map(h => el("p", h.what === "break" ? "" : "ll-dim", (h.what === "break" ? "⚡ " : "") + minute(h.ts) + " " + h.word + (h.text ? ": " + h.text : ""))), row(...acts));
    };
    // やめる = 前提が壊れた。どの前提かを聞く
    const stop = () => {
      const other = () => show(c, form("どう思っていたのが、違っていましたか？", "記録して", v => lose(n, v, ""), stop));
      const none = () => show(c, form("やめる理由（書かなくてもかまいません）", "記録して", v => judge(n, "abandoned", v, "やめたことを記録しました"), stop, true));
      if (!n.premises.length) { const f = el("div"); f.append(el("p", "", "思っていたことが、違っていましたか？"), row(button("はい", other), button("いいえ", none), button("分からない", none), button("戻る", first))); show(c, f); return; }
      const f = el("div"); f.append(el("p", "", "どれが違っていましたか？"), row(...n.premises.map(p => button(p.text, () => lose(n, p.text, ""))), button("ほかの前提", other), button("どれでもない", none), button("戻る", first)));
      show(c, f);
    };
    first(); return c;
  }
  const create = (parent, title, link) => {
    const id = "n" + new Date(Date.now() + 9 * 3600000).toISOString().replace(/\D/g, "").slice(0, 17);
    return write({op: "add", id, parent, title, ...(link && {link})}, "候補を足しました: " + title);
  };

  // ---- 木 ----
  function branch(ids) {
    const u = el("ul");
    for (const n of ids.map(i => by_id[i])) {
      const li = el("li"), line = el("div", "ll-node"), kids = n.children.length > 0, shut = folded.has(n.id);
      const name = button(n.mark + " " + n.title, () => { if (start) { start = {...start, parent: n.id}; draw(); return; } open = open === n.id ? null : n.id; draw(); });
      name.title = SIGNS[n.mark]; if (n.cut || n.status === "abandoned") name.className = "ll-off";
      name.setAttribute("aria-expanded", String(open === n.id));
      const fold = kids ? button(shut ? "▸" : "▾", () => { shut ? folded.delete(n.id) : folded.add(n.id); keep_folds(); draw(); }) : el("span", "ll-gap");
      if (kids) { fold.className = "ll-fold"; fold.setAttribute("aria-label", (shut ? "開く: " : "閉じる: ") + n.title); }
      line.append(fold, name); li.append(line); if (kids && shut) { const all = m => m.children.reduce((t, c) => t + 1 + all(by_id[c]), 0); line.append(el("span", "ll-tag", `ほか ${all(n)} 件`)); }
      if (changed.has(n.id)) { name.className += " ll-new"; line.append(el("span", "ll-tag", "いま変わりました")); }
      if (open === n.id && !start) li.append(sheet(n));
      if (kids && !shut) li.append(branch(n.children));
      u.append(li);
    }
    return u;
  }
  function draw() {
    const ask = nodes.find(n => n.proposed && !n.cut && !later.has(n.id)), roots = nodes.filter(n => !n.parent).map(n => n.id), parts = [];
    if (message || done_here.length) {
      const c = el("div", "ll-told"); if (message) c.append(el("p", bad ? "ll-bad" : "", message));
      if (done_here.length && !start) c.append(row(button("取り消したい（Ctrl+Z）", undo))); parts.push(c);
    }
    if (start) {                                           // ほかの画面から、候補を足しに来た
      const c = el("div", "ll-ask"), leave = () => { start = null; draw(); };
      if (start.parent === undefined) c.append(el("p", "", "どの枝の先に足しますか？ 下の木から押してください"), el("b", "", start.title), row(button("どれでもない（新しい問いにする）", () => { start = {...start, parent: null}; draw(); }), button("やめて戻る", leave)));
      else c.append(form((start.parent ? "「" + by_id[start.parent].title + "」の先に足します。" : "新しい問いにします。") + "題名を直せます", "足して", v => create(start.parent, v, start.link), leave, false, start.title));
      parts.push(c);
    } else if (ask) parts.push(question(ask));
    top.replaceChildren(...parts);
    tree.replaceChildren(...(nodes.length ? [] : [el("p", "", "まだ何も書かれていません。いま考えていることを、1 つ足してください")]), branch(roots),
      ...(start ? [] : [row(button("新しい問いを足したい", () => { open = null; const f = form("何を考えていますか？", "足して", v => create(null, v), draw); tree.replaceChildren(f); f.typing.focus(); }))]));
  }
  const typing = () => sending || start || [...box.querySelectorAll("textarea")].length > 0;
  const refresh = async () => {
    if (typing()) return;
    try { const list = await server.read(); if (typing() || JSON.stringify(list) === JSON.stringify(nodes) && nodes.length) return; take(list); if (bad) { message = ""; bad = false; } draw(); }
    catch (e) { if (typing()) return; if (message !== e.message) { message = e.message; bad = true; draw(); } }
  };
  return {refresh, add: async (title, link) => { try { take(await server.read()); } catch (e) { message = e.message; bad = true; draw(); return; } start = {title, link, parent: nodes.length ? undefined : null}; message = ""; draw(); }};
}
if (typeof module !== "undefined") module.exports = life_log_view;
