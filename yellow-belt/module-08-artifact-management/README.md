# Module 8: Artifact Management

**Belt Level**: 🟡 Yellow Belt
**Estimated Time**: about 65 minutes (5 to read, 50 for the lab, 10 for the check)
**Prerequisites**: Modules 5 to 7. For the lab: Docker, Git, `curl`, `jq` and `cookiecutter`
**DORA Capability**: Deployment automation, Version control

You build an image once and follow it: signed, through staging, into production, and cleaned up
when it's old. On the way, someone swaps it for another one.

| Part | Time | Where |
| --- | --- | --- |
| Read | 5 min | [The module page](../../modules/yellow-belt/module-08-artifact-management.md), sections 1 and 2 |
| Lab | 50 min, a guess until learners have timed it | [Lab 01: One Image, From Build to Clean-up](lab-01/instructions.md) |
| Check | 10 min | [The module page](../../modules/yellow-belt/module-08-artifact-management.md#4-check-yourself-10-minutes), section 4 |

**Runs against**: [uFawkesDevX v1.5.0](https://github.com/uFawkes/uFawkesDevX/releases/tag/v1.5.0), for its app template. The registry runs on your machine

**Validation**: `bash yellow-belt/module-08-artifact-management/lab-01/validate.sh`

**You've mastered it when** the lab's check passes and you score 80% or more on the questions.

**Why by hand**: uFawkesPipe can't tag, sign, promote and clean up images yet.
[Issue 292](https://github.com/uFawkes/uFawkesPipe/issues/292) tracks it.

➡️ **Next**: Green Belt, [Module 9](../../modules/green-belt/module-09-gitops-argocd.md). A Yellow Belt assessment is not built yet
