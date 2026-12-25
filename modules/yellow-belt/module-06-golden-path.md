# Module 6: Golden Path Pipelines with uFawkesPipe

**Belt Level**: 🟡 Yellow Belt
**Duration**: 60 minutes
**Prerequisites**: Module 5 (CI Fundamentals) complete
**DORA Capabilities**: Continuous Integration (CD3, CD4), Deployment Pipeline
**Runs against**: uFawkesPipe v2.0.1. Every statement here about what a setting does was checked against that version's generator, and every contract on this page was run through it (2026-12-25).

---

## 1. Learning Objectives (3 minutes)

By the end of this module, you will be able to:

- ✅ Explain what a golden path is, and what it costs
- ✅ Write a `.fawkespipe.yml` contract and predict which pipeline steps it generates
- ✅ Tell which contract settings take effect and which are ignored
- ✅ Say which steps can overlap, and prove it from a run's timings
- ✅ Compare repeat runs, and name what changed

### Success Criteria

You've mastered this module when you can:

- Read a contract you haven't seen and list the steps it generates
- Spot a setting in it that does nothing
- Point at two steps that overlapped in a run of your own
- Pass the lab's `validate.sh` (7 checks) and score 8 out of 10 on the quiz

---

## 2. What Is a Golden Path? (10 minutes)

**The problem.** Picture 50 teams that each write their own pipeline. The files start out similar and drift apart. When a security step has to change, someone has to find and edit 50 files.

A **golden path** is one answer. Spotify's engineers, who use the term for their own tooling, define it as [the "opinionated and supported" path to "build something"](https://engineering.atspotify.com/2020/08/how-we-use-golden-paths-to-solve-fragmentation-in-our-software-ecosystem). "Opinionated" means someone has made the choices for you. "Supported" means someone keeps them working. The same article warns that a path can hide so much that people stop understanding what runs under it. That is why this module has you read the generated file.

In uFawkesPipe, the golden path for a pipeline has two parts:

1. **A contract**, `.fawkespipe.yml`. Your team owns it. It names the stages you want.
2. **A generator**, `scripts/generate_woodpecker_yml.py`. The platform team owns it. It turns each enabled stage into a step in `.woodpecker.yml`, the file Woodpecker runs.

```
.fawkespipe.yml  →  make generate-pipeline  →  .woodpecker.yml  →  Woodpecker runs it
 (you edit this)     (the platform team's)      (don't edit this)
```

**What you gain**: teams get the same step for the same stage. When the platform team improves a step, each team regenerates its pipeline and gets the change.

**What it costs**: you can only ask for what the generator supports. A team that needs something else has to change the generator, or leave the path. And the change isn't automatic: until a team regenerates and commits, it runs the old steps. `make check-pipeline` fails when the two files have drifted apart, so you can run it in CI.

> **Think first**: which of your own team's pipelines share the most copied lines? That is where a golden path would help most.

---

## 3. From Contract to Pipeline (15 minutes)

### A complete, working contract

This is the contract you write in the lab. It is all the generator needs:

```yaml
app:
  name: my-golden-path-app
  language: python

stages:
  lint:
    enabled: true
    commands:
      - language: python
        cmd: pip install -q ruff && ruff check .
  test:
    enabled: true
    commands:
      - language: python
        cmd: pip install -q -r requirements.txt pytest && python -m pytest
  dependency_scan:
    enabled: true
    tools:
      - trivy
```

It generates three steps: `lint`, `test` and `dependency-scan`.

Each step starts in a clean container, so each command installs what it needs. The image comes from `app.language`:

| `app.language` | Image for `lint` and `test` |
|---|---|
| `python` | `python:3.12-slim` |
| `java` | `maven:3.9-eclipse-temurin-21` |
| `nodejs` | `node:20-slim` |
| `go` | `golang:1.22` |

Any other language stops the generator with an error.

### The stages you can enable

| Stage | What its step does | Needs |
|---|---|---|
| `lint`, `test` | Runs your command | A command for your language |
| `sast` | SonarQube scan, then Trivy and Bandit | SonarQube and a token. Module 7 covers its known faults in v2.0.x |
| `dependency_scan` | Trivy or OSV-Scanner over the repo's files. Fails on any finding | Nothing |
| `build` | Builds an image with Buildpacks and pushes it to Docker Hub (`builder: cnb`, the default), or runs `docker build` (`builder: docker`) | Registry secrets and the Docker socket |
| `image_scan` | Trivy over the built image. Fails on any finding | A built image |
| `dast` | OWASP ZAP against a running app | `target_url` |
| `defectdojo` | Uploads the scan reports | DefectDojo and a token |
| `push` | `docker push`, only with `builder: docker` | Registry sign-in |
| `deploy` | Starts the image with Docker, Compose or SSH | A tagged image. Module 8 covers its known faults |
| `notify_obs` | Sends a deployment event to uFawkesObs | The `dora_ingestion_url` secret |

