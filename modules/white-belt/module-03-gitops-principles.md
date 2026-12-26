# Module 3: GitOps Principles

**Belt Level**: 🥋 White Belt
**Duration**: about 50 minutes: 5 to read, 35 for the lab, 10 for the check
**Prerequisites**: Modules 1 and 2. For the lab: Docker with Compose, Git and curl
**DORA Capabilities**: Version control, Deployment automation

---

## 1. What you'll be able to do

By the end you can:

- release a change by pushing to Git, without touching the machine it runs on
- say what an agent does when someone changes a running system by hand
- take a mistake back with `git revert`, and explain why the history keeps it
- name the four GitOps principles, and point to each one in something you ran
- say what GitOps doesn't do for you

You've mastered this module when the lab's check passes and you score 80% or more on the
questions below.

---

## 2. Read this first (5 minutes)

### The idea

Suppose five people can change what runs on a server. On Monday one of them fixes something
by hand. By Friday nobody can say what is running, or why. The system has **drifted** from
what everyone believes it is.

GitOps gives that question one answer: **what's in Git is what should be running**. An agent
keeps the two the same.

```text
  you ──push──▶ Git ◀──asks, again and again── agent ──changes──▶ what runs
                                                 ▲                    │
                                                 └──── compares ◀─────┘
```

*You push to Git. The agent asks Git what should run, compares that with what does run, and
fixes the difference. Then it starts again.*

### The four principles

These come from [OpenGitOps](https://opengitops.dev/), which wrote a shared
definition. The right column is what each one is in the lab.

| Principle | What it means | In the lab |
| --- | --- | --- |
| **Declarative** | You write down what should run, not the steps to get there | `compose.yaml` |
| **Versioned and immutable** | Every version is kept, and an old one never changes | The commits in Git |
| **Pulled automatically** | The agent fetches it. Nobody sends it | The `git fetch` in the agent |
| **Continuously reconciled** | The agent keeps comparing and correcting | The agent's loop |

### Push or pull

In many teams, a pipeline logs in to the server and changes it. That is a **push**, and the
pipeline needs a password that can change production. With a **pull**, the agent already runs
beside the app and only has to read Git. That is one less powerful password outside. The agent
itself still has that power, so it needs protecting too.

### What GitOps doesn't do

- **It doesn't check your change.** The agent ships a mistake as faithfully as a fix. You'll
  see that. Reviews and tests come before the change reaches Git.
- **It only corrects what it compares.** The lab's agent sees whether the app runs, and with
  which settings. It doesn't see whether the app works well.
- **Real tools don't all correct everything at once.** Argo CD, for example, [doesn't undo a
  change made by hand](https://argo-cd.readthedocs.io/en/stable/user-guide/auto_sync/) unless
  you switch that on.

### What the research says, and doesn't

- **Many cloud native teams use some of it.** In [CNCF's 2024
  survey](https://www.cncf.io/reports/cncf-annual-survey-2024/), 77% of 689 answers said that
  some, much or nearly all of their practices follow GitOps principles. These are people
  close to that community, so the figure doesn't describe all software teams.
- **Teams that do more of it report better delivery.** The [State of GitOps
  report](https://octopus.com/publications/state-of-gitops-report) found this in 660 answers.
  Octopus Deploy published it, and it sells deployment tools. A survey like this shows what
  goes together. It can't show that GitOps is the cause.
- **Version control matters beyond code.** DORA's research links [keeping everything a system
  needs in version control](https://dora.dev/capabilities/version-control/) with continuous
  delivery. That includes configuration, not only the app.

So GitOps is well worth knowing. Nobody can promise you a number for what it will do for
your team.

---

## 3. Do the lab (35 minutes)

➡️ **[Lab 01: Let Git Run Your App](../../white-belt/module-03-gitops-principles/lab-01/instructions.md)**

You need Docker, Git and curl. You don't need a uFawkes stack: none of the ones White Belt
uses has a GitOps agent, so the lab brings a small one that you can read in a minute.

---

## 4. Check yourself (10 minutes)

Answer without looking back. 80% is 7 of the 8. If you miss one, the note under it says
where to look. Then you can try that part of the lab again with a change of your own.

### Questions

#### Question 1

**You edited `compose.yaml` and committed it, but the app didn't change. Why?**

- [ ] A) The agent only looks once a day
- [x] B) You didn't push, and the agent reads the shared repository
- [ ] C) You have to restart the agent after each change
- [ ] D) The agent waits for someone to approve it

