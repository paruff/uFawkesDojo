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

## Verification Strategy

| Criterion                                  | Evidence                                        | How                                                            |
| ------------------------------------------ | ----------------------------------------------- | -------------------------------------------------------------- |
| The commands exist at the pinned tag       | `check-lab-commands.sh` and `check-lab-pins.sh` pass | Run both scripts                                          |
| The lab matches the release it pins        | Same `chown` commands as the `v1.0.0` README    | Compare in review                                              |
| A learner on Linux can start the stack     | `make status` shows every service healthy       | Follow the lab on Linux from a fresh checkout (not done yet)   |
