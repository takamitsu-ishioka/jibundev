[日本語](005_procedure_vs_judgment.md)

# Precedent 005: Procedures Go to Programs, Judgment Goes to AI

## Problem

We built a tool that breaks text down into a tree of logic. When we gave a long document to an AI, it got the parentheses wrong, and the resulting tree was broken.

## Candidates

| Candidate | Decision | Reason |
|---|---|---|
| Have the AI write parentheses more carefully | Rejected | We would keep entrusting work that it gets wrong by chance to a tool that works by chance |
| Pass it one paragraph at a time and make the tree shallower | Adopted (in part) | Mistakes decreased, but it is not a fundamental solution |
| The AI answers in a table, and a program builds the parentheses | Adopted | Parenthesis errors disappeared, and checks could also catch cases where the AI added words that were not in the original text |

## Norms

- **Whatever can be written as a fixed procedure (assembly, checking, tallying) goes to the program; only what cannot (judgment of meaning) goes to the AI.**
- Check the AI's output with a program before passing it on to the next step.
