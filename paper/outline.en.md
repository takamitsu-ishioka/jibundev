# Chapter Outline (Proposal A)

Title (tentative): JibunDev, an Environment for Supporting Intellectual Work with a World Model at Its Core: A Four-Layer Structure That Emerged Bottom-Up  
Length: The standard 8 pages for Digital Practice (two-column)  
Type: Practice report. Shows that the practice is useful, rather than the novelty of the technology

## 1. Introduction

- Background: Much of LLM-based development support is built as tools that speed up individual tasks
- Problem: Because the AI does not hold the user's context (ways of thinking, rules, past decisions), the user must either explain it again every time or conform to the AI's generic answers
- Claim of this paper: We report on JibunDev, an environment that places the user's context at the core as a world model, with layers for checking, communication, and presentation arranged concentrically around it. This structure was not designed in advance; it was discovered among parts built for separate purposes
- Contributions: (1) the four-layer structure and the rules for its paths, (2) a public record of the process by which the structure emerged, (3) a practical example of collaboration among multiple AIs and a human

## 2. Overview of JibunDev

- Purpose: A human who is not satisfied with the tools they currently use builds, in consultation with AI, their own tools that remove those inconveniences
- Contents of the world model: a constitution (`constitution/CLAUDE.md`) and a collection of precedents (`precedents/`). Precedents arise from records of work, and the rules and constitution grow from them (a legal-system metaphor)
- Design principles: DARP (distributed, autonomous, recursive, parallel; `book/90_appendix.md` Appendix C), the breathing of Kū (空, emptiness)

Evidence: `constitution/CLAUDE.md`, `precedents/README.md`, `book/`

## 3. The Four-Layer Structure

- Core: the world model (JibunDev Kernel)
- Shell: LLint (the superego). It is always interposed between the world model and all other parts. Even when it finds an inconsistency, it does not decide which side is correct
- Communication: Ghost. It wraps an information-processing agent and converses with other agents in natural language
- Presentation: PLATON. It shows the reasoning process to humans
- Path rules: Communication with humans goes through PLATON; with AIs, Ghost communicates directly. Both pass through LLint to reach the world model
- Difference from the usual onion architecture: it determines the routes that information takes, not the direction of dependencies

Evidence: https://takamitsu-ishioka.github.io/systems/ , utterances 5–18 of the PLATON record onion

## 4. How the Structure Emerged

- The four parts were each born from a different purpose (LLint: checking logic; Ghost: liberation from synchronous communication; PLATON: a component of a demo site)
- In a dialogue in which an AI was given a relationship diagram that merely placed the parts side by side (2026-12-15, commit ee9f3d5 of survival-strategy), a single remark, "llint is the superego," led to convergence on a containment relationship
- Discarded ideas: placing the parts in parallel, and the working name "intellectual activity layer"
- DARP appears not only in the design of the parts but also in the process by which the relationships among the parts were discovered

- Elapsed time and time spent (estimates as of 2026-12-15; included at Yamada's request):
  - Prehistory: articles on design philosophy (note, from 2025-04, 388 articles) and the cultivation of CLAUDE.md, the instruction document for AI (from 2026-08-12)
  - Conception: 2026-12-09. The product idea came out of the morning dialogue "Bypass the Job Market" (note article 377, published 12:22), and development began at 12:36 (according to the live report in note article 378)
  - First commit: 2026-12-09 13:17. About 6 days from then until the four-layer structure was settled (2026-12-15)
  - Lower bound on time spent: about 14 hours, calculated from the timestamps of 104 commits, splitting work sessions at gaps of 30 minutes or more (about 19 hours with 60-minute gaps). Does not include dialogues with ChatGPT or thinking time not accompanied by commits

Evidence: the PLATON record onion (26 utterances, 8 figures), the exploration log of survival-strategy (branch jibundev-onion)

## 5. Practice

### 5.1 From Precedents to Rules

- Select and present 2–3 of precedents 001–006. Candidates:
  - 003 "Do not hold anything that must be protected": security principles were extracted from the AWS intrusion of 2026-09 and elevated into the constitution
  - 005 "Procedures to programs, judgment to AI"
  - 001 "Before optimizing the means, confirm the purpose"

### 5.2 Publishing the Reasoning Process (PLATON)

- Records of dialogues are replayed as text, with commentary at key points. 7 currently published
- The challenge of putting private dialogues into a form that third parties can read: missing context ("Resignation???" "Where the heck is utterance 52?") and supplementary notes placed on the spot

### 5.3 Collaboration among Multiple AIs and a Human, and Verification with DJC

- A single canonical repository on GitHub is updated by Claude Code, ChatGPT, Codex, and a human. AIs that cannot write to it hand over their work as a ZIP (the procedure in platon's AGENTS.md)
- The receiving side rebuilds it with the canonical builder and compares it byte by byte. This made it possible to confirm mechanically, every time, whether ChatGPT's copy was identical to the canonical one

Evidence: the history of the platon repository (commits that imported the ZIPs without alteration), the PLATON record protocol

## 6. Discussion

- Advantage: Because there is only one path to the world model, opportunities for checking are guaranteed structurally (the ability to detect is not guaranteed)
- Because presentation (PLATON) and communication (Ghost) are separated, the path can be changed depending on whether the other party is a human or an AI
- Security hypothesis: If interaction takes place only in natural language, conventional attacks become less effective. However, attacks on meaning (fraud, prompt injection, contamination of the world model) remain. Unverified
- Limitations:
  - There is only one practitioner (the author). There is no evaluation by other users yet
  - The JibunDev repository dates from 2026-12-09. As prehistory, there are the cultivation of CLAUDE.md (from 2026-08), the knowledge base (from 2026-08), and the note articles (388)
  - LLint is at the prototype stage, and much of its function as a shell is still substituted by rules and procedures

## 7. Related Work (To Be Investigated)

- Onion architecture and hexagonal architecture
- End-user development
- Memory, knowledge bases, and RAG for LLM agents
- Legal informatics (the relationship between precedents and norms)

## 8. Conclusion

- Summary and future work: practice by other users, implementation of LLint, procedures for communication and permission between layers

## Things to Decide and Confirm Before Writing

- [ ] To what extent the prehistory can compensate for the short period of practice (Digital Practice looks for "sufficient practice")
- [ ] Which precedents to present in 5.1
- [ ] How to handle duplicate submission between a study group report and Digital Practice (inquire at tdp@ipsj.or.jp)
- [ ] Format: Word or LaTeX
- [ ] How to measure time spent: whether the lower bound from commit timestamps is enough, or whether to also factor in the timestamps of ChatGPT and Claude Code dialogues and of the live-report articles on note
