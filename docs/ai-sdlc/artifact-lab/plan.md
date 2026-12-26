# Plan: Module 8 follows one image

**Traces to:** the lab review of 2026-12-25,
[uFawkesPipe #292](https://github.com/uFawkes/uFawkesPipe/issues/292), and R2, R6 and R8 in the
[curriculum spec](../compose-curriculum/spec.md).
**Status:** Built in one pull request, with this plan.

## Problem

Module 8 teaches what happens to an image after it's built. Its lab had the learner edit a
generated pipeline by hand to get a deploy that deploys `latest`, and then listed what doesn't
work: tags, promotion, signing and clean-up. The page still taught all of those as features of
uFawkesPipe.

uFawkesPipe's own plan for them needs eight pull requests and two releases. The ideas don't have
to wait for that.

## What the learner can do afterwards

1. Say which commit and which image production runs.
2. Move one image from staging to production without building it again.
3. Explain why a tag isn't proof of what's inside, and what a signature adds.
4. Clean up a registry without losing what production needs.

## Design

- **By hand, with three short scripts** the learner reads: `lib.sh`, `deploy.sh` and `cleanup.sh`.
  The lab says that a pipeline does this in a team, and that uFawkesPipe can't do all of it yet.
- **An attack, not only a rule.** Someone pushes another image under the learner's tag. The deploy
  refuses it, and production keeps running the right one.
- **`registry:3`, not `registry:2`.** The trial for uFawkesPipe's plan found that `registry:2`
  can't remove one tag without the others on the same image.
- **Signing stays on the machine.** Cosign sends signatures to a public log unless it's told not
  to. The lab gives it an empty signing configuration.
- **`deploy.sh` marks what it deployed** with a `staging` or `production` tag. The clean-up keeps
  what is marked. Otherwise removing untagged images would take production's image too, once its
  own tag has been moved.

| Option | Why not now |
| --- | --- |
| Wait for uFawkesPipe | It holds back Module 8 for two releases. When they're out, a second part can hand the same steps to the pipeline |
| Keep the hand-edited pipeline | The learner fights the tool, and deploys an image that can't be traced |
| A hosted registry | It needs an account, and the lab's attack would be public |

## Research behind it

| What the module teaches or does | Source | How strong |
| --- | --- | --- |
| Same package and process for every environment | [DORA, deployment automation](https://dora.dev/capabilities/deployment-automation/) | Guidance. The page gives no figures |
| Let people check that a release wasn't changed, and keep what they need for it | [NIST SP 800-218](https://nvlpubs.nist.gov/nistpubs/specialpublications/nist.sp.800-218.pdf), PS.2.1 and PS.3.1 | Guidance from a standards body |
| Let tools sign, rather than asking people to | [Schorlemmer and others, 2024](https://arxiv.org/abs/2401.14635) | A measurement study of four public package registries |
| Worked example first, predict then compare, recall | [Authoring guide](../../module-authoring-guide.md), items 1, 4 and 12 | Sources are listed there |

No source was found that measures whether signing or clean-up improves a team's delivery. The page
says so.

## Verification Strategy

| Criterion | Evidence | How |
| --- | --- | --- |
| The lab runs as written | Every bash block runs in order on a clean machine | `scripts/run-artifact-lab.sh`, in Live Acceptance every night |
| One image in both environments | Staging and production report the same digest | The same script |
| An unsigned or swapped image never runs | `deploy.sh` says `REFUSED`, and production's digest is unchanged | The same script, and `validate.sh` |
| Clean-up keeps what production runs | The image can still be pulled after its old tag was deleted | The same script |
| A beginner can finish it | One person new to the Dojo completes it, with time and questions noted | Before learners are invited |

## Not checked yet

- A Mac. `cosign` runs beside the registry, so it doesn't rely on Docker's host network there.
- The time. 50 minutes is a guess.
