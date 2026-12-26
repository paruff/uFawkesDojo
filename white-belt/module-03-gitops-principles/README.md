# Module 3: GitOps Principles

**Belt Level**: 🥋 White Belt
**Estimated Time**: about 50 minutes (5 to read, 35 for the lab, 10 for the check)
**Prerequisites**: Modules 1 and 2. For the lab: Docker with Compose, Git and curl
**DORA Capability**: Version control, Deployment automation

You run an app without starting it yourself. You push what should run to Git, and a small
agent makes it so, puts it back when someone changes it by hand, and follows you when you
take a mistake back.

| Part | Time | Where |
| --- | --- | --- |
| Read | 5 min | [The module page](../../modules/white-belt/module-03-gitops-principles.md), sections 1 and 2 |
| Lab | 35 min, a guess until learners have timed it | [Lab 01: Let Git Run Your App](lab-01/instructions.md) |
| Check | 10 min | [The module page](../../modules/white-belt/module-03-gitops-principles.md#4-check-yourself-10-minutes), section 4 |

**Validation**: `bash white-belt/module-03-gitops-principles/lab-01/validate.sh`

**You've mastered it when** the lab's check passes and you score 80% or more on the questions.

**Why there's no uFawkes stack in this lab**: none of the stacks that White Belt uses has a
GitOps agent. The agent here is a short script made for learning. Green Belt uses Argo CD.

➡️ **Next**: [Module 4: Your First Deployment](../module-04-first-deployment/README.md)