### Settings that look real but do nothing

The contract format accepts more than the generator reads. At v2.0.1 it ignores these without a warning:

| Setting | What you might expect | What happens |
|---|---|---|
| `advanced.parallel` | Steps run side by side | Ignored. See Section 4 for what does decide it |
| `advanced.timeout` | The run stops after that many minutes | Becomes a comment in `.woodpecker.yml`. Set the timeout in Woodpecker's repo settings |
| `stages.test.coverage.threshold` | The run fails under that coverage | Ignored. Put it in your test command, for example `pytest --cov=src --cov-fail-under=75` |
| `stages.dependency_scan.fail_on`, `stages.image_scan.severity` and `fail_on` | Only serious findings fail the run | Ignored. Any finding fails the step |
| `stages.lint.dockerfile` | The Dockerfile is linted | Ignored. Add a linter to your lint command |
| `build.image.registry` and `tags` | The image goes there with those tags | Ignored. The generator reads only `namespace` and `name` |
| `kubernetes`, `notifications`, `resources` | Deployments, messages, limits | No step is generated |

There is no cache setting. `lint` and `test` install their packages again on every run, which you will see in the lab's timings.

**The habit to take away**: after you edit a contract, regenerate and read `.woodpecker.yml`. If your setting isn't there, it does nothing.

### Starting from an example

uFawkesPipe's `examples/` folder has four contracts. We ran each through the v2.0.1 generator:

| File | Result |
|---|---|
| `.fawkespipe-python-flask.yml` | Generates six steps |
| `.fawkespipe-go.yml` | Generates six steps |
| `.fawkespipe-java-maven.yml` | Stops: `unsupported dependency_scan.tools` |
| `.fawkespipe-nodejs-express.yml` | Stops: `unsupported dependency_scan.tools` |

The Java and Node.js files list two scanners, and the generator accepts one. Change `tools` to `[trivy]` and both generate six steps. `.fawkespipe.yml.example` has the same fault.

Generating isn't the same as running. All four enable `sast` and `build`, so they need SonarQube and registry secrets before a run can pass.

---

## 4. What Runs in Parallel, and How to Measure It (10 minutes)

Woodpecker runs steps one after another, in file order, until any step has a `depends_on`. From then on, it starts every step that has none at the same time, and the others wait for the steps they name ([Woodpecker's workflow syntax](https://woodpecker-ci.org/docs/usage/workflow-syntax)).

The generator writes one `depends_on`: `test` waits for `lint`. No other step gets one. So `lint` and `dependency-scan` start together.

By the same rule, a `build` step doesn't wait for your tests: it has no `depends_on` either. Don't read the order of steps in the file as a promise that a failed test stops what comes after it.

**Predict before you look.** `lint` takes 8 seconds, `dependency-scan` takes 12 and `test` takes 9. They follow a `clone` that takes about 4. How long is the run, and when does `test` start?

<details>
<summary>What the lab's run showed</summary>

```
build 2: success, total 26s
  clone             success  start +1s   dur 3s
  lint              success  start +4s   dur 8s
  dependency-scan   success  start +4s   dur 12s
  test              success  start +16s  dur 9s
```

`lint` and `dependency-scan` started at the same second. `test` started at +16s, when the slower of the two ended, and not at +12s, when `lint` ended. The file, and Woodpecker's own rule, would have you expect +12s. The timings show what happened.
</details>

### Measure, change one thing, measure again

Woodpecker's API gives each step's start and end, and its run page shows the same as bars. The lab has the command.

1. Run the pipeline three times and write down each step's time. The first run is often slower, because it downloads images.
2. Find the step on the longest path. Making a step faster shortens the run only if other steps wait for it.
3. Change one thing.
4. Run it three times again and compare.

Three runs are few. If the gap between "before" and "after" is no bigger than the gap between two runs of the same pipeline, you haven't shown an improvement.

---

## 5. Hands-On Lab (about 30 minutes)

➡️ **[Lab 01: Build Your Golden Path Pipeline](../../yellow-belt/module-06-golden-path/lab-01/instructions.md)**

You will:

1. Read the contracts of two golden-path repos
2. Write a contract for a scaffolded Flask app and generate its pipeline
3. Push it to GitHub and activate the repo in Woodpecker
4. Run it and find the steps that overlapped
5. Compare the timings of repeat runs

**Prerequisites**: the stack and accounts from Module 5's lab
**Validation**: `bash yellow-belt/module-06-golden-path/lab-01/validate.sh`

---

## 6. Knowledge Check (5 minutes)

**Instructions**: Answer all 10 questions without looking back. You need 8/10 (80%) to pass. Unlimited attempts allowed.

#### Question 1

**What is a golden path?**

- [ ] A) The fastest build configuration
- [x] B) A supported, opinionated way to do a common task
- [ ] C) A deployment strategy
- [ ] D) A security scanning tool

