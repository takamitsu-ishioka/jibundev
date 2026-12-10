[日本語](003_leaked_key.md)

# Precedent 003: Don't hold what you must protect. Don't put secrets in a public place under a name everyone knows.

## Problem

Secrets that had been written directly into a web server's program (such as the cloud administrator's key) were tidied up with an AI and moved into a separate file, `.env`.

## Premises

- Separating secrets from the program and putting them in `.env` is considered a well-known good practice.
- The original location (inside the program) could not have its contents viewed from the web. What it was "protecting against" was not written down anywhere.
- The place they were moved to was inside the web's public folder. There was also no setting to deny access to `.env`.
- That key was for a feature that was no longer in use.

## Result

**Two minutes** after the move, an automated program that scans around looking for `.env` stole the key and took over the cloud. A large volume of spam email was sent.

## Norms

- **Don't hold what you must protect.** Delete keys, permissions, and data you don't use. If you don't have them, they can't be stolen.
- **Names everyone uses are known to attackers too.** If you follow a convention, adopt that convention's well-known weaknesses and how to defend against them along with it.
- **Before tidying up, check what the original form was protecting.** Don't silently remove a fence whose reason isn't written down.
