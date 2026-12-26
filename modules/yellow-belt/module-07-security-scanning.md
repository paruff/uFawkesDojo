# Module 7: Security Scanning and Quality Gates

**Belt Level**: 🟡 Yellow Belt
**Duration**: about 65 minutes: 5 to read, 50 for the lab, 10 for the check
**Prerequisites**: Modules 5 and 6
**DORA Capability**: Pervasive security

---

## 1. What you'll be able to do

By the end you can:

- add a security gate to a pipeline, and show that it stops a bad change
- find out why a scan stopped the pipeline, from its report
- choose between three answers to a finding: upgrade, replace, or accept with a reason
- explain why a leaked key isn't fixed by deleting it
- say what a clean scan does and doesn't tell you

You've mastered this module when the lab's check passes and you score 80% or more on the
questions below.

---

## 2. Read this first (5 minutes)

### A gate, and what each scan can see

A **scan** looks for problems. A **gate** is a scan that can stop a change. Without the second
part, a scan is a report that somebody has to remember to read.

No scan sees everything. Each one looks at a different part of what you ship:

```text
  your code        libraries        passwords        the image        the running app
      │                │                │                │                   │
   Bandit            Trivy            Trivy            Trivy            OWASP ZAP
      └───────── in the lab's pipeline ─────────┘       by hand          not in this lab
```

| Scan | Finds | Misses |
| --- | --- | --- |
| **Libraries** | Known holes in the versions you use | Holes nobody has published yet |
| **Passwords and keys** | Text that looks like a key | A password that looks like a word |
| **Your code** | Patterns that are often risky | Whether a visitor may see someone else's data |
| **The image** | Known holes in everything it's built on | The same as for libraries |
| **The running app** | Weak settings that can be seen from outside | Pages it can't reach |

### Three answers to a finding

| Finding | Usual answer | Why |
| --- | --- | --- |
| A library with a known hole | **Upgrade** | A newer version doesn't have it |
| A leaked key | **Replace it, and switch the old one off** | Deleting it leaves it in Git's history, and someone may have copied it |
| Something that can't hurt you where the app runs | **Accept it, with a reason** | The next reader has to be able to tell a decision from a shortcut |

### A gate that always says no gets switched off

A scan can report hundreds of things, and most of them may not matter to you. In a [study with
20 developers](https://research.google/pubs/why-dont-software-developers-use-static-analysis-tools-to-find-bugs/),
all of them found such tools useful. False alarms, and the way warnings are shown, put them off
using them. So decide what stops a change, for example serious holes that have a fix, and what
only goes on a list.

### What the research says, and doesn't

- **"A bug costs 100 times more in production" isn't a law.** You'll see that claim with neat
  prices for each stage. A [study of 171 software
  projects](https://arxiv.org/abs/1609.04886) looked for it and found no evidence that problems
  found later are always harder to fix.
- **Scan early for simpler reasons.** The change is small, its author still remembers it, and
  nobody depends on it yet.
- **Leaked keys tend to stay leaked.** A [2019 study of public GitHub
  repositories](https://ndss-symposium.org/wp-content/uploads/2019/02/ndss2019_04B-3_Meli_paper.pdf)
  found that 81% of the keys it detected were still there about two weeks later.
- **Teams that deliver well report less time on security fixes.** In DORA's 2016 survey, high
  performers spent [50% less time](https://dora.dev/capabilities/pervasive-security/) on them
  than low performers. That's an older survey, and it shows what goes together, not what causes
  what.

### What this lab leaves out

uFawkesPipe can also run SonarQube, scan a running app with OWASP ZAP, and collect findings in
DefectDojo. They need a lot of memory and set-up, and they'd teach the same three answers. Its
[pipeline contract](https://github.com/uFawkes/uFawkesPipe/blob/v3.1.1/docs/pipeline-contract.md)
says how to switch them on.

---

## 3. Do the lab (50 minutes)

➡️ **[Lab 01: Make Security Findings Stop the Pipeline](../../yellow-belt/module-07-security-scanning/lab-01/instructions.md)**

The pipeline runs on your own machine. You need no server and no GitHub account, and the key
you plant never leaves your laptop.

---

## 4. Check yourself (10 minutes)

Answer without looking back. 80% is 7 of the 8. If you miss one, the note under it says
where to look. Then you can try that part of the lab again with a finding of your own.

### Questions

#### Question 1

**What turns a scan into a gate?**

- [ ] A) It runs every night
- [ ] B) It writes a report
- [x] C) A finding makes the pipeline stop
- [ ] D) The security team reads the results

**Explanation**: In the lab, `--exit-code 1` does that. *Missed it? Look at the `dependency-scan` step in your `.woodpecker.yml`.*

---

#### Question 2

**`dependency-scan` failed, and its log doesn't say why. What do you do?**

- [ ] A) Run the pipeline again
- [x] B) Read the report it wrote
- [ ] C) Remove the newest library
- [ ] D) Switch the scan off until someone has time

