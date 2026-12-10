[日本語](01_world_model.md)

# Chapter 1: The World You See Is Not Reality Itself

**The bottom line: what we think of as "reality" is a model of reality inside our heads (a world model). A model is always wrong somewhere. What matters is choosing a useful falsehood.**

## What Is a World Model?

A map is not the land itself. A car navigation map doesn't show every bump in the road or today's roadwork. Even so, it is useful enough to get you to your destination.

The same is true of the human mind. We take the information that comes in through our eyes and ears and fit it to a "model" built from experience, and that is how we understand the world. This model is called a **world model**.

- A weather forecast is a model of the sky.
- A company's organizational chart is a model of the company.
- The assumption that "that person is the type who does X" is also a model.

A model is a simplified version of reality, so it always differs from reality somewhere. That is why the question to ask is not "Is it correct?" but "Is it useful for this purpose?"

## Every Category Is a Step

Reality is a connected continuum. Humans draw lines through it and divide it up, as in "adults and children," "work and private life," or "Windows and Linux." This act of drawing lines is called a **category**.

The lines are drawn by humans for their own convenience. Nothing in the body suddenly changes between 17 years and 364 days old and 18 years old. In other words, **the essence of a category is a lie.**

And at the boundary of that lie, a step appears.

> **Bugs breed on steps. Every category is a step. ∴ Bugs breed at the boundaries of categories.**

There was an example in the very week I wrote this book. JibunDev runs on top of the mechanism that lets Linux run inside Windows (WSL). That is a boundary between Windows and Linux. One morning, an automatic update on the Linux side deleted the "link registration" at that boundary, and Windows programs stopped working from Linux (Chapters 4 and 9). The bug appeared right at the boundary.

If you reduce the boundaries, you reduce the bugs. If a boundary can't be avoided, you watch it closely.

## Choose a useful lie

If the model is a lie, which model should we use? The author's answer is this.

> **A fact is a story that is simple and has great explanatory power.**

If a shorter story can explain the same thing, the shorter one is better. If a short story can explain a lot, then for now, that is a "fact." When a new observation can no longer be explained by it, you swap the story for another.

## Primary Information and Secondary Information

We sort information by asking, "If we delete it, can we recreate it?" What cannot be recreated is primary information; what can be recreated is secondary information. Primary information then splits into two kinds, depending on whether it gets rewritten.

| Type | How to Tell | Example | How to Keep It |
|---|---|---|---|
| Mutable primary information | Cannot be recreated. You keep rewriting it | The text you write, tools (programs), settings | Record it in a change history (git) |
| Immutable primary information | Cannot be recreated. Once written, it never changes | Records of conversations with AI, logs of what actually happened, measured data, received emails | Don't put it in the change history; store it somewhere else |
| Secondary information | Can be recreated even if deleted | Summaries of conversations, aggregate tables, intermediate results produced by programs | If you need it again, just make it again |

Logs may look like something you could recreate, but you can't. What happened will never happen a second time.

In JibunDev, I put `_` at the start of the name of anything that stays out of the change history: secondary information and immutable primary information. `_` is not a sign that something can be thrown away. It means "handle this separately from the history record." So even when something has `_` on it, primary information that can't be recreated is kept safe.

---

**In the Constitution**: Root (definitions), Five (how to keep what you make)

## Further reading (the author's articles on note, in Japanese)

- [What You See Is Not "Reality" — "Shin Taiwahen" (The New Dialogues) — The Daily Life of Yamada Kisaburo, the Laughing Philosopher (20)](https://note.com/kisaburo_y/n/n17ab369d3ead)
- [The World Model and Physical Reality](https://note.com/kisaburo_y/n/n9b4e707fbeaf)
- [Every Problem in This World Is a Maximum-Likelihood Path Search Problem on a "Causal Graph"](https://note.com/kisaburo_y/n/n897db14c3292)
- [The Principle of Boundary Cost Minimization: The Essence of a "Category" Is a "Lie"](https://note.com/kisaburo_y/n/n8775996dd7bd)
- [Every Category Is a "Step": From PowerShell to Hallucinations](https://note.com/kisaburo_y/n/n23ba2d17d05b)
- [Choose a Useful Lie](https://note.com/kisaburo_y/n/n1b3316c5cc46)
- [Do we really need a category called "evil"?](https://note.com/kisaburo_y/n/n70c4a669415d)
- [What Is "Primary Information"?](https://note.com/kisaburo_y/n/ncff5f20a70f1)
- [The curious people who debate "whether or not it's a fact" without ever defining what a "fact" is.](https://note.com/kisaburo_y/n/nbf7f036dad42)
