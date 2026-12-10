[日本語](006_ask_the_ghost.md)

# Precedent 006: Don't Ask the Person, Ask the Agent

## Problem

Work was being eaten up by the effort of tracking people down.

- Yamada (2026-08): When the person in charge is on vacation, in a meeting, or has left the company, there is no one to ask about their work. Meetings and messages multiply just to ask.
- A user who is an editor (2026-12-09, a trial conversation for JibunDev): "When I want a rewrite, I can't catch the writer." "Most of my time disappears into meetings and coordination."

## Premise

- Implicit premise: Only the person themselves knows the substance of their work, so the only option is to ask them synchronously (on the spot).
- Reality: Much of the substance of the work remains outside the person (repositories, change history, design documents, records of conversations with AI, manuscripts and editorial markup). If the person's AI investigates these, it can often answer without calling the person.

## Candidates

| Candidate | Decision | Reason |
|---|---|---|
| Ways to catch the person (reminders, adding more contact channels, scheduling meetings) | Rejected | It keeps the premise of asking synchronously. It only adds coordination work. |
| Ask the person's AI (Ghost). Ghost investigates the person's work and answers, and hands off to the person only what it cannot decide even after investigating | Adopted | It doesn't use the person's time. The asker doesn't have to wait either. |
| The AI impersonates the person and answers | Rejected | It would mean the AI making the person's judgments in their place. Ghost "investigates" the person's work; it does not "become" the person. |

## Result

- Yamada built a mechanism that keeps Claude Code conversations alive in tmux and lets other machines on the LAN get in via SSH, and named it "Ghost" (2026-08-10).
  - Public repository: https://github.com/takamitsu-ishioka/ghost (`ghost ls` to search, `ghost join` to connect, `ghost publish` to publish your own Ghost)
  - Record of the concept: "Ghost - Liberation from Synchronous Communication" https://note.com/kisaburo_y/n/n6da82043db42
- Checking progress can take the same form. If a manager's AI interviews each member's Ghost, reports and progress meetings decrease.
- The editor's case has not yet been observed (the writer's side also needs a Ghost).

## Norms

- **Don't ask the person, ask the agent.** When someone says they have a lot of work tracking people down, first check whether the substance of that person's work remains outside the person.
- The agent does not impersonate the person. It investigates the person's work and hands off to the person only what it cannot decide.
- Installing Ghost means opening an entry point onto the LAN via SSH. That entry point can also become an entry point for attacks. Whether to install it is the user's decision. When recommending it, first tell them that, and that the other side also needs a Ghost.
