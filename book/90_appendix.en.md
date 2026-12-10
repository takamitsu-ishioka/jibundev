[日本語](90_appendix.md)

# Appendix

## A. The Constitution (Full Text)

The "constitution" that JibunDev's AI reads lives in the repository at [constitution/CLAUDE.md](../constitution/CLAUDE.md). It expresses the same philosophy as this book, but in words written for an AI to read. If I copied it into this book, the two versions would grow apart separately, so I have given only the link here.

## B. Precedents

Records of how the Constitution has been applied to specific problems can be found in the [collection of precedents](../precedents/README.en.md).

## C. DARP: Design Principles for Complex Systems

These are four design principles shared by systems that don't break down even as they grow in scale. They correspond to Chapters 3 through 6 of this book.

| Principle | English | In a Nutshell | This Book |
|---|---|---|---|
| Distribution | Distributed | Don't bundle things together. Keep separate things separate | Chapter 3 |
| Autonomy | Autonomous | Decide for yourself about your own affairs | Chapter 4 |
| Recursion | Recursive | Don't solve the problem yourself; break it down and delegate | Chapter 5 |
| Parallelism | Parallel | Don't wait for things you don't need to wait for | Chapter 6 |

Rather than fighting complexity, build a structure in which complexity sorts itself out naturally. That is the idea behind DARP.

## D. The Breath of Emptiness (Kū)

This is a collection of the author's design principles, organized into "forms" (kata) with a touch of playfulness. Though playful, it is also a body of highly abstracted design know-how.

First Form: Story  
"A fact is a story that is concise and highly explanatory."

Second Form: Comparison  
"Don't Judge. Compare."

Third Form: Observation  
"Today's induction over yesterday's deduction." (Variant: "Precedent over legal principle.")

Fourth Form: Separation  
"Don't mix responsibilities." (Variants: "No multiple binding of purposes." "Means depend on ends.")  
👉 Example: When a school is made to carry multiple purposes, such as education, childcare, socialization, and nutrition education, it can fulfill none of them fully, and the strain is pushed into hard-to-see places (teachers' private lives). This is excessive binding of purposes.

Fifth Form: Order  
"Philosophy gives rise to structure, and structure gives rise to explanation."  
👉 Directory hierarchies and file names must speak of the underlying philosophy.

Sixth Form: Composition  
"Build small, and combine small."  
👉 The UNIX philosophy.

Seventh Form: Independence  
"Own your abstractions. If you cannot own them, minimize your dependence on them."  
👉 Example: Write your own memory management class. You have no choice but to depend on an off-the-shelf DBMS, but write your own ORM if you need one.

Eighth Form: Destruction  
"Don't protect it. Break it, then fix it."

Ninth Form (Final Form): Flux  
"The rules change."

Extra: Steps  
"Bugs spawn at steps."  
Because the essence of a category is a lie.  
Because a category is a boundary that humans have arbitrarily drawn across the continuum of reality.  
"Every category is a step."  
∴ "Bugs spawn at the boundaries of categories."

Corollary: Updates  
"Updates usually mean added complexity."  
"Added complexity means more steps."  
Bugs spawn at steps, so  
∴ "Updates increase danger too. A dangerous act is a human's call."  
👉 Not updating also carries danger (old holes left unpatched). Whichever you choose, the danger just moves, so the decision goes back to the human.  
👉 Automatic updates take that decision away from the human, and make it where no one can see (a violation of Ethics Article 3). They turn the environment that was verified and the environment that is running into two different things under the same name. They add false boundaries.  
👉 A real case: on 2026-12-10, an automatic update of systemd in JibunDev deleted WSLInterop, and broke the Windows integration of Ubuntu on the same PC as well.

---

## Further reading (the author's articles on note, in Japanese)

- [DARP — Design Principles for Complex Systems](https://note.com/kisaburo_y/n/n6802066fb837)
- [Humans! Master the "Distributed Autonomous Recursive Parallel Fist"!](https://note.com/kisaburo_y/n/ne578670f3782)
