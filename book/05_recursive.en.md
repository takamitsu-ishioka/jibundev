[日本語](05_recursive.md)

# Chapter 5: Recursion ―― Don't Solve the Problem Yourself

**Conclusion: Don't try to solve a big problem yourself. Break it into small pieces, hand each piece to someone (a person, an AI, or a program), check the results, and put them together. Break the smaller problems down the same way. This is called recursion.**

## Divide, Delegate, Inspect, Combine

Imagine moving house. "Move house" is too big a task to tackle as it is.

| Stage | What to do | Moving-house example |
|---|---|---|
| Divide | Break it into smaller problems | Packing, transport, government office procedures, internet contracts |
| Delegate | Hand each part off to someone who is good at it | The movers handle transport, you handle the paperwork, and your family handles packing |
| Inspect | Check the results of what you delegated | Number of boxes, fragile items, documents that arrived |
| Combine | Assemble the results to solve the original problem | Start living in the new house |

If "packing" is still too big, split it up by room. If a room is still too big, split it up by shelf. **Take the problem you split off and split it again in the same way.** This is recursion. Once a piece is small enough to solve right away, you stop splitting there.

## Don't skip the checks

I always check the results of what I hand off. That goes double for results from an AI.

This is an example from Case 005. I handed the AI the job of breaking a piece of text down into a logic tree (a diagram that shows the structure with nested parentheses). On long texts, it got the parentheses wrong. Even if you ask the AI to "be more careful," a tool that runs on probability will make mistakes with some probability.

The fix was to change how the work was divided. I had the AI answer only the judgments about meaning, in a table, and the program assembled the parentheses. On top of that, the program checked the AI's answers to make sure the AI hadn't added any words that aren't in the original text. **Change where you draw the line, and checking becomes possible.** This, too, is the power of splitting a task up.

## The World Recurses

Recursion isn't something that only happens inside programs.

- A company is divided into departments, departments into sections, and sections into teams.
- Books are divided into chapters, chapters into sections, and sections into paragraphs.
- On a computer, folders can be nested inside other folders.

This book was written in the same way. I made a table of contents, divided it into chapters, divided each chapter into sections, wrote each section separately, and put it all together at the end.

## Not solving it yourself is not the same as being lazy

People who try to solve everything themselves get stuck on the biggest problem. People who break problems down and delegate can focus on the parts only they can do (setting the goal, checking the results, making the final call).

---

**In the Constitution**: Four (verify AI output with a fixed procedure), Five (build small, combine small)
**Precedent**: [005 Procedures are programs; judgment is AI](../precedents/005_procedure_vs_judgment.en.md)

## Further reading (the author's articles on note, in Japanese)

- [Recursion is a technique for not solving the problem yourself.](https://note.com/kisaburo_y/n/n17dd1815b2b2)
- [The world recurses (🫵 Boom!) (lol)](https://note.com/kisaburo_y/n/ndf6cf802f7fa)
- ["Divide, Delegate, Inspect, Compose": A Compass for Engineers Coexisting with AI](https://note.com/kisaburo_y/n/na7317f339b43)
- [General-Purpose Problem-Solving Method](https://note.com/kisaburo_y/n/n0031745763f7)
- [Causal Decomposition Method (DARPA)](https://note.com/kisaburo_y/n/ne181d0f8289f)
