[日本語](05_recursive.md)

# Chapter 5: Recursion — Don't Solve the Problem Yourself

**Conclusion: Don't try to solve a big problem yourself. Break it into small pieces, hand each one to someone (a human, an AI, or a program), check the results, and put them together. Break the smaller problems down the same way. This is called recursion.**

## Divide, Delegate, Inspect, Compose

Think about moving house. "Move house" is too big to start on as it is.

| Stage | What you do | Example: moving house |
|---|---|---|
| Divide | Split it into smaller problems | Packing, transport, paperwork at the city office, setting up internet service |
| Delegate | Hand each one to someone who is good at it | Transport to a moving company, paperwork to yourself, packing to family |
| Inspect | Check the results of what you handed off | The number of boxes, fragile items, the documents that arrived |
| Compose | Put the results together and solve the original problem | Start living in the new home |

If "packing" is still too big, split it by room. If a room is still too big, split it by shelf. **Divide the divided problem again in the same way.** This is recursion. Once a problem is small enough to solve right away, stop dividing.

## Don't Skip the Inspection

Always check what you handed off. This matters most when you handed it to an AI.

Here is an example from Case 005. I handed an AI the job of breaking a text down into a logic tree (a diagram expressed with nested parentheses). With long texts, it got the parentheses wrong. Asking the AI to "be more careful" doesn't help, because a tool that runs on probability makes mistakes on probability.

The fix was to change how the work was divided. I had the AI answer only the judgments about meaning, in a table, and a program assembled the parentheses. I also had a program inspect the AI's answers to check that the AI hadn't added any words that weren't in the original text. **Changing where you divide makes inspection possible.** This is another benefit of dividing.

## The World Is Recursive

Recursion isn't only something that happens inside programs.

- A company is divided into divisions, divisions into departments, and departments into teams.
- A book is divided into chapters, chapters into sections, and sections into paragraphs.
- Folders on a computer can be nested inside other folders.

This book was written this way too. I made a table of contents, divided the book into chapters, divided each chapter into sections, wrote section by section, and assembled it at the end.

## Not Solving It Yourself Isn't Laziness

A person who tries to solve everything alone gets stuck at the biggest problem. A person who divides and delegates can focus on the parts only they can do: deciding the goal, checking the results, and making the final judgment.

---

**In the Constitution**: Article 4 (Check AI output with a fixed procedure), Article 5 (Build small, combine small)
**Case**: [005 Procedure belongs to the program, judgment belongs to the AI](../precedents/005_procedure_vs_judgment.en.md)

## Further reading (the author's articles on note, in Japanese)

- [Recursion Is the Technique of Not Solving the Problem Yourself](https://note.com/kisaburo_y/n/n17dd1815b2b2)
- [The World Is Recursive (🫵Boom!) (lol)](https://note.com/kisaburo_y/n/ndf6cf802f7fa)
- ["Divide, Delegate, Inspect, Compose": A Compass for Engineers Living with AI](https://note.com/kisaburo_y/n/na7317f339b43)
- [A General-Purpose Problem-Solving Method](https://note.com/kisaburo_y/n/n0031745763f7)
- [Causal Decomposition Method (DARPA)](https://note.com/kisaburo_y/n/ne181d0f8289f)
