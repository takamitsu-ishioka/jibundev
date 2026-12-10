[日本語](06_parallel.md)

# Chapter 6: Parallel ―― Don't Wait for What You Don't Need to Wait For

**Conclusion: Don't wait for things you don't need to wait for. Reduce real-time exchanges (synchronous communication), and replace them with exchanges where you leave a record and the other person reads it at their own convenience (asynchronous communication).**

## Synchronous and Asynchronous

| | Synchronous | Asynchronous |
|---|---|---|
| Examples | Phone calls, meetings, face-to-face conversations | Email, bulletin boards, shared records |
| The other party | Nothing moves forward unless they are present | Things move forward even if they are absent |
| Waiting | Arises | Rarely arises |
| Record | Tends not to remain | Remains |

Meetings and phone calls aren't bad in themselves. But as long as you assume that "I can't know until I ask on the spot," most of your work gets eaten up by "catching the other person."

## Don't Ask the Person, Ask the Agent

Case 006 is a record of this problem.

The author has long struggled with the fact that when the person in charge is on vacation, in a meeting, or has left the company, there is no one else to ask about their work. The editors who took part in the JibunDev trial said the same: "I can't reach the writer when I want a rewrite," and "Most of my time disappears into meetings and coordination."

But much of the substance of the work remains outside the person themselves: files, change histories, design documents, records of conversations with AI, manuscripts and editorial corrections. If that person's AI examines these, it can often answer without having to call on the person.

The author built a mechanism that lets them connect from another machine while keeping their conversation with their AI intact, and named it **Ghost**.

> **Don't ask the person, ask the agent.**

That said, the agent doesn't impersonate the person. It "looks into" the person's work; it doesn't "become" them. Only what it can't decide even after looking into it gets handed to the person.

## The Human Is a Component the Pipeline Waits For

Partway through an automated job, a human judgment is sometimes needed. If you hand the job to a person at that point and call it done, the rest stalls until someone remembers it.

Instead, build the system so that it **waits** for the human's judgment and, once that judgment comes in, carries on automatically. The human is not the end point of the work but one of the components the system waits for (AI is the same: a nondeterministic component).

The JibunDev installer is built this way too. On the first screen, it waits for the user to press "OK" or "Cancel." It receives the answer in a machine-readable form; if it is OK, it continues with the preparation, and if it is Cancel, it says "Nothing has been changed" and finishes.

## Run independent things at the same time

Tasks that have nothing to do with each other don't need to be lined up one after another. If you run them at the same time, the waiting time disappears.

You can also have two AIs solve the same problem independently. If the results match, you can feel reassured; if they differ, you only need to investigate the points where they differ. That is the subject of the next chapter.

---

**Case**: [006 Don't Ask the Person, Ask the Agent](../precedents/006_ask_the_ghost.en.md)

## Further reading (the author's articles on note, in Japanese)

- [Ghost - Freedom from Synchronous Communication](https://note.com/kisaburo_y/n/n6da82043db42)
- [What is Ghost?](https://note.com/kisaburo_y/n/nbd6d981ac58a)
- [Solve Cybersecurity with an Analogy to Epidemic Prevention — Human History Is a "History of Asynchronous Revolutions"](https://note.com/kisaburo_y/n/n4f173d02f585)
- [From Seven-Eleven to Danchi Wives: The Birth of an Asynchronous Revolution View of History](https://note.com/kisaburo_y/n/nac37e11fcde3)
- [Abandon Synchronization, Carve Out a Record: The Ring Buffer That Connects Two Worlds](https://note.com/kisaburo_y/n/nb07e24c8d6c7)
- [🎵I'm not scared one bit~ (of interrupts)](https://note.com/kisaburo_y/n/nd065c10dcf19)
- [Project-Specific GPT ‐ Integrating Synchronous and Asynchronous Communication](https://note.com/kisaburo_y/n/nd4ad6719aed7)
