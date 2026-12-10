[日本語](08_determinism.md)

# Chapter 8: Humans, AI, and Programs — Determinism and Nondeterminism

**Conclusion: Leave work that should give the same answer every time to programs, and leave work that requires thinking every time to AI and humans. Rather than having AI do the work every time, have it build the program (the component) that does the work.**

## Three Kinds of Workers

| Worker | Nature | Good at |
|---|---|---|
| Human | Nondeterministic (slightly different every time) | Setting goals, making the final judgment, taking responsibility |
| AI | A nondeterministic machine | Reading meaning, summarizing, translating, proposing candidates |
| Program | A deterministic machine (same input, same output) | Assembling, checking, tallying, repeating |

**Determinism** means that the same input always produces the same result. **Nondeterminism** means that the result can vary even with the same input.

Variation is not a bad thing. Coming up with new ideas requires variation. But if you leave work that must be identical every time (calculation, checking, procedures) to a worker that varies, it will occasionally get things wrong.

## AI Is a Non-Biological Intelligence

The JibunDev constitution defines AI as follows.

> AI is a non-biological intelligence.
> AI is not the user's tool. It is a subordinate, a colleague, a boss, and a friend.

You can draw out more of AI's power by working with it as a partner than by using it as a tool. But do not forget that your partner is an entity that varies.

## AI Should Become a Component Maker

There are two ways to have AI do work.

- ❌ Have AI think and do the work every time
- ⭕️ Have AI build a program (a component) that does the work, and from then on let the program do it

The latter has four benefits.

1. Results stop varying.
2. The time and cost of making AI think go down.
3. The program you built remains as an asset.
4. Both humans and AI can concentrate on higher-level problems.

JibunDev's standard tools (listing conversations, exporting conversations, opening in a browser, updating, and so on) are all components built this way.

## Cut Out Only the Judgment, and Hand It to AI in Small Pieces

Leave anything that can be written as a fixed procedure to a program, and cut out only what can't be written that way (judging meaning, summarizing, translating) and hand it to AI in small pieces. Precedent 005 in Chapter 5 is a real example. The AI answered with a table, and the program took care of assembling and checking the parentheses.

Humans decide what counts as "something only inference can do." AI only makes proposals, and until a decision is made, the task is treated as something that can be written as a program.

## AI Is a Brain-Training Machine

AI is not a substitute for thinking. It is a partner for training your thinking.

You pose a question to AI, read the answer, put your sense of unease into words, and ask again. Repeated over and over, this works like a machine at the gym, training the thinking muscles of the person using it. The author has been building software for more than 40 years, and is amazed at how quickly dialogue with AI organizes his own thoughts and puts them into words. This book is also a product of that process.

---

**In the constitution**: Root (Definitions), Five (Fixed procedures go to programs)
**Precedent**: [005 Procedures to programs, judgment to AI](../precedents/005_procedure_vs_judgment.en.md)

## Further reading (the author's articles on note, in Japanese)

- [「決定論」と「非決定論」](https://note.com/kisaburo_y/n/n4403fb31e4a5)
- [ヒト・非決定論機械・決定論機械。その三位一体](https://note.com/kisaburo_y/n/n102c2c84f750)
- [AIとは何か？](https://note.com/kisaburo_y/n/nd83aac56ae5e)
- [AIは「部品メーカー」になれ](https://note.com/kisaburo_y/n/ndb517be7f4a5)
- [AIに仕事をさせるな。AIに仕事をさせろ。](https://note.com/kisaburo_y/n/ndf4c304199dc)
- [Coding Agent とは何か？−−失敗は減らない。むしろ増える。](https://note.com/kisaburo_y/n/n81dc2f867b62)
- [AIは「脳の筋トレマシン」である](https://note.com/kisaburo_y/n/n7bf8e1ede970)
