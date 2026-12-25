# Plan: Module 4 deploys something

**Traces to:** the lab review of 2026-12-25, [#52](https://github.com/uFawkes/uFawkesDojo/issues/52),
and R2, R6 and R8 in the [curriculum spec](../compose-curriculum/spec.md).
**Status:** Draft. Nothing here is built until the owner picks an option.

## Problem

Module 4 is called "Your First Deployment", and its lab deploys nothing. The
learner posts a spec, and the Score service marks a "pipeline run" completed a few
seconds later without building anything. The app then runs once from the source
folder and is removed. No image, no release, no second version, no DORA event.

The theory page describes a Scaffolder, a pipeline, a workspace and automatic DORA
metrics that work together. On uFawkesDevX `v1.2.0` they don't.

## What the learner does instead

The learner puts their own app into production on their laptop, changes it, breaks
it, and recovers it. Production here is a second copy with its own settings and port.

| Step | The learner | Proof they see |
| --- | --- | --- |
| 1. Release | Creates `my-first-app` from the template, commits it, builds one image tagged with the commit | `docker images` shows the commit |
| 2. Deploy | Deploys that image to staging, then the same image to production, by hand and then with `deploy.sh` | The production address returns the commit it runs |
| 3. Change | Edits the message, commits, builds and deploys again | The commit changes; lead time appears in `dora-api` |
| 4. Break | Predicts, then deploys a version that needs a setting only staging has | Staging passes, production stops answering |
| 5. Recover | Deploys the previous image again | Production answers; failure rate and recovery time appear |

It opens with recall questions from Modules 1 to 3. It ends with one question to
answer in writing: why did staging pass and production fail?

## The decision: what does the deploying

| Option | What it gives | What it costs |
| --- | --- | --- |
| **A. Docker Compose, with uFawkesObs for the metrics (recommended)** | A real deployment with what exists today. uFawkesObs is the Module 2 checkout; uFawkesDevX supplies the template | The uFawkesDevX services aren't used in this module |
| B. The Score service deploys | The uFawkesDevX story as the page tells it | uFawkesDevX has to build it first. `v1.2.0` turns a spec into a Compose file and never runs it |
| C. uFawkesPipe deploys | A real pipeline | A GitHub OAuth App and a webhook in White Belt. Module 8's lab found that the generated `deploy` step fails at the version it names |

A doesn't close off B. When the Score service can deploy, `deploy.sh` is the one
file to replace.

## What was tried, and what was only read

Run on 2026-12-25 on Ubuntu 24.04, Docker Compose 5.8.1, uFawkesObs `v1.0.0`. The
app was a stand-in with the template's two addresses, on a Python image already on
the machine. **The template's own image was not built.**

| Tried | Result |
| --- | --- |
| Same image to staging, then production | Healthy in 3 seconds each |
| A release that crashes for want of a setting | Staging passed. Production failed after 1 second with `KeyError`, and stopped answering |
| A release that runs but fails its health check | Reported as failed after 13 seconds |
| Deploying the previous image again | Production back in 3 seconds |
| Events to `dora-api` | 0.70 per week, lead time and recovery time all filled in from the learner's own releases |
| uFawkesObs memory when idle | About 430 MB for nine containers |

Three things the lab has to handle:

1. **Slow stops.** Without `init: true`, each replacement took 13 seconds instead of
   3, because Python as the first process in a container ignores the stop signal.
2. **Every deploy has a gap.** With the fix, about half a second. Compose replaces
   the container; it doesn't roll over. The lab says so and doesn't claim zero downtime.
3. **Staging would count.** uFawkesObs `v1.0.0` counts events from every environment,
   so `deploy.sh` sends one only for production.

Only read, not run: uFawkesDevX `v1.2.0` source, uFawkesPipe, and the Mac steps.

## How it fits the modules around it

- **Module 2** gives the stack and the five metrics. There the learner typed the
  events. Here their own releases make them.
- **Module 3** also needs a rework, because its GitOps lab uses no Git. Build
  Module 4 first: Module 3 needs something real to keep in sync. A trial showed a
  short loop can do it. It read the wanted version from Git and applied it, put back
  a container that was removed, and followed a `git revert`. The learner still takes
  Module 3 first, so it ships its own small app and doesn't depend on Module 4's.
- **Module 4 frees the uFawkesDevX stack.** Only Module 3 would still need it, so
  Module 1's clean-up note changes with slice 1.
- **Module 5** has a pipeline do the lint and tests the learner ran by hand here.
- **The White Belt assessment's practical part** asks for Kubernetes, Kustomize and Argo CD, which
  White Belt doesn't teach. It needs its own change.

## Research behind it

| What the module teaches or does | Source | How strong |
| --- | --- | --- |
| Same package and same process for every environment; scripts and settings in version control | [DORA, deployment automation](https://dora.dev/capabilities/deployment-automation/) | Guidance. The page gives no figures |
| Continuous delivery goes with better delivery performance and less burnout | [DORA, continuous delivery](https://dora.dev/capabilities/continuous-delivery/) | Survey findings: association, not proof of cause |
| Changes cause many outages, so detect problems fast and roll back safely | [Google, SRE book, Introduction](https://sre.google/sre-book/introduction/): "roughly 70%" | Google's own experience, with no published data |
| Try the problem before the explanation (Step 4) | [Sinha and Kapur, 2021](https://doi.org/10.3102/00346543211019105): 53 studies, g = 0.36 | Meta-analysis. It favoured the opposite order for young children and general skills |
| Worked example first, recall, predict then compare | [Authoring guide](../../module-authoring-guide.md), items 1, 4 and 12 | Sources are listed there |

The page won't promise that these steps improve a team's numbers.

## Slices, in order

1. **Deploy and change.** Steps 1 to 3, `deploy.sh`, the Compose file, `validate.sh`,
   and a nightly job that runs the lab's own steps. Useful alone.
2. **Break and recover.** Steps 4 and 5, and their checks.
3. **Theory page, README and quiz.** Cut to what the lab does. Remove the pipeline,
   workspace and automatic metrics it describes. No more than five minutes of reading
   before the first command.
4. **Module 3.** Its own plan, on the loop above.
5. **White Belt assessment.** Its own plan, once 3 and 4 are settled.

Each slice is one pull request under 400 changed lines. The aim is 45 minutes for the
lab. That is a guess until someone new has done it.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| Something was deployed | Production returns the commit it runs, and that commit is in the learner's repository | `validate.sh` |
| Staging and production ran the same image | Both report the same image ID after Step 2 | A checkpoint in the lab |
| The check needs the learner's work | It fails before Step 1 and passes after Step 5 | Run it before and after |
| The learner's releases make the metrics | Three successes and one failure give 0.70 per week and 25% | Ask `dora-api` on a clean stack |
| The broken release fails only in production | `deploy.sh` succeeds for staging and exits 1 for production | Run Step 4 |
| The template's own image works | It builds and answers `/health` | GitHub's CI in slice 1, before the text is final |
| The nightly tests the lab, not a stand-in | It runs the commands from `instructions.md` | Live Acceptance on the branch |
| A beginner can finish it | One person new to the Dojo completes it, with time and questions noted | Before learners are invited |
