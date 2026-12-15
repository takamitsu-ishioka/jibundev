# The JibunDev Paper

A working space for turning JibunDev into a paper and presenting it at the Information Processing Society of Japan (IPSJ).  
The purpose is to build authority in order to raise JibunDev's profile (decided by Kisaburo Yamada, 2026-12-15).  

## What Has Been Decided

- Venue: Information Processing Society of Japan (since this is not only about AI)
- Core: Proposal A, "JibunDev, an Intellectual Production Support Environment Centered on a World Model: A Four-Layer Structure That Emerged Bottom-Up"
- Chapters of evidence: PLATON (publishing the reasoning process) and DJC (verification through the convergence of independent implementations)
- Approach: Write one manuscript and submit it to Digital Practice (peer-reviewed, rolling submissions) as soon as it is finished. Shorten the same content and also apply to the March session of the Special Interest Group on Information Systems and Social Environment (IS)
- Costs are borne by Kisaburo Yamada. Show him an estimate before paying, regardless of the amount
- The earlier the submission, the better

Proposals discarded (as the core): B "DJC alone", C "From case law to constitution", D "PLATON alone", E "Purposes, not requirements". C and E are candidates for a second paper.  
The background is in the exploration log of survival-strategy (branch jibundev-paper).  

## Conditions of the Venues (confirmed on the official pages on 2026-12-15)

### Journal Digital Practice (Regular Papers)

- Eligibility to submit: None required (non-members may also submit)
- Submission fee: None
- Publication fee: 14,300 yen per page for Japanese-language papers (only when accepted). No member discount was found
- Length: Standard of 8 pages (two-column). There is no numerical upper limit, but if a paper greatly exceeds it, revisions may be requested
- Format: Word or LaTeX (the journal's style. 7.2 journal pages correspond to 8 DP pages). Attach a PDF
- Submission: By email (subject line "【新規論文投稿】デジタルプラクティス"). Attach the submitter's checklist (Word). A copyright transfer agreement follows acceptance
- Review: Single-blind. The outcomes are acceptance, conditional acceptance, and rejection. Conditional acceptance is allowed up to 2 times. No period is stated
- Double submission: Papers with the same content as those under submission to a peer-reviewed publication, or already published or accepted in an academic journal, will not be reviewed. It is not stated whether a research report of a SIG (研究会) falls under this (confirm by inquiry)

Sources: https://www.ipsj.or.jp/dp/submit/guideline.html , https://www.ipsj.or.jp/dp/index.html , https://www.ipsj.or.jp/dp/submit/dp-ippan.html  

### Special Interest Group on Information Systems and Social Environment (IS), 179th Meeting

- Dates: 2027-03-11 to 12; venue undecided (near Tokyo)
- Application deadline: early 2027-01; manuscript deadline: early 2027-02
- As of 2026-12-15, the call-for-papers page does not yet exist (404). Venue, online participation, participation fee, and page count are unconfirmed
- Reference for participation fee: for the 177th meeting, non-members (general) paid 3,300 yen. Presenters also pay

Source: https://ipsj-is.jp/  

## Cost Estimate

| Item | Amount | Notes |
|---|---|---|
| IS SIG participation fee | 3,300 yen | Amount for the 177th meeting. The 179th is unconfirmed |
| Digital Practice submission fee | 0 yen | |
| Digital Practice publication fee | 14,300 yen × number of pages | Only when accepted. 114,400 yen for 8 pages (estimated) |
| Regular member annual fee | 10,800 yen | Optional. Amount from 2025 materials |
| Travel to the venue | Undecided | Only if presenting is possible only in person |

## Files

| File | Contents |
|---|---|
| `outline.md` | Chapter structure and the evidence for each chapter |
| `related_work.md` | Candidate related work (unread. Verify against the originals before citing) |
| `inquiry_double_submission.md` | Draft of the inquiry about the handling of double submission (not yet sent) |

The lower bound of the time required can be recalculated with `tools/worktime_commits_measure.sh`. Example: `printf '%s\n' ~/projects/jibundev ~/projects/platon ~/projects/takamitsu-ishioka.github.io ~/projects/survival-strategy:platon | tools/worktime_commits_measure.sh 30 tsv`
