[日本語](01_world_model.md)

# Chapter 1: The World You See Is Not Reality Itself

**Conclusion: What we think of as "reality" is a model of reality in our heads (a world model). A model is always wrong somewhere. What matters is choosing a useful lie.**

## What Is a World Model?

A map is not the land itself. A car navigation map does not show every small bump in the road, nor today's roadwork. Even so, it is useful enough to get you to your destination.

The same is true of the human mind. We take in information through our eyes and ears, fit it into a "model" built from experience, and use that to understand the world. This model is called a **world model**.

- A weather forecast is a scale model of the sky.
- A company's organization chart is a scale model of the company.
- The belief that "that person is the type who does X" is also a model.

A model is a simplified version of reality, so it always differs from reality somewhere. That is why the question to ask is not "Is it correct?" but "Is it useful for this purpose?"

## Every category is a step.

Reality is a connected continuum. People draw lines through it and divide it up, as in "adults and children," "work and private life," or "Windows and Linux." This drawing of lines is called a **category**.

Lines are drawn by people for their own convenience. Nothing in the body suddenly changes between 17 years and 364 days old and 18 years old. In other words, **the essence of a category is a lie.**

And where a false boundary is drawn, a step appears.

> **Bugs spring up on steps. Every category is a step. ∴ Bugs spring up at the boundaries of categories.**

In the very week I was writing this book, a real example turned up. JibunDev runs on top of a mechanism for running Linux inside Windows (WSL). That is the boundary between Windows and Linux. One morning, an automatic update on the Linux side deleted the "bridge registration" at that boundary, and Windows programs stopped running from Linux (Chapters 4 and 9). The bug sprang up right at the boundary.

If you reduce the boundaries, you reduce the bugs. If a boundary can't be avoided, you keep a close watch on it.

## Choose a useful lie

If the model is a lie, which model should we use? The author's answer is this.

> **A fact is a story that is concise and highly explanatory.**

If two stories explain the same thing, the shorter one is better. If a short story can explain many things, that is, for now, a "fact." When a new observation can no longer be explained, you swap the story for another.

## Primary Information and Secondary Information

Information is divided by whether you can rebuild it after deleting it. Information you can't rebuild is primary information, and information you can rebuild is secondary information. Primary information is further divided into two kinds, depending on whether it gets rewritten.

| Type | How to tell them apart | Examples | How to keep them |
|---|---|---|---|
| Mutable primary information | Cannot be recreated; you keep rewriting it | Text you wrote, tools (programs), settings | Record it in the change history (git) |
| Immutable primary information | Cannot be recreated; once written, it is never changed | Records of conversations with AI, logs of what actually happened, measured data, emails you received | Keep it in a separate place, not in the change history record |
| Secondary information | Can be deleted and recreated | Summaries of conversations, summary tables, intermediate results produced by programs | When you need it, you can simply create it again |

Logs look like something you could recreate, but you can't. What happened will never happen again.

In JibunDev, items that are kept out of the change history (secondary information and immutable primary information) have names that start with `_`. `_` is not a sign that something can be thrown away. It is a sign that the item is handled separately from the history record. So even if something has `_` on it, primary information that can't be recreated is kept safe.

---

**In the Constitution**: Root (definitions), Article 5 (how to preserve what you create)

## Further reading (the author's articles on note, in Japanese)

- [What You See Is Not "Reality" — "Shin Dialogues" — The Daily Life of Yamada Kisaburo, the Laughing Philosopher (20)](https://note.com/kisaburo_y/n/n17ab369d3ead)
- [World Models and Physical Reality](https://note.com/kisaburo_y/n/n9b4e707fbeaf)
- [Every Problem in This World Is a Maximum-Likelihood Path Search on a "Causal Graph"](https://note.com/kisaburo_y/n/n897db14c3292)
- [Boundary Cost Minimization Principle: The Essence of a "Category" Is a "Lie"](https://note.com/kisaburo_y/n/n8775996dd7bd)
- [Every Category Is a "Step": From PowerShell to Hallucinations](https://note.com/kisaburo_y/n/n23ba2d17d05b)
- [Choose a Useful Lie](https://note.com/kisaburo_y/n/n1b3316c5cc46)
- [Do We Really Need the Category "Evil"?](https://note.com/kisaburo_y/n/n70c4a669415d)
- [What Is "Primary Information"?](https://note.com/kisaburo_y/n/ncff5f20a70f1)
- [The curious people who talk about "whether something is a fact or not" without ever defining "fact."](https://note.com/kisaburo_y/n/nbf7f036dad42)
