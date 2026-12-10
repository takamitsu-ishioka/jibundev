[日本語](002_lan_hub.md)

# Precedent 002: Don't Pin It on a Convenient Culprit. Look End to End Before You Investigate

## Problem

"Only this PC keeps losing its LAN connection. It won't finish restarting either." Communication was also abnormally slow (10 Mbps, half duplex).

## Candidates and Results

| What was tried | Result | What it suggested |
|---|---|---|
| Reseat the cable | No change | Probably not a poor connection |
| Plug into a different port on the router | No change | Probably not a faulty router port |
| Fully unplug the PC's power | No change | Probably not a temporary glitch |
| Replace the cable with a new one | About 10 times faster | The AI declared "the culprit is the old cable" |
| The user's remark afterward | "There was a hub in between before the swap" | The declaration was withdrawn |

When the cable was replaced, the old hub was removed as well. It is impossible to isolate whether the cause was the hub or the cable. Whether the "keeps disconnecting" problem is fixed requires several weeks of observation.

## Norms

- **Don't pin it on a convenient culprit.** If you change two or more things at once, you can't tell which one made the difference.
- **Before you start investigating, look end to end at what is connected to what.**
- Report what you've learned sorted into "certain, probable, unknown."
