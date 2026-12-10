[日本語](90_appendix.md)

# Appendix

## A. The Constitution (Full Text)

The "constitution" that JibunDev's AI reads is in the repository at [constitution/CLAUDE.md](../constitution/CLAUDE.md). It expresses the same philosophy as this book, in words written for an AI to read. If I copied it into this book, the two copies would grow apart, so I have only included a link here.

## B. Precedents

A record of applying the constitution to specific problems is in the [precedents](../precedents/README.en.md).

## C. DARP — Design Principles for Complex Systems

These are four design principles shared by systems that don't break down as they scale up. They correspond to Chapters 3 through 6 of this book.

| Principle | English | In a nutshell | Book |
|---|---|---|---|
| 分散 (Bunsan) | Distributed | Don't bundle. Keep different things separate | Chapter 3 |
| 自律 (Jiritsu) | Autonomous | Decide your own matters yourself | Chapter 4 |
| 再帰 (Saiki) | Recursive | Don't solve a problem yourself; split it up and delegate | Chapter 5 |
| 並列 (Heiretsu) | Parallel | Don't wait for what doesn't need waiting | Chapter 6 |

Rather than fighting complexity, build a structure in which complexity sorts itself out naturally. That is the idea behind DARP.

## D. The Breath of Kū (空)

These are the author's design maxims, organized into "forms" with a touch of play. They are playful, but they are also highly abstracted design know-how.

Form 1: Story  
"A fact is a story that is concise and highly explanatory."

Form 2: Comparison  
"Don't Judge. Compare."  
"Do not judge. Compare."

Form 3: Observation  
"Today's induction over yesterday's deduction." (Variant: "Precedent over legal theory.")

Form 4: Separation  
"Don't mix responsibilities." (Variants: "No multiple binding of purposes." "Means depend on ends.")  
👉 Example: If you make a school shoulder multiple purposes (education, childcare, socialization, and nutrition education), it fulfills each of them only halfway, and the strain escapes to a place that is hard to see (teachers' private lives). This is over-binding of purposes.

Form 5: Order  
"Thought gives rise to structure, and structure gives rise to explanation."  
👉 Directory hierarchies and file names must speak of the thought behind them.

Form 6: Composition  
"Build small, and combine small."  
👉 The UNIX philosophy.

Form 7: Independence  
"Own your abstractions. If you can't own them, minimize your dependence."  
👉 Example: Write your own memory management class. You have no choice but to depend on an off-the-shelf DBMS, but write your own OR mapper if you need to.

Form 8: Destruction  
"Don't protect. Break it and fix it."

Form 9 (the Final Form): Flux  
"Rules change."

Extra: Steps  
"Bugs spring up at steps."  
 Because the essence of a category is a lie.  
 Because a category is a boundary that people arbitrarily drew on the continuum of reality.  
"Every category is a step."  
∴ "Bugs spring up at category boundaries."

Corollary: Updates  
"Updates usually mean more complexity."  
"Complexity means more steps."  
 Since bugs spring up at steps,  
∴ "Updates also increase danger. A dangerous act is for a person to judge."  
👉 Not updating also carries danger (old holes left unpatched). Whichever you choose, the danger just moves, so the decision is handed back to the person.  
👉 An automatic update takes that decision away from the person, and does so out of sight (violating Ethics Article 3). It turns the environment you verified and the environment that is running into different things under the same name. It increases the false boundaries.  
👉 Real example: On 2026-12-10, an automatic systemd update in JibunDev deleted WSLInterop and broke the Windows integration of Ubuntu on the same PC as well.

---

## Read More (the Author's Note Articles)

- [DARP ー 複雑系の設計原理](https://note.com/kisaburo_y/n/n6802066fb837)
- [ヒトよ！「分散自律再帰並列拳」を習得せよ！](https://note.com/kisaburo_y/n/ne578670f3782)
