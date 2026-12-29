[日本語](007_notice_mistakes.md)

# Precedent 007: Mistakes cannot be eliminated before you act. Make sure you notice them right after

## Problem

We built an entry point for passing files between an old PC and the AI, and then searched for and cleaned up the key and password files left on that PC. The AI built all of the tools.

## Premises

- The AI thought through the weaknesses before building, and tested locally before handing the tools over
- Even so, the following two mistakes remained

## What happened

| Mistake | How it was noticed | How it was fixed |
|---|---|---|
| Through the entry point, files outside the dedicated box were also reachable. The AI had mentioned this as a weakness, but had not understood how serious it was | When the user tried carrying over a list of real files, things that needed protecting were sitting right next door | We had the user close the entry point, and rebuilt it so that it could only handle what was inside the box. Immediately afterward, we tried things that should be refused |
| The program that searched for keys answered "0 found" without having searched anywhere | A photo of the screen lacked the line "Searching the C drive," which should have appeared | We made it say "failed" if it could not find a file that it was bound to find. The fixed version found 567 |

"0 found" was the answer we most wanted to hear. Had we not noticed, we would have ended there, reassured.

## Options

| Option | Decision | Reason |
|---|---|---|
| Do more review before building, and use it only after eliminating mistakes | Rejected | Both mistakes became visible only when run on the real thing |
| Run it on a small scale, and add a mechanism for noticing right after | Adopted | If found early, fixing is cheap |

## Norms

- **You cannot eliminate mistakes before you act. What matters is noticing them right after you have acted.**
- **Before believing "there was nothing," test with something that is bound to be found.** The more an answer is what you hoped for, the more you should doubt it.
- However, this works only for things that can be undone. For things that cannot be undone, such as deleting, publishing, or paying, stop first and ask the user.
