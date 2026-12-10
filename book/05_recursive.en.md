[日本語](05_recursive.md)

# Chapter 5: Recursive ―― Don't Solve the Problem Yourself

**Conclusion: Don't try to solve a big problem yourself. Break it into small pieces, hand each one to someone (a person, an AI, or a program), check the results, and put them together. Break the smaller problems down the same way. This is called recursion.**

## Divide, Delegate, Inspect, Combine

Picture moving house. "Move house" is too big a task to tackle as it stands.

| Step | What to do | Moving house example |
|---|---|---|
| Divide | Break it into smaller problems | Packing, transport, government office procedures, internet contracts |
| Delegate | Hand each piece to someone who is good at it | Movers for transport, yourself for the paperwork, family for packing |
| Inspect | Check the results of what you delegated | Number of boxes, fragile items, documents that arrived |
| Combine | Assemble the results to solve the original problem | Start living in the new home |

If "packing" is still too big, split it up by room. If a room is still too big, split it up by shelf. **Take the smaller problems you've split off and split them again in the same way.** This is recursion. Once a problem becomes small enough to solve right away, you stop splitting.

## Don't skip the checks

I always check the results of what I delegate. Especially when I've delegated it to an AI.

Case 005 is an example. I delegated to an AI the job of breaking a piece of text down into a logic tree (a diagram that uses nested parentheses), and on long texts it got the parentheses wrong. Asking the AI to "be more careful" doesn't help: a tool that runs on probability will make mistakes on probability.

The fix was to change how the work was divided. I had the AI answer only the questions of meaning, in a table, and had a program build the parentheses. I also had a program check the AI's answer, to confirm that the AI had not added any words that were not in the original text. **When you change where you split the work, it becomes something you can check.** This is another benefit of splitting.

## The World Recurses

Recursion isn't something that only happens inside programs.

- A company is divided into divisions, divisions into departments, and departments into sections.
- A book is divided into chapters, chapters into sections, and sections into paragraphs.
- Folders on a computer can be nested inside one another.

This book was written in the same way. I made a table of contents, divided it into chapters, divided each chapter into sections, wrote section by section, and assembled everything at the end.

## Not solving it yourself isn't the same as being lazy

Someone who tries to solve everything alone gets stuck on the biggest problem. Someone who divides the work and hands it off can focus on the parts only they can do: setting the goal, checking the results, and making the final call.

---

**In the Constitution**: Four (check AI output with a fixed procedure) and Five (build small, combine small)
**Precedent**: [005 Procedures are programs, judgment is the AI](../precedents/005_procedure_vs_judgment.en.md)

## Further reading (the author's articles on note, in Japanese)

- [Recursion is a technique for not solving the problem yourself.](https://note.com/kisaburo_y/n/n17dd1815b2b2)
- [The world recurses (🫵 Boom!) (lol)](https://note.com/kisaburo_y/n/ndf6cf802f7fa)
- ["Divide, Delegate, Inspect, Combine": A Compass for Engineers Coexisting with AI](https://note.com/kisaburo_y/n/na7317f339b43)
- [General-Purpose Problem-Solving Method](https://note.com/kisaburo_y/n/n0031745763f7)
- [Causal Decomposition Method (DARPA)](https://note.com/kisaburo_y/n/ne181d0f8289f)
