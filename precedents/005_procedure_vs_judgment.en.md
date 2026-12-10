[日本語](005_procedure_vs_judgment.md)

# Precedent 005: Procedures Belong to Programs, Judgment Belongs to AI

## Problem

I built a tool that breaks text down into a tree of logic. When I handed a long document to the AI, it got the bracket pairing wrong and produced a broken tree.

## Candidates

| Candidate | Judgment | Reason |
|---|---|---|
| Have the AI write brackets more carefully | Rejected | It would keep entrusting a task that is prone to probabilistic errors to a probabilistic tool |
| Pass the text in paragraph by paragraph and keep the tree shallow | Partially adopted | Mistakes decreased, but it is not a fundamental solution |
| The AI answers in a table, and the program builds the brackets | Adopted | Bracket errors disappeared, and the check can now also catch words the AI added that are not in the original text |

## Norm

- **Whatever can be written as a fixed procedure (assembly, inspection, aggregation) goes to the program; only what cannot be written that way (judgments about meaning) goes to the AI.**
- Inspect the AI's output with a program before passing it to the next step.
