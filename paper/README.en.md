# A Paper on JibunDev

A working space for turning JibunDev into a paper and presenting it at the Information Processing Society of Japan (IPSJ).  
The purpose is to lend authority in order to raise JibunDev's profile (decided by Kisaburo Yamada, 2026-12-15).  

## What Has Been Decided

- Venue: Information Processing Society of Japan (since it is not only about AI)
- Core: Proposal A, "JibunDev, an Intellectual Production Support Environment Centered on a World Model: A Four-Layer Structure That Emerged Bottom-Up"
- Evidence chapters: PLATON (making the reasoning process public) and DJC (verification through the convergence of independent implementations)
- Approach: Write one manuscript and submit it to Digital Practice (peer-reviewed, rolling submissions) as soon as it is finished. Shorten the same content and also apply to the March session of the Special Interest Group on Information Systems and Social Environment (IS)
- The cost is borne by Kisaburo Yamada. Before paying, show him the quote, regardless of the amount
- The earlier the submission, the better
- 2026-12-15: Submitted to the journal Digital Practice (by e-mail to tdp@ipsj.or.jp. Attachments: PDF, the full set of LaTeX sources, and the submitter checklist). Waiting for the receipt (acceptance number)
- 2026-12-15: Decided to submit to Digital Practice right away, without sending the inquiries (about double submission and the notation of author names). Presentation at the IS SIG is on hold while the submission is under review (because the handling of double submission is unclear)

Discarded proposals (as the core): B "DJC alone", C "From Precedents to a Constitution", D "PLATON alone", E "Purposes, Not Requirements". C and E are candidates for a second paper.  
The background is in the exploration log of survival-strategy (branch jibundev-paper).  

## Conditions of the Venues (confirmed on the official pages on 2026-12-15)

### Journal Digital Practice (General Papers)

- Eligibility to submit: None required (non-members may also submit)
- Submission fee: None
- Publication fee: 14,300 yen per page for Japanese-language papers (only when accepted). No mention of a member discount was found
- Length: Standard 8 pages (two-column). There is no numerical upper limit, but substantially exceeding it may lead to a request for revision
- Format: Word or LaTeX (the journal's style; 7.2 journal pages correspond to 8 DP pages). Attach a PDF
- Submission: By e-mail (subject: 【新規論文投稿】デジタルプラクティス). Attach the submitter checklist (Word). A copyright transfer agreement after acceptance
- Review: Single-blind. The decision is acceptance, conditional acceptance, or rejection. Conditional acceptance is allowed up to 2 times. No period is stated
- Double submission: Papers with the same content as one under submission to a refereed publication, or already published or accepted in an academic journal, will not be reviewed. It is not stated whether a SIG research report counts as such (to be confirmed by inquiry)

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
| IS SIG participation fee | 3,300 yen | The amount for the 177th meeting. The 179th is unconfirmed |
| Digital Practice submission fee | 0 yen | |
| Digital Practice publication fee | 14,300 yen × number of pages | Only when accepted. 114,400 yen for 8 pages (estimated) |
| Regular member annual fee | 10,800 yen | Optional. The amount from 2025 materials |
| Travel to the venue | Undecided | Only if presenting is possible only on site |

## Files

| File | Contents |
|---|---|
| `outline.md` | Chapter structure and the evidence for each chapter |
| `draft.md` | First draft of the main text (unreviewed). Public: https://jibundev.starship.jp/paper/draft.html |
| `fig1_onion.svg` | Figure 1 (four-layer structure) |
| `related_work.md` | Candidate related work (unread. Verify against the originals before citing) |
| `inquiry_double_submission.md` | Draft of the inquiry about the handling of double submission (unsent) |

The lower bound of the working time can be recomputed with `tools/worktime_commits_measure.sh`. Example: `printf '%s\n' ~/projects/jibundev ~/projects/platon ~/projects/takamitsu-ishioka.github.io ~/projects/survival-strategy:platon | tools/worktime_commits_measure.sh 30 tsv`
