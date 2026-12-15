# Candidate Related Work

Status: A list of candidates. None of them has been read in full yet. Before citing, verify the bibliographic details and contents against the original sources.  
Column "Reliability of source": "Search" means existence was confirmed by web search on 2026-12-15; "Memory" means it comes from Claude Code's memory (needs verification).  

## 1. Structure (4 Layers / Onion)

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| J. Palermo, The Onion Architecture (blog, 2008) | A structure that aligns the direction of dependencies inward. This paper differs in that it determines the paths along which information flows, rather than dependencies | Memory |
| A. Cockburn, Hexagonal Architecture (Ports and Adapters, 2005) | The idea of separating the core from the outside world. Ghost and PLATON can also be seen as adapters | Memory |

## 2. Context and Norms Given to AI

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| Chatlatanagulchai et al., Agent READMEs: An Empirical Study of Context Files for Agentic Coding (arXiv 2511.12884) | An empirical survey of 2,303 context files (CLAUDE.md, AGENTS.md, etc.) across 1,925 repositories. The constitution in this paper corresponds to the practice of growing this kind of file as a world model | Search |
| Context Engineering for AI Agents in Open-Source Software (arXiv 2510.21413) | A report that there is not yet a fixed structure for how to write AGENTS.md | Search |
| Mohsenimofidi et al. (arXiv 2602.14690, 2026) | Classifies configuration mechanisms into 8 types across 2,923 repositories. Context files are the mainstream | Search |
| Lulla et al., On the Impact of AGENTS.md Files on the Efficiency of AI Coding Agents (arXiv 2601.20404, 2026) | A small-scale experiment showing that having an AGENTS.md reduces execution time and tokens | Search |
| Y. Bai et al., Constitutional AI: Harmlessness from AI Feedback (arXiv 2212.08073, 2022) | Steers AI behavior with a "constitution." The constitution in this paper differs in that it is given per user at runtime rather than at training time, and is grown from case precedents | Memory |

## 3. Externalizing Memory and Knowledge

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| P. Lewis et al., Retrieval-Augmented Generation (NeurIPS 2020) | Retrieves external knowledge and generates from it. The world model in this paper is placed not as a target of retrieval but as a core that passes through inspection (LLint) | Memory |
| C. Packer et al., MemGPT (arXiv 2310.08560, 2023) | Gives LLMs hierarchical memory | Memory |
| J. S. Park et al., Generative Agents (UIST 2023) | Agents with memory, reflection, and planning | Memory |
| J. Kolodner, Case-Based Reasoning (1993) | Reasoning from cases. Corresponds to the case-precedent collection in this paper | Memory |

## 4. Verification (DJC)

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| A. Avizienis, The N-Version Approach to Fault-Tolerant Software (IEEE TSE, 1985) | Tolerating errors through multiple independently built versions. A precursor idea to DJC | Memory |
| W. M. McKeeman, Differential Testing for Software (Digital Technical Journal, 1998) | Finds errors by comparing the outputs of multiple implementations | Memory |

## 5. Safety (Boundary of Natural Language)

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| K. Greshake et al., Not What You've Signed Up For (indirect prompt injection, AISec 2023) | A representative attack on meaning that remains even when restricted to natural language | Memory |

## 6. End-User Development

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| H. Lieberman, F. Paternò, V. Wulf (eds.), End User Development (Springer, 2006) | A foundation of research on users building their own tools | Memory |
| AI-assisted end-user coding (arXiv 2512.05666, accepted at NLPIR 2025) | Feasibility of non-programmers building work tools with generative AI | Search |
| IPSJ Magazine Vol.66 No.2 (2025-02) special feature "Introducing Generative AI into the Real World and the Barriers to Overcome" (Digital Practice Corner) | A special feature on practical adoption of generative AI, aimed at the same journal's readership | Search |

## Positioning of This Paper (Tentative)

Surveys of context files are increasing, but within the scope of this search, I found no report that presents a structure in which such files are grown from case precedents as a per-user world model and can be touched only through an inspection layer. However, the search was shallow, so I will investigate again before submission.
