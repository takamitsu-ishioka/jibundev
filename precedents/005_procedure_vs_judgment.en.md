[日本語](005_procedure_vs_judgment.md)

# Precedent 005: Procedures Belong to Programs, Judgment Belongs to AI

## Problem

I built a tool that breaks text down into a logic tree. When I gave it a long document, the AI got the bracket matching wrong and produced a broken tree.

## Candidates

| Candidates | Judgment | Reason |
|---|---|---|
| Have the AI write parentheses more carefully | Rejected | We would keep entrusting a task that is done wrongly at random to a probabilistic tool |
| Pass it paragraph by paragraph and make the tree shallower | Adopted (partially) | Mistakes decreased, but it is not a fundamental solution |
| The AI answers in a table, and a program builds the brackets | Adopted | Bracket errors disappeared, and the inspection can now also detect words the AI added that are not in the original text |

## Norm

- **Anything that can be written as a fixed procedure (assembly, inspection, aggregation) goes to the program; only what can't be (judgments of meaning) goes to the AI.**
- Check the AI's output with a program before passing it on to the next step.
