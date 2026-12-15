# Chapter Outline (Draft A)

Title (provisional): JibunDev, an Intellectual Production Support Environment Centered on a World Model ―― A Four-Layer Structure That Grew Spontaneously from the Bottom Up  
Length: The standard 8 pages (two-column) for Digital Practice  
Type: Practice report. Rather than the novelty of the technology, show whether the practice is useful  

## 1. Introduction

- Background: Most LLM-based development support is built as a tool for speeding up individual tasks
- Problem: AI does not have the user's context (ways of thinking, rules, past decisions), so the user must either explain it again each time or adapt to the AI's generic answers
- Claim of this paper: We report JibunDev, an environment that places the user's context at its core as a world model, with layers of inspection, communication, and presentation arranged concentrically around it. This structure was not designed in advance; it was discovered from components built for separate purposes
- Contributions: (1) The four-layer structure and its path rules, (2) A public record of the process by which the structure emerged spontaneously, (3) Practical examples of collaboration between multiple AIs and humans

## 2. Overview of JibunDev

- Purpose: People who are dissatisfied with the tools they currently use build, in consultation with AI, their own tools to eliminate those inconveniences
- Contents of the world model: A constitution (`constitution/CLAUDE.md`) and a collection of precedents (`precedents/`). Precedents arise from work records, and rules and the constitution grow from them (an analogy to a legal system)
- Design principles: DARP (Distributed, Autonomous, Recursive, Parallel; `book/90_appendix.md`, Appendix C), the breathing of Emptiness (空, kū)

Evidence: `constitution/CLAUDE.md`, `precedents/README.md`, `book/`

## 3. The Four-Layer Structure

- Core: The world model (JibunDev Kernel)
- Shell: LLint (the superego). It always sits between the world model and all other components. Even when it finds an inconsistency, it does not decide which side is correct
- Communication: Ghost. It wraps an information-processing agent and converses with other agents in natural language
- Presentation: PLATON. It shows the process of reasoning to humans
- Path rules: Humans go through PLATON; AIs go directly through Ghost. To reach the world model, both go through LLint
- Difference from general onion architecture: It specifies the paths along which information flows, not the direction of dependencies

Evidence: https://takamitsu-ishioka.github.io/systems/ , PLATON record "onion," utterances 5–18

## 4. The Process by Which the Structure Emerged Spontaneously

- Each of the four components arose from a separate purpose (LLint: checking logic; Ghost: release from synchronous communication; PLATON: a component of a demo site)
- In a dialogue in which an AI was made to read a relationship diagram that merely lined up the components (2026-12-15, commit ee9f3d5 of survival-strategy), the single remark "llint is the superego" led to convergence on an inclusion relationship
- Discarded ideas: the idea of arranging the components in parallel, and the working name "intellectual activity layer"
- DARP appears not only in the design of the components but also in the process by which the relationships among components were discovered

- Elapsed time and time required (an estimate as of 2026-12-15; included at Yamada's request):
  - Prehistory: articles on design philosophy (note, from 2025-04, 388 articles) and cultivation of CLAUDE.md, the instruction file for the AI (from 2026-08-12)
  - Inception: 2026-12-09. A product concept emerged from the morning dialogue "Bypass the Job Market" (note article 377, published 12:22), and development began at 12:36 (according to the live account in note article 378)
  - First commit: 2026-12-09 13:17. From there until the four-layer structure was settled (2026-12-15), about 6 days
  - Lower bound on time required: From the timestamps of 104 commits, about 14 hours when work is divided at gaps of 30 minutes or more (about 19 hours if the gap is set to 60 minutes; can be recomputed with `tools/worktime_commits_measure.sh`). This does not include dialogues with ChatGPT or time spent thinking without commits

Evidence: PLATON record "onion" (26 utterances, 8 figures), exploration log of survival-strategy (branch jibundev-onion)

## 5. Practice

### 5.1 From Precedents to Rules

- Select and present 2–3 of precedents 001–006. Candidates:
  - 003 "Do not hold anything you must protect": Extracted a security principle from the September 2026 AWS intrusion and elevated it into the constitution
  - 005 "Procedures are programs; judgment is for the AI"
  - 001 "Before optimizing the means, confirm the purpose"

### 5.2 Publishing the Reasoning Process (PLATON)

- Replay dialogue records verbatim, with commentary at key points. 7 are currently public
- Challenge of making private dialogues readable by third parties: missing context ("Resigned???" "Where the heck is utterance 52?") and the supplementary notes placed on the spot

### 5.3 Collaboration Between Multiple AIs and Humans, and Verification by DJC

- A single canonical copy on GitHub is updated by Claude Code, ChatGPT, Codex, and humans. AIs that cannot write to it hand over work as a ZIP (the procedure in platon's AGENTS.md)
- The receiving side reassembles it with the canonical builder and checks it byte for byte. It was possible to mechanically confirm each time whether ChatGPT's copy was identical to the canonical one

Evidence: History of the platon repository (commits that took in ZIPs without modification), PLATON record "protocol"

## 6. Discussion

- Advantage: Because there is only one path to the world model, opportunities for inspection are guaranteed structurally (the capability of detection is not guaranteed)
- Because presentation (PLATON) and communication (Ghost) are separated, the path can be varied depending on whether the counterpart is a human or an AI
- Security hypothesis: If dialogue takes place only in natural language, conventional attacks become less effective. However, attacks on meaning (fraud, prompt injection, contamination of the world model) remain. Unverified
- Limitations:
  - There is only one practitioner (the author). There has been no evaluation with other users yet
  - JibunDev's repository dates from 2026-12-09. As prehistory, there are the cultivation of CLAUDE.md (from 2026-08), the knowledge base (from 2026-08), and note articles (388)
  - LLint is at the prototype stage, and much of its function as a shell is still substituted by rules and procedures

## 7. Related Work (to be investigated)

- Onion architecture and hexagonal architecture
- End-user development
- Memory, knowledge bases, and RAG for LLM agents
- Legal informatics (the relationship between precedents and norms)

## 8. Conclusion

- Summary and future work: practice with other users, implementation of LLint, and procedures for communication and permissions between layers

## Things to Decide or Confirm Before Writing

- [ ] How far the prehistory can compensate for the short period of practice (Digital Practice looks for "sufficient practice")
- [ ] The precedents to present in 5.1
- [ ] Handling of dual submission between the study-group report and Digital Practice (inquire at tdp@ipsj.or.jp)
- [ ] Format: Word or LaTeX
- [ ] How to measure time required: whether a lower bound from commit timestamps is sufficient. Whether to also include the timestamps of dialogues with ChatGPT and Claude Code, and of the live-account articles on note
