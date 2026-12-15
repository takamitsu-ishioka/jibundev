# JibunDev Paper

A working space for turning JibunDev into a paper and presenting it at the Information Processing Society of Japan (IPSJ).  
The purpose is to build authority in order to raise JibunDev's visibility (2026-12-15, decision by Kisaburo Yamada).  

## Decisions Made

- Venue: IPSJ (since it is not only about AI)
- Core: Proposal A, "JibunDev, an Intellectual Production Support Environment Centered on a World Model: A Four-Layer Structure That Grew Spontaneously from the Bottom Up"
- Chapters of evidence: PLATON (publishing the reasoning process) and DJC (verification through the convergence of independent implementations)
- Approach: Write one manuscript and submit it to Digital Practice (peer-reviewed, rolling submissions) as soon as it is finished. Shorten the same content and also apply to the March session of the Special Interest Group on Information Systems and Social Environment (IS)
- Kisaburo Yamada bears the costs. Before paying, show him an estimate, regardless of the amount
- The earlier the submission, the better
- 2026-12-15: Submitted to the journal Digital Practice (by e-mail to tdp@ipsj.or.jp. Attachments: PDF, the full set of LaTeX sources, and the author's submission checklist). Waiting for the receipt (acceptance number)
- 2026-12-15: Decided to submit to Digital Practice right away, without sending the inquiry (on double submission and the notation of author names). Presenting at the IS SIG is on hold while the paper is under submission (because it is unclear how double submission is treated)

Rejected proposals (as the core): B "DJC alone", C "From Case Law to Constitution", D "PLATON alone", E "Purpose, Not Requirements". C and E are candidates for a second paper.  
The history is in the exploration log of survival-strategy (branch jibundev-paper).  

## Conditions of the Venues (confirmed on the official pages on 2026-12-15)

### Journal Digital Practice (General Papers)

- Submission eligibility: None required (non-members may also submit)
- Submission fee: None
- Publication fee: 14,300 yen per page for Japanese papers (only when accepted). No member discount was found in the documentation
- Length: Standard 8 pages (two-column). There is no numerical upper limit, but substantially exceeding it may lead to a request for revision
- Format: Word or LaTeX (the journal's style. 7.2 pages of the journal correspond to 8 pages of DP). Attach a PDF
- Submission: By e-mail (subject line "【新規論文投稿】デジタルプラクティス"). Attach the author's submission checklist (Word). After acceptance, a copyright transfer agreement
- Review: Single-blind. The decision is accept, conditional accept, or reject. Conditional acceptance is allowed up to 2 times. No time frame is stated
- Double submission: Content identical to a paper under submission to a peer-reviewed publication, or to a paper already published or accepted in an academic journal, will not be reviewed. It is not stated whether a SIG research report falls under this (to be confirmed by inquiry)

Sources: https://www.ipsj.or.jp/dp/submit/guideline.html , https://www.ipsj.or.jp/dp/index.html , https://www.ipsj.or.jp/dp/submit/dp-ippan.html  

### Special Interest Group on Information Systems and Social Environment (IS), 179th Meeting

- Schedule: 2027-03-11 to 12, venue to be determined (near Tokyo)
- Application deadline: early 2027-01; manuscript deadline: early 2027-02
- As of 2026-12-15, the call-for-papers page does not yet exist (404). Venue, online participation, participation fee, and page count are unconfirmed
- Reference for the participation fee: for the 177th meeting, non-members (general) paid 3,300 yen. Presenters also pay

Source: https://ipsj-is.jp/  

## Cost Estimate

| Item | Amount | Notes |
|---|---|---|
| IS SIG participation fee | 3,300 yen | Amount for the 177th meeting. 179th unconfirmed |
| Digital Practice submission fee | 0 yen | |
| Digital Practice publication fee | 14,300 yen × number of pages | Only when accepted. 114,400 yen for 8 pages (estimate) |
| Regular member annual fee | 10,800 yen | Optional. Amount from 2025 materials |
| Travel to the venue | To be determined | Only if presenting is possible only on-site |

## Files

| File | Contents |
|---|---|
| `outline.md` | Chapter structure and the evidence for each chapter |
| `draft.md` | First draft of the main text (not yet reviewed). Public: https://jibundev.starship.jp/paper/draft.html |
| `fig1_onion.svg` | Figure 1 (four-layer structure) |
| `biography.md` | Author's biography (to be included in the final manuscript after acceptance) |
| `related_work.md` | Candidates for related work (unread. Verify against the originals before citing) |
| `inquiry_double_submission.md` | Draft of the inquiry on the treatment of double submission (unsent) |

The lower bound of the time spent can be recomputed with `tools/worktime_commits_measure.sh`. Example: `printf '%s\n' ~/projects/jibundev ~/projects/platon ~/projects/takamitsu-ishioka.github.io ~/projects/survival-strategy:platon | tools/worktime_commits_measure.sh 30 tsv`