**Explanation**: The report names the library, the hole and the version that fixes it. *Missed it? Do Step 3 again.*

---

#### Question 3

**A report shows two holes in one library. One is fixed in 2.20.0 and the other in 2.31.0. What do you choose?**

- [ ] A) 2.20.0
- [x] B) 2.31.0 or newer
- [ ] C) Either one
- [ ] D) An older version, from before the holes were found

**Explanation**: 2.20.0 still has the second hole. *Missed it? Do Step 3's "Your turn" again.*

---

#### Question 4

**You pushed a real key to a public repository, and removed it a minute later. What comes first?**

- [ ] A) Rewrite the Git history
- [ ] B) Nothing, since the file is gone
- [x] C) Switch that key off and make a new one
- [ ] D) Make the repository private

**Explanation**: Someone may have copied it in that minute. Only switching it off makes the copy useless. *Missed it? Do Step 4 again.*

---

#### Question 5

**Bandit stops the pipeline on code that is safe where your app runs. What's a good answer?**

- [ ] A) Remove Bandit
- [ ] B) Add `# nosec` and move on
- [x] C) Add `# nosec B104` with the reason next to it
- [ ] D) Lower the level for all findings

**Explanation**: It accepts one finding, and tells the next reader why. *Missed it? Do Step 5 again.*

---

#### Question 6

**A page passes what a visitor types to a shell command. Bandit reports it. Which answer fits?**

- [ ] A) Accept it, because the page is only for colleagues
- [ ] B) Upgrade Bandit
- [x] C) Change the code so that no shell reads what the visitor typed
- [ ] D) Move the page to another file

**Explanation**: A visitor could add a command of their own. This one can hurt you, so you fix it. *Missed it? Do Step 6 again.*

---

#### Question 7

**An image scan reports 200 holes in the system your image is built on, and 12 of them have a fix. Which rule is the most useful gate?**

- [ ] A) Stop on any finding
- [x] B) Stop on serious findings that have a fix, and list the rest
- [ ] C) Never stop on an image scan
- [ ] D) Stop when there are more than last week

**Explanation**: People can act on it, so they'll keep it. The rest still needs someone to look, but not on every change. *Missed it? Do Step 7 again.*

---

#### Question 8

**All scans pass. What do you know?**

- [ ] A) The app is secure
- [ ] B) The app has no bugs
- [x] C) The scans found none of the problems they look for, today
- [ ] D) Nobody has to review the code

**Explanation**: Scans know published holes and common patterns, and the list grows every day. *Missed it? Read the "Misses" column again.*

---

### Two questions in your own words

No one marks these. Writing the answer helps you remember it.

1. A teammate says "I deleted the key, so we're fine". Explain in three sentences why you
   aren't.
2. Describe a finding that you'd accept, and what you'd write next to it.

---

## 5. Take it to work

Pick one app your team ships, and find out:

- Which scans run on it? Can any of them stop a change?
- When did one last stop something? What happened next?
- Are there findings that somebody accepted? Can you find out why?

---

**Next**: [Module 8: Artifact Management](module-08-artifact-management.md), about what happens to the image after it passes.

**Questions?** Ask in [Q&A](https://github.com/uFawkes/uFawkesDojo/discussions/categories/q-a), or [report a problem](https://github.com/uFawkes/uFawkesDojo/issues).

**Last Updated**: December 2026
