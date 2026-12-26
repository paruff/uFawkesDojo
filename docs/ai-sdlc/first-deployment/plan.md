# Plan: Module 4 deploys something

**Traces to:** the lab review of 2026-12-25, [#52](https://github.com/uFawkes/uFawkesDojo/issues/52),
and R2, R6 and R8 in the [curriculum spec](../compose-curriculum/spec.md).
**Status:** Steps 1 to 5 are built. The owner chose uFawkesDevX to do the deploying on 2026-12-25, and to
make it work soon rather than wait.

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
| 2. Deploy | Deploys that image to staging, then the same image to production, with uFawkesDevX's new deploy command | The production address answers, and its image carries the commit |
| 3. Change | Edits the message, commits, builds and deploys again | Production shows the new message; lead time appears in `dora-api` |
| 4. Break | Predicts, then deploys a version that needs a setting only staging has | Staging passes, production stops answering |
| 5. Recover | Deploys the previous image again | Production answers; failure rate and recovery time appear |

It opens with recall questions from Modules 1 to 3. It ends with one question to
answer in writing: why did staging pass and production fail?

## What success looks like

Module 4 is done when all of these hold:

1. Someone new to the Dojo finishes the lab alone, and we have their time and questions.
2. They can say why staging passed and production failed.
3. The DORA numbers they see come from their own releases.
4. The nightly runs the lab's own commands, and it's green.

## What uFawkesDevX can do today

Read at `v1.2.0`, `v1.4.0` and `main` (`372b33a`), and run at `v1.2.0` and `main`.

| Module 4 needs | uFawkesDevX today |
| --- | --- |
| An app to start from | **Has it.** All four templates build an image and answer `/health` |
| Its spec checked and turned into something Docker can run | **Has it.** The Score service's image carries `score-compose`, which does this |
| Something that runs the result | **Missing.** The service writes the file and stops. No issue asks for more |
| Staging and production settings | **Missing** from the templates |
| Going back to an earlier version | **Missing.** The Score service keeps no history (its KL-10) |
| An event for the metrics | **Missing** for a deployment made on the laptop |

Deploying to the local stack is already a goal there: it is part of the exit criterion in
its `VISION.md`, and milestone M2.7. That milestone's issue link goes to something else.

## The design

One command in uFawkesDevX, which the learner runs from its folder:

```bash
make deploy APP=my-first-app ENV=staging
make deploy APP=my-first-app ENV=production
make deploy APP=my-first-app ENV=production VERSION=<an earlier commit>
```

It builds the image from the commit, not from unsaved files. It asks the Score service to
turn the commit's `score.yaml` into a Compose file, starts it with the settings in
`deploy/<environment>.env`, and waits for `/health`. It says healthy or failed, and exits
1 on failure. For production it sends the event to `dora-api` when that address is set.
Going back works because the image, spec and settings all belong to a commit.

**It runs with the learner's own Docker access.** The Score service only translates. It
doesn't get Docker's socket, which gives control of the whole machine. uFawkesDevX took
that socket away from its Plugin Manager on 2026-12-18.

Not needed for Module 4: the Backstage Scaffolder, Coder and uFawkesPipe.

## What was tried

**On GitHub's Linux machines, 2026-12-25.** The full uFawkesDevX stack, the real Python
template, and a trial script that does what the command would do. It passed at `v1.2.0`
and on `main`:

| Tried | Result |
| --- | --- |
| Same image to staging, then production | Healthy in 2 to 5 seconds each |
| A changed app, again to both | Healthy; both show the new message |
| A version that needs a setting only staging has | Staging healthy. Production exits with `KeyError` within 2 seconds |
| The previous version, then the first one | Production healthy again in 1 to 2 seconds each |
| The Go, Node and Java templates | Each builds and answers `/health` |
| uFawkesObs `v1.0.0` running beside it | No port clash; all of the above passes. The 14 containers use about 1 GB of memory when idle |

The script and its runs are on the branch `spike/devx-deploy`, which isn't for merging.

**In a sandbox, same day,** with a stand-in app and uFawkesObs `v1.0.0`: three successful
deployments and a recovery filled in deployment frequency (0.70 per week), lead time and
recovery time from the app's own events.

**Three things the command has to handle:**

1. **Slow stops.** Without `init: true`, replacing the stand-in took 13 seconds instead of
   3, because Python as the first process in a container ignores the stop signal.
2. **Every deploy has a gap**, about half a second. Compose replaces the container. The lab
   says so and doesn't claim zero downtime.
3. **Staging would count.** uFawkesObs `v1.0.0` counts events from every environment, so the
   command sends one only for production.

**Not tried:** a Mac, and the events on GitHub together with the real template.

## How it fits the modules around it

- **Module 2** gives the stack and the five metrics. There the learner typed the
  events. Here their own releases make them.
- **Module 3** also needs a rework, because its GitOps lab uses no Git. Build
  Module 4 first: `make deploy` gives Module 3 something real to keep in sync. A trial showed a
  short loop can do it. It read the wanted version from Git and applied it, put back
  a container that was removed, and followed a `git revert`. The learner still takes
  Module 3 first, so it ships its own small app and doesn't depend on Module 4's.
- **Module 1** starts the uFawkesDevX stack that both use. It stays as it is.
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

## The path

Each step is one pull request under 400 changed lines, except the release and the last one.

| # | Where | What | Done when |
| --- | --- | --- | --- |
| 1 | uFawkesDevX | `make deploy`, settings files in the four templates, docs and tests | Its Live Acceptance deploys, breaks and recovers the Python template |
| 2 | uFawkesDevX | A release with step 1 | The owner merges the release pull request |
| 3 | Dojo | Modules 1, 3, 4, 5 and 6 move to that release | Live Acceptance is green on it |
| 4 | Dojo | Lab: release, deploy, change | The nightly runs these steps |
| 5 | Dojo | Lab: break and recover | The nightly runs these steps |
| 6 | Dojo | Theory page, README and quiz cut to what the lab does | No more than five minutes of reading before the first command |
| 7 | A person | Someone new does the lab | Success points 1 and 2 are answered |

Step 3 comes before the lab because the next release changes what Module 4 says today. A
pipeline run no longer turns `completed` by itself: a minute after the trigger, it still
read `running`. The checks for Modules 1, 3 and 4 passed on that code all the same.

After these: Module 3's rework, then the White Belt assessment, each with its own plan.

The aim is 45 minutes for the lab. That is a guess until step 7.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| Something was deployed | The production container is healthy, and its image is tagged with a commit in the learner's repository | `validate.sh` |
| Staging and production ran the same image | Both report the same image ID after Step 2 | A checkpoint in the lab |
| The check needs the learner's work | It fails before Step 1 and passes after Step 5 | Run it before and after |
| The learner's releases make the metrics | Three successes and one failure give 0.70 per week and 25% | Ask `dora-api` on a clean stack |
| The broken release fails only in production | `make deploy` succeeds for staging and exits 1 for production | Run Step 4 |
| The Score service gets no Docker access | `compose.yaml` gives it no socket | A unit test in step 1 |
| The nightly tests the lab, not a stand-in | It runs the commands from `instructions.md` | Live Acceptance on the branch |
| A beginner can finish it | One person new to the Dojo completes it, with time and questions noted | Before learners are invited |