**Explanation**: Your commit was only in your own copy. *Missed it? Do Step 3 again.*

---

#### Question 2

**A colleague changes a setting on the running system by hand. The agent is set to correct drift. What happens?**

- [ ] A) Their change stays until the next release
- [ ] B) The agent copies their change into Git
- [x] C) The agent puts the setting from Git back
- [ ] D) The agent stops and waits

**Explanation**: The agent changes what runs, never what's in Git. To keep the fix, they'd have to put it in Git. *Missed it? Do Step 4 again.*

---

#### Question 3

**You push a change with a mistake in it. What does the agent do?**

- [ ] A) It refuses the change
- [x] B) It applies the change
- [ ] C) It goes back to the last good version
- [ ] D) It asks you to confirm

**Explanation**: The agent makes things match Git. Finding the mistake is the job of a review and of tests, before that. *Missed it? Do Step 5 again.*

---

#### Question 4

**What does `git revert` do to the mistake in your history?**

- [ ] A) It removes the commit
- [ ] B) It hides the commit from the agent
- [x] C) It adds a new commit that undoes it, and keeps the old one
- [ ] D) It moves the commit to another branch

**Explanation**: You can still see what ran and when. *Missed it? Look at the last output of Step 5.*

---

#### Question 5

**Which of these is written declaratively?**

- [ ] A) "Stop the app, download version two, then start it"
- [x] B) "Version two of the app should be running on port 8093"
- [ ] C) "If version one runs, upgrade it"
- [ ] D) "Run the install script again"

**Explanation**: It says what should be true. The others are steps. *Missed it? Read `compose.yaml` again.*

---

#### Question 6

**What is the main security difference when an agent pulls, instead of a pipeline pushing?**

- [ ] A) Git no longer needs a password
- [ ] B) Nobody can change the system any more
- [x] C) No system outside needs the right to change production
- [ ] D) The app is encrypted

**Explanation**: The agent runs beside the app and only reads Git. It is powerful itself, so it still needs protecting. *Missed it? Read "Push or pull".*

---

#### Question 7

**The agent says all is well, but users say the app gives wrong answers. How can both be true?**

- [ ] A) The agent is broken
- [x] B) What runs matches Git, and what's in Git has a bug
- [ ] C) Git is out of date
- [ ] D) That can't happen with GitOps

**Explanation**: Matching Git and working well are two different things. *Missed it? Read "What GitOps doesn't do".*

---

#### Question 8

**A report finds that teams with more GitOps practices deliver better. What can you conclude?**

- [ ] A) GitOps makes teams deliver better
- [ ] B) Teams without GitOps deliver badly
- [x] C) The two go together in that survey, and the cause is open
- [ ] D) Your team will speed up by the same amount

**Explanation**: Strong teams may adopt more practices of every kind. A survey can't tell which came first. *Missed it? Read "What the research says, and doesn't".*

---

### Two questions in your own words

No one marks these. Writing the answer helps you remember it.

1. Name the four principles, and for each one say what it was in the lab.
2. A teammate says "with GitOps we don't need tests". What do you answer, in three sentences?

---

## 5. Take it to work

Pick one system your team runs, and find out:

- Where is it written down what should be running? Is it in one place?
- Who can change it by hand, and would anyone notice?
- If a change went wrong today, would you take it back in Git or on the machine?

---

**Next**: [Module 4: Your First Deployment](module-04-first-deployment.md), where you deploy an app of your own, break it, and bring it back.

**Questions?** Ask in [Q&A](https://github.com/uFawkes/uFawkesDojo/discussions/categories/q-a), or [report a problem](https://github.com/uFawkes/uFawkesDojo/issues).

**Last Updated**: December 2026
