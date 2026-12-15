# JibunDev's Paper

This is the working area for turning JibunDev into a paper and presenting it at the Information Processing Society of Japan (IPSJ).  
The purpose is to add authority in order to raise JibunDev's profile (decision by Kisaburo Yamada, 2026-12-15).  

## What Has Been Decided

- Venue: IPSJ (because it is not only about AI)
- Core: Proposal A, "JibunDev, an Intellectual Production Support Environment Centered on a World Model: A Four-Layer Structure That Emerged Bottom-Up"
- Chapters of evidence: PLATON (making the reasoning process public) and DJC (verification through the convergence of independent implementations)
- Approach: Write one manuscript and submit it to Digital Practice (peer-reviewed, rolling submissions) as soon as it is finished. Shorten the same content and also apply to the March session of the Special Interest Group on Information Systems and Social Environment (IS)
- Kisaburo Yamada will bear the costs. Before paying, show him an estimate, regardless of the amount
- The earlier the submission, the better
- 2026-12-15: Submitted to the journal Digital Practice (by email to tdp@ipsj.or.jp; attachments: PDF, the full set of LaTeX sources, and the submitter checklist). Awaiting the receipt (reception number)
- 2026-12-15: Decided to submit to Digital Practice immediately, without sending the inquiry (on double submission and the notation of author names). Presentation at the IS study group is on hold while the submission is under review (because the handling of double submission is unclear)

Discarded proposals (as the core): B, "DJC alone"; C, "From Precedents to a Constitution"; D, "PLATON alone"; E, "Purpose, Not Requirements". C and E are candidates for a second paper.  
The background is in the exploration log of survival-strategy (branch jibundev-paper).  

## Conditions of the Venues (confirmed on the official pages on 2026-12-15)

### Journal Digital Practice (General Papers)

- Eligibility to submit: None (non-members are also welcome)
- Submission fee: None
- Publication fee: 14,300 yen per page for Japanese papers (only when accepted). No mention of a member discount was found
- Length: Standard 8 pages (two-column). There is no numerical upper limit, but if a paper greatly exceeds it, revisions may be requested
- Format: Word or LaTeX (the journal's style; 7.2 journal pages correspond to 8 DP pages). Attach a PDF
- Submission: By email (subject: 【新規論文投稿】デジタルプラクティス). Attach the submitter checklist (Word). Copyright transfer agreement after acceptance
- Review: Single-blind. Decisions are accept, conditional accept, or reject. Conditional acceptance is allowed up to 2 times. No time frame is stated
- Double submission: Papers with the same content as one under submission to a peer-reviewed publication, or already published in or accepted by an academic journal, will not be reviewed. It does not say whether a study group's research report falls under this (inquire to confirm)

Sources: https://www.ipsj.or.jp/dp/submit/guideline.html , https://www.ipsj.or.jp/dp/index.html , https://www.ipsj.or.jp/dp/submit/dp-ippan.html  

### Special Interest Group on Information Systems and Social Environment (IS), 179th Meeting

- Dates: 2027-03-11 to 12; venue undecided (near Tokyo)
- Application deadline: early 2027-01; manuscript deadline: early 2027-02
- As of 2026-12-15, the call-for-papers page does not yet exist (404). Venue, online participation, participation fee, and page count are unconfirmed
- Reference for the participation fee: for the 177th meeting, non-members (general) paid 3,300 yen. Presenters also pay

Source: https://ipsj-is.jp/  

## Cost Estimate

| Item | Amount | Notes |
|---|---|---|
| IS study group participation fee | 3,300 yen | Amount for the 177th meeting. The 179th is unconfirmed |
| Digital Practice submission fee | 0 yen | |
| Digital Practice publication fee | 14,300 yen × number of pages | Only when accepted. 114,400 yen for 8 pages (estimated) |
| Annual fee for a regular member | 10,800 yen | Optional. Amount from 2025 materials |
| Transportation to the venue | Undecided | Only if presenting is possible only at the venue |

## Material for Revising the Paper

- Section 4.1 (Origin of the Components) and Table 2: The starting point of the four-layer structure. On 2026-12-12 at 09:20, a former colleague replied on the mailing list, "I use a paid Claude plan, but I don't use Windows." → The author begins considering a Mac version → In a long dialogue with ChatGPT, "it would be enough to separate the JibunDev core from the installer" → In a further long dialogue, the four-layer model (12-15). Evidence that the structure emerged not from a prior design but from a single remark from outside. The raw record of the dialogue with ChatGPT has not been saved

## Files

| File | Contents |
|---|---|
| `outline.md` | Chapter structure and the evidence for each chapter |
| `draft.md` | First draft of the main text (not yet proofread). Public: https://jibundev.starship.jp/paper/draft.html |
| `fig1_onion.svg` | Figure 1 (four-layer structure) |
| `biography.md` | The author's biography (to be included in the final manuscript after acceptance) |
| `related_work.md` | Candidates for related work (unread. Verify against the originals before citing) |
| `inquiry_double_submission.md` | Draft of the inquiry about the handling of double submission (unsent) |

The lower bound of working time can be recomputed with `tools/worktime_commits_measure.sh`. Example: `printf '%s\n' ~/projects/jibundev ~/projects/platon ~/projects/takamitsu-ishioka.github.io ~/projects/survival-strategy:platon | tools/worktime_commits_measure.sh 30 tsv`
