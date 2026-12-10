[日本語](006_ask_the_ghost.md)

# Precedent 006: Don't Ask the Person, Ask the Agent

## Problem

Work was being eaten up by the effort of tracking people down.

- Yamada (2026-08): When the person in charge is on vacation, in a meeting, or has left the company, there is no one to ask about their work. Meetings and messages increase just to ask.
- Editor user (2026-12-09, JibunDev trial dialogue): "When I want something rewritten, I can't get hold of the writer." "Most of my time disappears into meetings and coordination."

## Premise

- Implicit assumption: only the person themselves knows what their work involves, and the only option is to ask them synchronously (on the spot).
- In reality, much of what the work involves remains outside the person (repositories, change history, design documents, records of conversations with AI, manuscripts with editorial corrections). If the person's own AI investigates these, it can often answer without calling the person in.

## Candidates

| Candidates | Decision | Reason |
|---|---|---|
| Efforts to track down the person directly (reminders, adding more ways to reach them, scheduling meetings) | Rejected | It still assumes we ask synchronously. It only adds more coordination work |
| Ask the person's AI (Ghost). The Ghost looks into the person's work and answers, and hands the person only what it can't decide even after looking. | Adopted | It doesn't use the person's time. The asker doesn't have to wait either. |
| Having the AI impersonate the person and answer | Rejected | It would mean the AI makes the person's decisions for them. The Ghost "looks into" the person's work; it doesn't "become" the person. |

## Result

- Yamada built a setup that keeps Claude Code conversations alive in tmux and lets him log in over SSH from another machine on the LAN, and named it "Ghost" (2026-08-10).
  - Public repository: https://github.com/takamitsu-ishioka/ghost (find Ghosts with `ghost ls`, connect with `ghost join`, and publish your own Ghost with `ghost publish`)
  - Record of the concept: "Ghost – Freedom from Synchronous Communication" https://note.com/kisaburo_y/n/n6da82043db42
- Checking on progress can take the same form. If a manager's AI interviews each member's Ghost, there will be fewer reports and progress meetings.
- The editor case is not yet observed (the writer side needs a Ghost too).

## Norm

- **Don't ask the person, ask the agent.** When someone says that too much of their work depends on catching a particular person, first check whether the substance of that person's work remains somewhere outside them.
- The agent does not impersonate the person. It looks into the person's work and hands over to the person only what it cannot decide.
- To install Ghost, you open an entry point into the LAN over SSH. That entry point can also become an entry point for attacks. Whether to install it is the user's decision. When you recommend it, first tell them that, and also that the other side needs Ghost too.
