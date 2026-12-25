# Plan: the metrics lab starts on Linux

**Traces to:** the "Quick Start" section of the uFawkesObs `v1.0.0` README, the
release Module 2 Lab 01 pins.

## Problem

The lab goes from `.env` to `make up-dora`. On Linux the containers run as
non-root users and can't write to the `data/` directories, so the README says to
run `make init` and three `chown` commands first. The lab left them out. The
nightly Live Acceptance run opens those permissions itself, so it doesn't show
the gap.

## Changes

1. Module 2 Lab 01 `instructions.md`: add `make init`, the three `chown`
   commands for Linux, and a troubleshooting row for the error.
2. `.github/workflows/metrics-lab-live.yml`: run that `instructions.md` as
   written on a clean Linux runner, nightly and when the lab changes. It does no
   setup of its own, so a missing or broken step turns it red.
3. `scripts/run-lab-instructions.sh`: `AFTER_BLOCK_<n>` runs what the prose asks
   for between two blocks, such as editing `.env` or waiting.

## Verification Strategy

| Criterion                                  | Evidence                                        | How                                                            |
| ------------------------------------------ | ----------------------------------------------- | -------------------------------------------------------------- |
| The commands exist at the pinned tag       | `check-lab-commands.sh` and `check-lab-pins.sh` pass | Run both scripts                                          |
| The lab matches the release it pins        | Same `chown` commands as the `v1.0.0` README    | Compare in review                                              |
| A learner on Linux can start the stack     | Metrics Lab (Live) is green                     | `metrics-lab-live.yml`, on the branch and then nightly         |
| The check catches a missing Linux step     | It goes red with the `chown` commands removed   | One run on a temporary branch                                  |
