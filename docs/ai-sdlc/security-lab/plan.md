# Plan: Module 7 teaches three answers to a finding

**Traces to:** the lab review of 2026-12-25, and R2, R6 and R8 in the
[curriculum spec](../compose-curriculum/spec.md).
**Status:** Built in one pull request, with this plan.

## Problem

Steps 6 to 10 of Module 7's lab worked around faults in uFawkesPipe v2.0.0, and took us several
hours of set-up. uFawkesPipe has fixed those faults since (its issues 287 to 290, in v3.0.0). The
page still described stages that don't exist, such as `secrets-scan` and `vuln-scan-fs`. It also
gave a price for a bug at each stage, from $1 to $1,000, with no source.

## What the learner can do afterwards

1. Add a gate, and show that it stops a bad change.
2. Find out from a report why a scan stopped the pipeline.
3. Choose between upgrading, replacing and accepting, and say why.
4. Say what a clean scan doesn't tell them.

## Design

- **The pipeline runs on the learner's machine** with uFawkesPipe v3.1.1's `make ci-exec`. It
  needs no server, no GitHub account and no OAuth App. A run takes under half a minute, and the
  planted key is never pushed anywhere.
- **Three findings, three answers.** A library with known holes is upgraded, a leaked key is
  replaced, and Bandit's `B104` is accepted with a reason. A fourth, on their own, has to be fixed.
- **The image scan is by hand**, to ask which findings should stop a change.
- **Its own uFawkesPipe folder.** Modules 5 and 6 still pin v2.0.1. They need a GitHub OAuth App,
  so moving them means a person has to run them again.
- **Pinned scanners** where the lab chooses them (`ruff`, `bandit`), so that a new release can't
  change what the learner sees. uFawkesPipe chooses Trivy's version.

| Left out | Why |
| --- | --- |
| SonarQube | It needs about 2 GB more memory and a token, and teaches the same answers. uFawkesPipe always runs it with its `sast` stage, so the lab runs Bandit in `lint` |
| OWASP ZAP, DefectDojo | A running target and a large second stack. The page says how to find them |

## Research behind it

| What the module teaches | Source | How strong |
| --- | --- | --- |
| Problems found late aren't always harder to fix | [Menzies and others, 171 projects](https://arxiv.org/abs/1609.04886) | A large study that found no evidence for the claim. It covers projects that used one method, so it doesn't prove the opposite |
| Leaked keys tend to stay: 81% after about two weeks | [Meli and others, 2019](https://ndss-symposium.org/wp-content/uploads/2019/02/ndss2019_04B-3_Meli_paper.pdf), section V-E | Measured on public GitHub repositories |
| False alarms put developers off | [Johnson and others, 2013](https://research.google/pubs/why-dont-software-developers-use-static-analysis-tools-to-find-bugs/) | Interviews with 20 developers |
| High performers spend 50% less time on security fixes | [DORA, pervasive security](https://dora.dev/capabilities/pervasive-security/), citing its 2016 report | Survey, association, and ten years old |
| Worked example first, predict then compare, recall | [Authoring guide](../../module-authoring-guide.md), items 1, 4 and 12 | Sources are listed there |

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| The lab runs as written | Every bash block runs in order on a clean machine | `scripts/run-security-lab.sh`, in Live Acceptance every night |
| The gate stops each problem, and passes after each answer | Nine runs: passed and stopped in the order the lab says | The same script |
| The learner's own gate works | `validate.sh` runs it on a copy with a bad library, and expects it to stop | `validate.sh` |
| A new hole in the untouched app is noticed | The first run stops | The nightly |
| A beginner can finish it | One person new to the Dojo completes it, with time and questions noted | Before learners are invited |

## Not checked yet

- A Mac.
- The time. 50 minutes is a guess.