**Explanation**: It makes one good way easy. Teams can still leave it when it doesn't fit.

---

#### Question 2

**Which file do you edit to change your pipeline?**

- [ ] A) `Makefile`
- [ ] B) `.woodpecker.yml`
- [x] C) `.fawkespipe.yml`
- [ ] D) `pipeline.yaml`

**Explanation**: `.woodpecker.yml` is generated. An edit there is lost the next time someone runs `make generate-pipeline`.

---

#### Question 3

**A contract enables `lint`, `test` and `dependency_scan`. Which steps start together?**

- [ ] A) All three
- [x] B) `lint` and `dependency-scan`
- [ ] C) `lint` and `test`
- [ ] D) None, unless `advanced.parallel` is on

**Explanation**: `test` has `depends_on: [lint]`. The other two have none. `advanced.parallel` is ignored.

---

#### Question 4

**Your second run is as slow as your first in the `test` step. Why?**

- [ ] A) The cache is full
- [x] B) The pipeline has no dependency cache, so `pip install` runs again every time
- [ ] C) `advanced.timeout` is too high
- [ ] D) Woodpecker runs one step at a time

**Explanation**: Each step starts in a clean container, and the generator sets up no cache.

---

#### Question 5

**You set `advanced.timeout: 30`. What does it do?**

- [ ] A) Stops the run after 30 minutes
- [ ] B) Stops each step after 30 minutes
- [x] C) Adds a comment to `.woodpecker.yml`
- [ ] D) Makes the generator fail

**Explanation**: Set the real timeout in the repo's settings in Woodpecker.

---

#### Question 6

**Which stage fails the run when a package in `requirements.txt` has a known vulnerability?**

- [ ] A) `lint`
- [ ] B) `test`
- [x] C) `dependency_scan`
- [ ] D) `notify_obs`

**Explanation**: It runs Trivy (or OSV-Scanner) over the repo's files and fails on any finding.

---

#### Question 7

**The platform team improves the `dependency-scan` step. When does your pipeline get it?**

- [ ] A) At once
- [ ] B) At your next push
- [x] C) After you regenerate `.woodpecker.yml` and commit it
- [ ] D) Never

**Explanation**: Woodpecker runs the committed file. `make check-pipeline` tells you when it has fallen behind.

---

#### Question 8

**You want the run to fail when test coverage is under 75%. What works at v2.0.1?**

- [ ] A) `stages.test.coverage.threshold: 75`
- [x] B) `--cov-fail-under=75` in the test command
- [ ] C) `advanced.coverage: 75`
- [ ] D) Nothing

**Explanation**: The generator runs your command as you wrote it and ignores `coverage`.

---

#### Question 9

**What builds the image when `build.builder` is `cnb`?**

- [ ] A) Your `Dockerfile`
- [ ] B) SonarQube
- [x] C) Cloud Native Buildpacks, through `pack build`
- [ ] D) Portainer

**Explanation**: Buildpacks need no `Dockerfile`. The same step also pushes the image.

---

#### Question 10

**You changed a command, and one run went from 26 to 25 seconds. What have you shown?**

- [ ] A) The change made the pipeline faster
- [x] B) Not much yet: compare several runs before and after
- [ ] C) The cache works
- [ ] D) `test` runs in parallel

**Explanation**: In the lab, runs of an unchanged pipeline took 26 and 25 seconds. A gap that size is normal variation.

---

### Quiz Results

- ✅ **Passed** (8+): go on to the lab, or to Module 7 if you've done it.
- ❌ **Not yet** (<8): questions 1, 2 and 7 are in Section 2, questions 5, 6, 8 and 9 in Section 3, and questions 3, 4 and 10 in Sections 3 and 4.

---

## 7. Reflection & Next Steps (5 minutes)

1. Which setting on this page did you expect to work?
2. What would your team lose by taking a golden path, and what would it gain?
3. What would you measure to know whether it helped?

**Come back in a few days** and answer from memory: which steps start together, and why?

### Preview: Module 7

**Security Scanning & Quality Gates** adds a planted vulnerability, a leaked secret, and SonarQube to the same kind of pipeline.

---

## Module Completion

**Next Steps**:

1. ✅ Mark this module complete in your Backstage profile
2. 💬 Share your completion in [Show and tell](https://github.com/uFawkes/uFawkesDojo/discussions/categories/show-and-tell) (optional)
3. ➡️ **Continue to Module 7** when ready

**Progress**: 2 of 4 modules toward Yellow Belt (50% complete)

**Questions or issues?** Ask in [Q&A](https://github.com/uFawkes/uFawkesDojo/discussions/categories/q-a), or report a bug in [GitHub Issues](https://github.com/uFawkes/uFawkesDojo/issues).

---

**Module Author**: Fawkes Learning Team
**Last Updated**: December 2026 — rewritten to match what uFawkesPipe v2.0.1 does (#137)
**Version**: 3.0
