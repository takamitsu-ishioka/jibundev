# Candidate Related Work

Status: On 2026-12-15, bibliographic details and abstracts were checked on arXiv, authors' pages, and Crossref (the full texts have not been read). Only McKeeman could not be verified against the original source.  
The "Reliability of source" column: "Confirmed" means the bibliographic details were verified on the original page or on Crossref; "Memory" means they rely on Claude Code's memory.  

## 1. Structure (4 Layers / Onion)

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| J. Palermo, The Onion Architecture (blog, 2008) | A structure that aligns the direction of dependencies inward. This paper differs in that it determines the pathways of information rather than dependencies | Confirmed |
| A. Cockburn, Hexagonal Architecture (Ports and Adapters, 2005) | The idea of separating the core from the outside world. Ghost and PLATON can also be viewed as adapters | Confirmed |

## 2. Context and Norms Given to AI

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| Chatlatanagulchai et al., Agent READMEs: An Empirical Study of Context Files for Agentic Coding (arXiv 2511.12884) | A survey of the actual state of 2,303 context files (CLAUDE.md, AGENTS.md, etc.) in 1,925 repositories. The constitution in this paper corresponds to the practice of cultivating this kind of file as a world model | Confirmed |
| Context Engineering for AI Agents in Open-Source Software (arXiv 2510.21413) | A report that there is not yet a fixed structure for how to write AGENTS.md | Confirmed |
| M. Galster, S. Mohsenimofidi, J. L. Lulla et al. (arXiv 2602.14690, 2026) | Classifies configuration mechanisms into 8 types across 2,853 repositories. Context files are the mainstream (titled Harness Engineering for Agentic AI Coding Tools; the conference version is AIware 2026) | Confirmed |
| Lulla et al., On the Impact of AGENTS.md Files on the Efficiency of AI Coding Agents (arXiv 2601.20404, 2026) | A small-scale experiment showing that the presence of AGENTS.md reduces execution time and tokens | Confirmed |
| Y. Bai et al., Constitutional AI: Harmlessness from AI Feedback (arXiv 2212.08073, 2022) | Directs AI behavior with a "constitution." This paper differs in that its constitution is given per user at runtime rather than at training time, and is cultivated from case precedents | Confirmed |

## 3. Externalization of Memory and Knowledge

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| P. Lewis et al., Retrieval-Augmented Generation (NeurIPS 2020) | Generates by retrieving external knowledge. In this paper, the world model is placed not as a target of retrieval but as a core that passes through inspection (LLint) | Confirmed |
| C. Packer et al., MemGPT (arXiv 2310.08560, 2023) | Gives LLMs hierarchical memory | Memory (not cited in the main text) |
| J. S. Park et al., Generative Agents (UIST 2023) | Agents with memory, reflection, and planning | Memory (not cited in the main text) |
| J. Kolodner, Case-Based Reasoning (1993) | Reasoning from cases. Corresponds to the case-law collection in this paper | Confirmed |

## 4. Verification (DJC)

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| A. Avizienis, The N-Version Approach to Fault-Tolerant Software (IEEE TSE, 1985) | Tolerates errors through multiple independently created versions. A precursor idea to DJC | Confirmed |
| W. M. McKeeman, Differential Testing for Software (Digital Technical Journal, 1998) | Finds errors by comparing the outputs of multiple implementations | Memory (volume, issue, and pages not verified) |

## 5. Safety (Natural-Language Boundary)

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| K. Greshake et al., Not What You've Signed Up For (indirect prompt injection, AISec 2023) | A representative attack on meaning that remains even when restricted to natural language | Confirmed |

## 6. End-User Development

| Reference | Relation to this paper | Reliability of source |
|---|---|---|
| H. Lieberman, F. Paternò, V. Wulf (eds.), End User Development (Springer, 2006) | Foundations of research on users building their own tools | Confirmed |
| I. Weber, Feasibility of AI-Assisted Programming for End-User Development (arXiv 2512.05666, LNNS 2026) | Feasibility of non-programmers building work tools with generative AI | Confirmed |
| Information Processing Society of Japan Journal Vol.66 No.2 (2025-02), special feature "Introducing Generative AI into Real Society and the Barriers to Overcome" (Digital Practice Corner) | A special feature on the practical adoption of generative AI, aimed at the readership of the same journal | Confirmed |

## Positioning of This Paper (Tentative)

Surveys of the actual state of context files are increasing, but within the scope of this search, I found no report presenting them as a structure that cultivates a per-user world model from case precedents and allows it to be touched only through an inspection layer. However, the search was shallow, so I will investigate again before submission.
