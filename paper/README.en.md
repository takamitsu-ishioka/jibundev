# A Paper on JibunDev

A working space for turning JibunDev into a paper and presenting it at the Information Processing Society of Japan (IPSJ).  
The goal is to build authority in order to raise JibunDev's profile (decided by Kisaburo Yamada, 2026-12-15).  

## Decisions Made

- Venue: IPSJ (since this is not only about AI)
- Core: Proposal A, "JibunDev, an Intellectual Production Support Environment Centered on a World Model: A 4-Layer Structure That Grew Bottom-Up"
- Evidence chapters: PLATON (disclosure of the reasoning process) and DJC (verification through the convergence of independent implementations)
- Approach: Write one manuscript and submit it to Digital Practice (peer-reviewed, rolling submissions) as soon as it is finished. Shorten the same content and also apply to the March session of the Information Systems and Social Environment Study Group (IS)
- Costs are borne by Kisaburo Yamada. Before paying, regardless of the amount, show him an estimate
- The earlier the submission, the better
- `draft.md` is always kept at the latest version as of that time, whether or not it will be submitted. When it is needed, the latest version at that time is submitted as is (decided by Kisaburo Yamada, 2026-12-17). The version submitted on 2026-12-15 is at commit `87a7dba`
- 2026-12-15: Submitted to the journal Digital Practice (by email to tdp@ipsj.or.jp. Attachments: PDF, the full set of LaTeX source files, and the author checklist). Waiting for the receipt (submission number)
- 2026-12-15: Decided to submit to Digital Practice immediately, without sending the inquiries (double submission, author name notation). Presentation at the IS study group is on hold while the submission is under review (because the handling of double submission is unclear)

Discarded proposals (as the core): B "DJC alone," C "From Precedents to Constitution," D "PLATON alone," E "Purpose, Not Requirements." C and E are candidates for a second paper.  
The history is in the exploration log of survival-strategy (branch jibundev-paper).  

## Conditions of the Venues (confirmed on the official pages on 2026-12-15)

### Journal Digital Practice (General Papers)

- Eligibility to submit: None required (non-members are also welcome)
- Submission fee: None
- Publication fee: 14,300 yen per page for Japanese papers (only when accepted). No mention of a member discount was found
- Length: Standard 8 pages (two-column). There is no numerical upper limit, but if substantially exceeded, revisions may be requested
- Format: Word or LaTeX (the journal's style. The journal's 7.2 pages correspond to DP's 8 pages). Attach a PDF
- Submission: By email (subject line "【新規論文投稿】デジタルプラクティス"). Attach the author checklist (Word). After acceptance, a copyright transfer agreement
- Review: Single-blind. Decisions are accept, conditional accept, or reject. Conditional acceptance is allowed up to 2 times. No period is stated
- Double submission: Papers with the same content as one currently submitted to a refereed publication, or already published or accepted in an academic journal, will not be reviewed. It is not stated whether a study group's research report counts as such (confirm by inquiry)

Sources: https://www.ipsj.or.jp/dp/submit/guideline.html , https://www.ipsj.or.jp/dp/index.html , https://www.ipsj.or.jp/dp/submit/dp-ippan.html  

### Information Systems and Social Environment Study Group (IS), 179th Meeting

- Dates: 2027-03-11 to 12, venue undecided (near Tokyo)
- Application deadline: early 2027-01, manuscript deadline: early 2027-02
- The call-for-papers page did not yet exist as of 2026-12-15 (404). Venue, online participation, participation fee, and page count are unconfirmed
- Reference for the participation fee: the non-member (general) fee for the 177th meeting was 3,300 yen. Presenters also pay

Source: https://ipsj-is.jp/  

## Cost Estimate

| Item | Amount | Notes |
|---|---|---|
| IS study group participation fee | 3,300 yen | The amount for the 177th meeting. The 179th is unconfirmed |
| Digital Practice submission fee | 0 yen | |
| Digital Practice publication fee | 14,300 yen × number of pages | Only when accepted. 114,400 yen for 8 pages (estimated) |
| Regular member annual fee | 10,800 yen | Optional. The amount from 2025 materials |
| Travel to the venue | Undecided | Only if presenting is possible only at the venue |

## Materials for Revising the Paper

- Section 4.1 (Origin of the Components) and Table 2: The starting point of the 4-layer structure. At 09:20 on 2026-12-12, a former colleague replied on the mailing list, "I use a paid Claude plan, but I don't use Windows." → The author begins considering a Mac version → In a long dialogue with ChatGPT, "it would be enough to separate the JibunDev core from the installer" → In a further long dialogue, the 4-layer model (12-15). Evidence that the structure grew organically from a remark from outside, rather than from a prior design. The intermediate dialogue with ChatGPT has not been preserved (confirmed 2026-12-15). To be shown through the starting-point email, the end-point PLATON record "Birth of the Onion," and the author's testimony
- Abstract, Section 3.1, Figure 1, Section 3.2, Section 4.2, Section 6.1, Section 6.3: On 2026-12-17 the path rules were changed from "human or AI" to "internal or external," and `draft.md` was updated accordingly. The submitted version differs here, so this change has to be explained when revising in response to reviews
- Section 3.1 (the description of PLATON) and Section 6.3 (the limitation that the implementation has not caught up with the structure): on 2026-12-19, `draft.md` was updated to say that LLint, Ghost, and PLATON are now connected. In the submitted version, PLATON is the layer that "shows the reasoning process to humans," with no mention of an entry that takes questions, and Section 6.3 has no item saying that the implementation has not caught up with the structure (it was added in the 12-17 update). Both points must be explained when revising in reply to the reviewers

## Files

| File | Contents |
|---|---|
| `outline.md` | Chapter structure and the evidence for each chapter |
| `draft.md` | Main text, always the latest version (unreviewed). Public: https://jibundev.starship.jp/paper/draft.html |
| `fig1_onion.svg` | Figure 1 (4-layer structure) |
| `biography.md` | The author's biography (to be included in the final manuscript after acceptance) |
| `related_work.md` | Candidates for related work (unread. Verify against the original sources before citing) |
| `inquiry_double_submission.md` | Draft of the inquiry about the handling of double submission (unsent) |

The lower bound of the working time can be recomputed with `tools/worktime_commits_measure.sh`. Example: `printf '%s\n' ~/projects/jibundev ~/projects/platon ~/projects/takamitsu-ishioka.github.io ~/projects/survival-strategy:platon | tools/worktime_commits_measure.sh 30 tsv`
