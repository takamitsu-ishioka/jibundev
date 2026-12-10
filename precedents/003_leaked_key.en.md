[日本語](003_leaked_key.md)

# Precedent 003: Don't hold what you must protect. Never put a secret in a public place under a name everyone knows

## The Problem

Together with an AI, I sorted out the secrets that had been written directly into the web server's program (such as the cloud administrator's key) and moved them into a separate file, `.env`.

## Prerequisites

- Keeping secrets separate from the program and placing them in `.env` is considered a well-known good practice.
- In its original location (inside the program), the contents could not be seen from the web. What it had been protecting the secret from was not written down anywhere.
- The place it was moved to was inside the web's public folder. There was also no setting to reject `.env`.
- That key was for a feature that was no longer in use.

## Result

**2 minutes** after the move, an automated program that scans for `.env` stole the key and took over the cloud account. A huge volume of spam was sent.

## Norms

- **Don't hold what you must protect.** Delete any keys, permissions, or data you don't use. If you don't have it, it can't be stolen.
- **Names everyone uses are names attackers know too.** If you follow a convention, adopt the well-known weaknesses of that convention and the ways to defend against them along with it.
- **Before you tidy up, check what the original form was protecting.** Don't quietly tear down a fence just because no reason was written down for it.
