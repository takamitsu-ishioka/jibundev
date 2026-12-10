[日本語](006_ask_the_ghost.md)

# Precedent 006: Don't Ask the Person, Ask the Agent

## The Problem

The work was being eaten up by the effort of tracking people down.

- Yamada (2026-08): When the person in charge is on vacation, in a meeting, or has left the company, there is no one to ask about their work. Meetings and messages multiply just so we can ask.
- An editor who uses the product (2026-12-09, JibunDev trial conversation): "When I want something rewritten, I can't get hold of the writer." "Most of my time disappears into meetings and coordination."

## Premise

- Implicit assumption: only the person themselves knows what the work involves, so the only option is to ask them synchronously (on the spot).
- In reality, much of what the work involves remains outside the person themselves (the repository, the change history, design documents, records of conversations with AI, manuscripts and their editorial corrections). If the person's own AI examines these, it can often answer without calling on the person.

## Candidates

| Candidate | Decision | Reason |
|---|---|---|
| Ways to track down the person themselves (reminders, more contact channels, scheduling meetings) | Rejected | Still assumes asking synchronously. It only adds more coordination work |
| Ask the person's own AI (their Ghost). The Ghost looks into the person's work and answers, and hands off to the person only what it cannot decide even after looking | Adopted | Doesn't use the person's time. The one asking doesn't have to wait either |
| The AI impersonates the person and answers | Rejected | The AI would end up making the person's judgments for them. The Ghost "looks into" the person's work; it does not "become" the person |

## Result

- Yamada built a setup that keeps a Claude Code conversation alive in tmux and lets him SSH in from another machine on the LAN, and named it "Ghost" (2026-08-10).
  - Public repository: https://github.com/takamitsu-ishioka/ghost (use `ghost ls` to search, `ghost join` to connect, and `ghost publish` to publish your own Ghost)
  - Record of the concept: "Ghost – Freedom from Synchronous Communication" https://note.com/kisaburo_y/n/n6da82043db42
- Checking on progress can take the same form. If a manager's AI interviews each member's Ghost, reports and progress meetings become less necessary.
- The editor case has not been observed yet (the writer's side also needs a Ghost).

## Norm

- **Don't ask the person; ask the agent.** When someone tells you that too much of their work involves tracking people down, first check whether the substance of that person's work remains somewhere outside the person themselves.
- The agent does not impersonate the person. It researches the person's work and hands over to them only what it cannot decide.
- Installing Ghost means opening an entry point into the LAN over SSH. An entry point can also become an entry point for attacks. The user decides whether to install it. When recommending it, first tell them this, and that the other side needs Ghost as well.
