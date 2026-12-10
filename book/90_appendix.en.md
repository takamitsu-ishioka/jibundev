[日本語](90_appendix.md)

# Appendix

## A. The Constitution (Full Text)

JibunDev's AI reads its "constitution" at [constitution/CLAUDE.md](../constitution/CLAUDE.md) in the repository. It puts the same philosophy as this book into words written for an AI to read. If I copied it into this book, the two copies would grow apart in two separate places, so I have only given a link here.

## B. Precedents

The record of how the constitution has been applied to specific problems is in the [precedents](../precedents/README.en.md).

## C. DARP ―― Design Principles for Complex Systems

These are four design principles shared by systems that don't break down even as they grow in scale. They correspond to Chapters 3 through 6 of this book.

| Principle | English | In a nutshell | This book |
|---|---|---|---|
| Distribute | Distributed | Don't bundle. Keep different things separate | Chapter 3 |
| Autonomy | Autonomous | Decide for yourself the things that are yours to decide | Chapter 4 |
| Recursion | Recursive | Don't solve the problem yourself; break it down and delegate it | Chapter 5 |
| Parallelism | Parallel | Don't wait for what you don't need to wait for | Chapter 6 |

Rather than fighting complexity, build a structure in which complexity sorts itself out naturally. That is the idea behind DARP.

## D. The Breath of Emptiness (Kū)

This is a collection of the author's design principles, organized into "forms" (kata) with a touch of playfulness. It is playful, but it is also highly abstracted design know-how.

Form One: Story  
"A fact is a story that is concise and has high explanatory power."

Form Two: Comparison  
"Don't Judge. Compare."  
"Do not judge; compare."

Form Three: Observation  
"Today's induction over yesterday's deduction." (Alternate rendering: "Precedents over legal principle.")

Form Four: Separation  
"Don't mix responsibilities." (Alternate renderings: "No multiple binding of purposes." "Means depend on purposes.")  
👉 Example: When you make a school shoulder multiple purposes (education, childcare, socialization, and food education), it fulfills none of them fully, and the strain shifts to a place that is hard to see (teachers' private lives). This is over-binding of purposes.

Form Five: Order  
"Philosophy gives rise to structure, and structure gives rise to explanation."  
👉 The directory hierarchy and file names must speak of the philosophy.

Form Six: Composition  
"Build small, and combine small."  
👉 The UNIX philosophy.

Form Seven: Independence  
"Own your abstractions. If you cannot own them, minimize your dependence on them."  
👉 Example: Write your own memory management classes. You have no choice but to depend on an off-the-shelf DBMS, but write your own OR mapper if you need one.

Form Eight: Destruction  
"Don't protect it. Break it and fix it."

Form Nine (Final Form): Ryūten (Flux)  
"The rules change."

Extra: Steps (Level Differences)  
"Bugs spring up at steps."  
　Because the essence of a category is a lie.  
　Because a category is a boundary line that humans have arbitrarily drawn on the continuum of reality.  
"Every category is a step."  
∴ "Bugs spring up at the boundaries of categories."

Corollary: Updates  
"Updates usually mean more complexity."  
"More complexity means more steps."  
　Because bugs spring up at steps,  
∴ "Updating also increases danger. Dangerous acts are for humans to decide."  
👉 Not updating also carries danger (old holes left unpatched). Whichever you choose, the danger just moves, so the decision goes back to the human.  
👉 Automatic updates take that decision away from the human, and do so out of sight (violating Ethics Article 3). They turn the environment that was verified and the environment that is running into two different things under the same name. They add more lying boundaries.  
👉 Real example: On 2026-12-10, the automatic systemd update in JibunDev removed WSLInterop and broke the Windows integration of Ubuntu on the same PC as well.

---

## Further reading (the author's articles on note, in Japanese)

- [DARP — The Design Principles of Complex Systems](https://note.com/kisaburo_y/n/n6802066fb837)
- [Humans! Master the "Distributed Autonomous Recursive Parallel Fist"!](https://note.com/kisaburo_y/n/ne578670f3782)
