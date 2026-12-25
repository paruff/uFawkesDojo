# Plan: Small fixes in the Module 1, 5, 6, 13 and 14 labs

**Traces to:** the lab review of 2026-12-25.

## Problem

- **Module 1** says the Score service needs a Git repository, and that the service
  gets registered in Backstage. Neither is so. Its clean-up removes the stack that
  Modules 3 and 4 use. `pip install cookiecutter` stops on recent Ubuntu.
- **Module 5** doesn't say that the White Belt stack holds port 8000, or what to do
  when the scan finds something published after the lab was written.
- **Module 6** links to repos that have moved, and points to two example contracts
  that the generator rejects.
- **Module 13** has an alert that can't fire: it waits for 15 on a ratio from 0 to 1.
  One PromQL step is a parse error. It says `make down` doesn't stop the stack, and it
  does. Its clean-up deletes what Module 14 needs.
- **Module 14** promises five metrics, but no event gives lead time any input. It says
  metrics compute hourly, and restarts a container to work around that. They compute
  every 15 seconds after `make up-dora`.

## Changes

1. Correct the steps above in each `instructions.md` and README.
2. Module 13: add Step 7.5, where the learner makes their own alert fire.
3. Module 14: give six events a `first_commit_at`, so lead time has a p50 and a p95.
4. Modules 15 and 16: say how to start the stack if it is stopped.
5. Replace the undated elite figures in Module 14 with DORA's 2023 ones.

No lab moves to a new version of a stack.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| The alert fires | `pending`, then `firing`, about 100 seconds after one failed deployment | Run Module 13 Steps 6 and 7 on a clean stack |
| The old threshold never fires | `dora_cfr_pct > 15` returns nothing at a 100% failure rate | Query it on the same stack |
| Lead time has data | p50 3.5 hours, p95 5.75 hours | Run Module 14 Step 2 |
| Module 14's alerts read as the lab says | Three pending, two inactive | Run Module 14 Steps 5 and 6 |
| `make down` stops the stack | No container left | Run it |
| The pinned uFawkesPipe runs the same pipeline as the one last run | The generated files are identical | Run both generators on the lab's contract |
| The labs still pass | Live Acceptance is green | A manual run on the branch |

The Obs steps ran on uFawkesObs `v1.0.0`. The labs pin `v1.0.1`, whose DORA code,
`Makefile` target and events API are the same. The manual run covers `v1.0.1`.
