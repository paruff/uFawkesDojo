# Module 7: Security Scanning and Quality Gates

**Belt Level**: 🟡 Yellow Belt
**Estimated Time**: about 65 minutes (5 to read, 50 for the lab, 10 for the check)
**Prerequisites**: Modules 5 and 6. For the lab: Docker, Git, `make`, `jq`, `cookiecutter`, and Python 3 with PyYAML
**DORA Capability**: Pervasive security

You give an app three security problems: a library with known holes, a leaked key and risky
code. Each time the pipeline stops, you find out why, and you decide what to do about it.

| Part | Time | Where |
| --- | --- | --- |
| Read | 5 min | [The module page](../../modules/yellow-belt/module-07-security-scanning.md), sections 1 and 2 |
| Lab | 50 min, a guess until learners have timed it | [Lab 01: Make Security Findings Stop the Pipeline](lab-01/instructions.md) |
| Check | 10 min | [The module page](../../modules/yellow-belt/module-07-security-scanning.md#4-check-yourself-10-minutes), section 4 |

**Runs against**: [uFawkesPipe v3.1.1](https://github.com/uFawkes/uFawkesPipe/releases/tag/v3.1.1) and [uFawkesDevX v1.5.0](https://github.com/uFawkes/uFawkesDevX/releases/tag/v1.5.0). No server and no GitHub account needed

**Validation**: `bash yellow-belt/module-07-security-scanning/lab-01/validate.sh`

**You've mastered it when** the lab's check passes and you score 80% or more on the questions.

➡️ **Next**: [Module 8: Artifact Management](../module-08-artifact-management/README.md)
