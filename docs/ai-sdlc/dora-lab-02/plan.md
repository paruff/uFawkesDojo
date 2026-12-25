# Plan: Module 2 Lab 02's event reaches the DORA dashboard

**Traces to:** Module 2 Lab 02 and [#146](https://github.com/uFawkes/uFawkesDojo/issues/146).

## Problem

Lab 02 tells the learner to watch the DORA dashboard change, but the pinned
script (uFawkesAI `v2.0.0`) only sends its event to Loki. The DORA panels read
`dora-api`, so nothing moves. The Explore query looks for names the event doesn't
have. The self-check fails when run from the folder the lab names, because it
can't find the Grafana password. The nightly run hides this: it sets that
password itself, and never runs the learner's step.

## Changes

1. Lab 02 `instructions.md`: use the learner's Lab 01 stack (uFawkesObs `v1.0.0`)
   and uFawkesAI `v2.3.1`, whose script also posts to `dora-api`. Fix the query,
   say which numbers change and why, and add a predict step and correctives.
2. Lab 02 `validate.sh`: check that the learner's own event reached `dora-api` and
   Loki. Find the Grafana password next to the checkout.
3. `_lab-acceptance.yml` and `verify-labs.sh`: run the lab's Step 1 before its
   check, and take the uFawkesAI tag from the lab's "Runs against" line.
4. Link Lab 02 from Lab 01, the Module 2 README and the theory page.

`v2.3.1` and not a later release: `v3.0.0` changes the Loki query to match
uFawkesObs `v1.1.0`, so moving to it means moving Lab 01 as well.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| The published lab was broken | Dashboard and Explore query unchanged by its event | Run on uFawkesObs `v1.0.0` before the change |
| The event moves the DORA numbers | 0.23 to 0.47 per week, 50% to 33.3% | Follow Labs 01 and 02 on a clean stack |
| The event is in the logs | The Step 3 query returns it | Same run, through Grafana's Loki data source |
| The check needs the learner's step | It fails before Step 1 and passes after | Run `validate.sh` before and after Step 1 |
| Names exist at the pinned tags | `check-lab-pins.sh` and `check-lab-commands.sh` pass | Run both scripts |
| The nightly runs the learner's step | Live Acceptance is green | A manual run on the branch, then nightly |
