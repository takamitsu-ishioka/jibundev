# A Paper on JibunDev

A workspace for turning JibunDev into a paper and presenting it at the Information Processing Society of Japan (IPSJ).  
The purpose is to build authority in order to raise JibunDev's visibility (decided by Kisaburo Yamada, 2026-12-15).  

## What Has Been Decided

- Venue: Information Processing Society of Japan (since it is not only about AI)
- Core: Proposal A, "JibunDev, an Intellectual Production Support Environment Centered on a World Model: A Four-Layer Structure That Arose Bottom-Up"
- Evidence chapters: PLATON (publishing the reasoning process) and DJC (verification through the convergence of independent implementations)
- Approach: Write one manuscript and submit it to Digital Practice (peer-reviewed, rolling submissions) as soon as it is finished. Shorten the same content and also apply to the March session of the Study Group on Information Systems and Social Environment (IS)
- Costs are borne by Kisaburo Yamada. Before paying, show him an estimate, regardless of the amount
- The earlier the submission, the better
- 2026-12-15: Decided to submit to Digital Practice immediately, without sending the inquiries (double submission, author name notation). Presentation at the IS study group is on hold while the paper is under submission (because it is unclear how double submission is treated)

Proposals discarded (as the core): B "DJC alone", C "From Case Law to Constitution", D "PLATON alone", E "Purpose, Not Requirements". C and E are candidates for a second paper.  
The background is in the exploration log of survival-strategy (branch jibundev-paper).  

## Conditions of the Venues (confirmed on the official pages on 2026-12-15)

### Journal Digital Practice (Regular Papers)

- Eligibility to submit: None required (non-members may also submit)
- Submission fee: None
- Publication fee: 14,300 yen per page for Japanese papers (only when accepted). No mention of a member discount was found
- Length: Standard 8 pages (two-column). There is no numerical upper limit, but a revision may be requested if the paper greatly exceeds it
- Format: Word or LaTeX (the journal's style; 7.2 pages of the journal correspond to 8 pages of DP). Attach a PDF
- Submission: By email (subject: 【新規論文投稿】デジタルプラクティス). Attach the submitter's checklist (Word). A copyright transfer agreement after acceptance
- Review: Single-blind. The decisions are accept, conditional accept, and reject. Conditional acceptance is allowed up to 2 times. No period is stated
- Double submission: Papers with the same content as one under submission to a peer-reviewed publication, or one already published or accepted in an academic journal, will not be reviewed. It is not stated whether a study group's research report counts as such (confirm by inquiry)

Sources: https://www.ipsj.or.jp/dp/submit/guideline.html , https://www.ipsj.or.jp/dp/index.html , https://www.ipsj.or.jp/dp/submit/dp-ippan.html  

### Study Group on Information Systems and Social Environment (IS), 179th Session

- Dates: 2027-03-11 to 12, venue undecided (Tokyo suburbs)
- Application deadline: early 2027-01; manuscript deadline: early 2027-02
- The call-for-papers page does not yet exist as of 2026-12-15 (404). Venue, online participation, participation fee, and page count are unconfirmed
- Reference for the participation fee: for the 177th session, non-members (general) paid 3,300 yen. Presenters also pay

Source: https://ipsj-is.jp/  

## Cost Estimate

| Item | Amount | Notes |
|---|---|---|
| IS study group participation fee | 3,300 yen | Amount for the 177th session. The 179th is unconfirmed |
| Digital Practice submission fee | 0 yen | |
| Digital Practice publication fee | 14,300 yen × number of pages | Only when accepted. 114,400 yen for 8 pages (estimated) |
| Regular member annual fee | 10,800 yen | Optional. Amount from 2025 materials |
| Travel to the venue | Undecided | Only if presenting is possible only at the venue |

## Files

| File | Contents |
|---|---|
| `outline.md` | Chapter structure and the evidence for each chapter |
| `draft.md` | First draft of the main text (unreviewed). Published: https://jibundev.starship.jp/paper/draft.html |
| `fig1_onion.svg` | Figure 1 (four-layer structure) |
| `related_work.md` | Candidates for related work (unread. Verify against the originals before citing) |
| `inquiry_double_submission.md` | Draft of the inquiry about the treatment of double submission (unsent) |

The lower bound of the working time can be recomputed with `tools/worktime_commits_measure.sh`. Example: `printf '%s\n' ~/projects/jibundev ~/projects/platon ~/projects/takamitsu-ishioka.github.io ~/projects/survival-strategy:platon | tools/worktime_commits_measure.sh 30 tsv`
