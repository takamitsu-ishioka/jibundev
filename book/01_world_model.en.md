[日本語](01_world_model.md)

# Chapter 1: What You See Is Not Reality Itself

**Conclusion: What we take to be "reality" is a model of reality (a world model) inside our heads. A model is always wrong somewhere. What matters is choosing a useful lie.**

## What Is a World Model?

A map is not the land itself. A car navigation map shows neither the fine bumps in the road nor today's roadwork. Even so, it is useful enough to get you to your destination.

The human mind works the same way. We take in information through our eyes and ears, fit it to a "model" built from experience, and understand the world that way. This model is called a **world model**.

- A weather forecast is a model of the sky.
- A company's org chart is a model of the company.
- The assumption "that person is the type who..." is also a model.

A model is a simplified version of reality, so it always differs from reality somewhere. So the question to ask is not "Is it correct?" but "Is it useful for this purpose?"

## Every Category Is a Step

Reality is a connected continuum. Humans draw lines on it and divide it up: "adult and child," "work and private life," "Windows and Linux." These lines are called **categories**.

The lines are drawn by humans for their own convenience. Nothing in the body suddenly changes between 17 years 364 days and 18 years. In other words, **the essence of a category is a lie.**

And where there is a lie in a boundary, a step forms.

> **Bugs spring up at steps. Every category is a step. ∴ Bugs spring up at category boundaries.**

There was a real example during the week I wrote this book. JibunDev runs on a mechanism (WSL) that runs Linux inside Windows. It sits on the boundary between Windows and Linux. One morning, an automatic update on the Linux side deleted the "connection registration" at that boundary, and Windows programs stopped running from Linux (Chapters 4 and 9). The problem sprang up exactly at the boundary.

If you reduce boundaries, problems decrease. If boundaries are unavoidable, keep a close watch on them.

## Choose a Useful Lie

If models are lies, which model should we use? The author's answer is this:

> **A fact is a concise story with high explanatory power.**

If two stories explain the same thing, the shorter one is better. If a short story can explain many things, that is the "fact" for now. When new observations can no longer be explained, you replace the story.

## Primary Information and Secondary Information

Information is divided by the question "Can it be recreated if deleted?" What can't be recreated is primary information; what can be recreated is secondary information. Primary information is further divided into two kinds by whether it gets rewritten.

| Type | How to tell | Examples | How to keep it |
|---|---|---|---|
| Mutable primary information | Can't be recreated. Gets rewritten over time | Text you wrote, tools (programs), settings | Record in change history (git) |
| Immutable primary information | Can't be recreated. Never changed once written | Records of conversations with AI, logs of what actually happened, measured data, received emails | Don't put it in the history record; store it separately |
| Secondary information | Can be recreated even if deleted | Conversation summaries, summary tables, intermediate results produced by programs | Just recreate it when needed |

Logs look as if they could be recreated, but they can't. What happened will not happen a second time.

In JibunDev, names of things that are kept out of the change history (secondary information and immutable primary information) start with `_`. The `_` is not a sign meaning "OK to throw away." It is a sign meaning "handle separately from the history record." So even if something has a `_`, primary information that can't be recreated is kept with care.

---

**In the Constitution**: Root (Definitions), Five (How to Keep What You Make)

## Further reading (the author's articles on note, in Japanese)

- [あなたが見ているのは「現実」ではない — 『シン・対話篇』— 笑う哲学者、山田喜三郎の日常 (20)](https://note.com/kisaburo_y/n/n17ab369d3ead)
- [世界モデルと物理的実在](https://note.com/kisaburo_y/n/n9b4e707fbeaf)
- [この世のすべての問題は「因果グラフ」上の最尤経路探索問題である](https://note.com/kisaburo_y/n/n897db14c3292)
- [境界コスト最小化原理‐「カテゴリ」の本質は「ウソ」である](https://note.com/kisaburo_y/n/n8775996dd7bd)
- [すべてのカテゴリは「段差」である―PowerShellからハルシネーションまで](https://note.com/kisaburo_y/n/n23ba2d17d05b)
- [役に立つウソを選べ](https://note.com/kisaburo_y/n/n1b3316c5cc46)
- [「悪」というカテゴリ、要る？](https://note.com/kisaburo_y/n/n70c4a669415d)
- [「1次データ」とは何か？](https://note.com/kisaburo_y/n/ncff5f20a70f1)
- [「事実」を定義せずに「事実か否か」を語る不思議な人々。](https://note.com/kisaburo_y/n/nbf7f036dad42)
