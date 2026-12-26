# Plan: Module 3 uses Git

**Traces to:** the lab review of 2026-12-25, the [Module 4 plan](../first-deployment/plan.md)
("How it fits the modules around it"), and R2, R6 and R8 in the
[curriculum spec](../compose-curriculum/spec.md).
**Status:** Built in one pull request, with this plan.

## Problem

Module 3 is called "GitOps Principles", and its lab never used Git. The learner posted specs
to the Score service, and "rolled back" by posting the old one again. Nothing ran, so nothing
could drift.

The page went further than the lab. It said the Score service pulls from Git, watches for
drift and shows `OutOfSync` in Backstage. It does none of these. It named Netflix, Weaveworks
and DORA figures with no source, and promised failure rates and recovery times.

## What the learner can do afterwards

1. Release a change by pushing to Git.
2. Say what happens to a change made by hand, and see it happen.
3. Take a mistake back with `git revert`.
4. Say what GitOps doesn't do.

## Design

- **An agent of about 40 lines**, `reconcile.sh`, pulls a Git repository, runs
  `docker compose up` on what it finds, and does it again every five seconds. The learner reads
  it, because the loop is the lesson.
- **A bare repository on the laptop** stands in for GitHub. No account, no network and no
  passwords. A commit that isn't pushed changes nothing, and the learner sees that.
- **The agent is stopped for the change by hand.** With both working at once, their Compose
  commands could collide, and one of our runs failed. It also shows what happens with no agent.
- **A ready-made app**, `hashicorp/http-echo:1.0.0`, shows one line of text from the file in
  Git. It exists for Intel and Arm, and there is nothing to build.
- **No uFawkes stack.** None of the ones White Belt uses has a GitOps agent, and the lab says
  so. The learner needs less running, and Module 4 brings uFawkesDevX back with a real deploy.

| Option | Why not |
| --- | --- |
| Keep the Score service in the loop | It adds a service and a file format, and teaches nothing more about GitOps |
| Argo CD on a small Kubernetes cluster | White Belt has no Kubernetes. Green Belt teaches it, as the curriculum spec decided |
| `make deploy` from uFawkesDevX v1.5.0 | It is a push: the learner tells it to act. Module 4 uses it |

## Research behind it

| What the module teaches or does | Source | How strong |
| --- | --- | --- |
| The four principles | [OpenGitOps, v1.0.0](https://opengitops.dev/) | A definition, not a finding |
| 77% follow some, much or nearly all of them | [CNCF annual survey 2024](https://www.cncf.io/reports/cncf-annual-survey-2024/), figure 30, 689 answers (30%, 25% and 22%) | Self-reported, by people close to cloud native |
| More GitOps practice goes with better delivery | [State of GitOps report](https://octopus.com/publications/state-of-gitops-report), 660 answers | Published by a vendor. Association, not proof of cause |
| Version control for everything goes with continuous delivery | [DORA, version control](https://dora.dev/capabilities/version-control/) | Survey findings: association |
| Argo CD doesn't undo manual changes unless told to | [Argo CD, automated sync](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/) | The tool's own documentation |
| Worked example first, predict then compare, recall | [Authoring guide](../../module-authoring-guide.md), items 1, 4 and 12 | Sources are listed there |

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| The lab runs as written | Every bash block runs in order on a clean machine | `scripts/run-gitops-lab.sh`, in Live Acceptance every night |
| Only a push changes what runs | The app shows version one after the save and the commit, and version two after the push | The same script checks the order |
| Drift is put back | The agent's log says so after a removal. A change by hand stays while the agent is stopped, and goes when it starts again | The same script |
| `git revert` takes a mistake back | The app shows version two again, and the history has four commits | The same script |
| The check needs the learner's work, and a running agent | It fails without either | `validate.sh`, run before Step 1 and with the agent stopped |
| A beginner can finish it | One person new to the Dojo completes it, with time and questions noted | Before learners are invited |

## Not checked yet

- A Mac. The script avoids anything that needs GNU tools or a newer Bash than macOS has.
- The time. 35 minutes is a guess.
