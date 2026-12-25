# Plan: Every research figure in Modules 0, 1, 2, 4 and 5 has a source

**Traces to:** the lab review of 2026-12-25.

## Problem

These pages quote research figures under the wrong report, or with no source.
Module 0 quotes a sentence and a maturity model that the playbook it cites doesn't
contain. Quiz and assessment answers repeat some of the errors.

## Changes

1. Look up each figure at its publisher. Name the report year and link to it.
2. Remove a claim when no source for it is found.
3. Say on each page that survey findings are associations, not proof of cause.
4. Correct the quiz questions, the White Belt assessment and the lab text that
   repeat a corrected claim.

## Sources used

| Figure | Source |
| --- | --- |
| 2023 performance table (5%, 10%, 15%, 64%) | DORA 2023 report, page 12 |
| 973x, 6,570x, three times better | DORA 2021 report, page 12 |
| Twice as likely to meet organizational goals | DORA 2019 report, page 54; 2014 research page |
| CI findings | DORA CI capability page (2015), 2021 page 26, 2022 page 30, 2023 pages 21 and 24 |
| Platform findings | DORA 2024 infographic and platform engineering capability page |
| AI and delivery | Google Cloud's 2024 and 2025 report announcements |
| Archetypes, and goals over targets | DORA 2025 report, pages 15 and 20 |
| Spotify | Spotify Engineering 2020; Spotify Backstage blog 2021 |
| Team types | teamtopologies.com key concepts |

The full 2024 report did not open, so nothing here is cited to it.

## Not in this change

- Module 3: its page needs a rewrite, and its claims go with that.
- Modules 14 and 16: they still use the older elite bands.
- Modules 6 and 7: they have figures with no source.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| The old figures are gone | No match for `417`, `5,788`, `2x more` or `50% more likely` in the five modules | `grep` over the changed files |
| Each new figure has a source | A link to the publisher next to it | Read the diff against the table above |
| Quizzes agree with the pages | Answers for lead time, change failure rate and team types match the text | Read each question against its page |
| No lab command changed | `check-lab-commands.sh` and `check-lab-pins.sh` pass | Run both scripts |
| The files are clean | Pre-commit passes on the changed files | Run it before each commit |
