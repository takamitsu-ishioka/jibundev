[日本語](06_parallel.md)

# Chapter 6: Parallelism ―― Don't Wait for Things You Don't Need to Wait For

**Conclusion: Don't wait for things you don't need to wait for. Reduce real-time back-and-forth (synchronous communication), and switch to leaving a written record that others can read when it suits them (asynchronous communication).**

## Synchronous and Asynchronous

| | Synchronous | Asynchronous |
|---|---|---|
| Examples | Phone calls, meetings, face-to-face | Email, bulletin boards, shared records |
| Other party | Cannot proceed unless they're present | Can proceed even if they're absent |
| Waiting | Arises | Is less likely to arise |
| Record | Less likely to remain | Remains |

Meetings and phone calls aren't bad in themselves. But as long as you assume "I can't know unless I ask on the spot," most of your work gets eaten up by "catching the other person."

## Don't ask the person; ask the agent

Case 006 is a record of this problem.

The author had long been troubled by the fact that when the person in charge is on vacation, in a meeting, or has left the company, there is no one to ask about that person's work. The editors who took part in the JibunDev trial said the same thing: "When I want a rewrite, I can't catch the writer," and "Most of my time disappears into meetings and coordination."

But much of the substance of the work remains outside the person. Files, change histories, design documents, records of conversations with AI, manuscripts and editorial corrections. If that person's AI looks through these, it can often answer without calling on the person.

The author built a mechanism that lets him connect from another machine while keeping his dialogue with his AI intact, and named it **Ghost**.

> **Don't ask the person; ask the agent.**

However, the agent does not impersonate the person. It "looks into" the person's work; it does not "become" the person. It hands over to the person only the things that can't be decided even after looking into them.

## People are the components the pipeline waits for.

Partway through an automated job, a human's judgment is sometimes needed. If you simply hand the job over to the person and consider your part finished, the rest of it stays stopped until someone remembers it.

Instead, build the mechanism so that it **waits** for the human's judgment and, once the judgment is made, carries on automatically. The human is not the end point of the work but one of the components the mechanism waits for (the AI is the same: a non-deterministic component).

The JibunDev installer is built this way too. On the first screen, it waits for the user to press "OK" or "Cancel". It receives the answer that was pressed in a form a machine can read. If it is OK, it continues with the preparation. If it is Cancel, it says "Nothing has been changed" and ends.

## Things that are independent move forward at the same time

Work that is unrelated doesn't need to be lined up in sequence. If you do it at the same time, the waiting time disappears.

You can also have two AIs solve the same problem independently. If the results match, you can feel reassured; if they differ, you only need to investigate the parts that differ. That is the subject of the next chapter.

---

**Case study**: [006 Don't Ask the Person, Ask the Agent](../precedents/006_ask_the_ghost.en.md)

## Further reading (the author's articles on note, in Japanese)

- [Ghost - Liberation from Synchronous Communication](https://note.com/kisaburo_y/n/n6da82043db42)
- [What Is Ghost?](https://note.com/kisaburo_y/n/nbd6d981ac58a)
- [Solve Cybersecurity with the Analogy of Epidemic Prevention — Human History Is a "History of Asynchronous Revolutions"](https://note.com/kisaburo_y/n/n4f173d02f585)
- [From Seven-Eleven to Danchi Wives: The Birth of an Asynchronous-Revolution View of History](https://note.com/kisaburo_y/n/nac37e11fcde3)
- [Abandoning Synchronization, Carving Out Records ―― The Ring Buffer That Connects Two Worlds](https://note.com/kisaburo_y/n/nb07e24c8d6c7)
- [🎵I'm not scared at all~ (of interrupts)](https://note.com/kisaburo_y/n/nd065c10dcf19)
- [Project-Specific GPT ‐ Integrating Synchronous and Asynchronous Communication](https://note.com/kisaburo_y/n/nd4ad6719aed7)
