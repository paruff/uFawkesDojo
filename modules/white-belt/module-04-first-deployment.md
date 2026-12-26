# Module 4: Your First Deployment

**Belt Level**: 🥋 White Belt
**Duration**: about 60 minutes: 5 to read, 45 for the lab, 10 for the check
**Prerequisites**: Modules 1, 2 and 3, with uFawkesDevX and uFawkesObs on your machine
**DORA Capabilities**: Deployment automation, Continuous delivery

---

## 1. What you'll be able to do

By the end you can:

- release one version of an app to staging, then the same version to production
- say what is running in each environment, down to the commit
- explain why a release can pass in staging and fail in production
- bring production back in seconds
- read the DORA metrics your own releases made

You've mastered this module when the lab's check passes and you score 80% or more on the
questions below.

---

## 2. Read this first (5 minutes)

### Building, releasing and deploying

Three words that often get mixed up:

| Word | What happens | In the lab |
| --- | --- | --- |
| **Build** | The code becomes something you can run | One container image, made from one commit |
| **Release** | That image is tied to the settings of one environment | The image plus `deploy/staging.env` or `deploy/production.env` |
| **Deploy** | The release starts running where people use it | `make deploy` starts it and waits until it's healthy |

### Build once, deploy the same thing everywhere

```text
  one commit ──▶ one image ──┬──▶ staging     + staging settings
                             └──▶ production  + production settings
```

*One commit makes one image. The same image goes to staging and to production. Only the
settings differ.*

If you built again for production, you'd be running something nobody had tried. DORA's
guidance on [deployment automation](https://dora.dev/capabilities/deployment-automation/)
says the same: use the same packages and the same process in every environment, and keep
the settings of each environment in version control.

This also narrows the search when something goes wrong. If staging works and production
doesn't, the image isn't the difference. Look at the settings first.

### Every release should have a way back

Many outages start with a change. In its [SRE book](https://sre.google/sre-book/introduction/),
Google puts it at roughly 70%. That is Google's own experience, and the book gives no data
for it. Its advice is to roll changes out gradually, notice problems fast, and go back
safely.

Going back is quick when each version still exists as a whole: its image, its spec and its
settings. A commit can hold the last two and name the first. In the lab you go back by
naming an older commit.

Going back isn't always right. If the new version already changed the database, the old one
may not cope with it.

### What the research says, and doesn't

DORA's research finds that teams that practise
[continuous delivery](https://dora.dev/capabilities/continuous-delivery/) tend to deliver
better and report less burnout. It comes from surveys, so it shows what goes together. It
doesn't prove that deploying this way will change your team's numbers.

### What this lab leaves out

- **A pipeline.** You run every step by hand. In Module 5, a pipeline does the checking.
- **More than one copy.** Each deploy here has a gap of a second or so, while one container
  replaces another. Real platforms avoid that by running several.
- **A server.** Everything runs on your laptop. Kubernetes comes in Green Belt.

---

## 3. Do the lab (45 minutes)

➡️ **[Lab 01: Release, Break and Recover Your Own App](../../white-belt/module-04-first-deployment/lab-01/instructions.md)**

You deploy your own app, change it, break it, recover it, and read the metrics it made.

---

## 4. Check yourself (10 minutes)

Answer without looking back. 80% is 7 of the 8. If you miss one, the note under it says
where to look, and then you can try that part of the lab again with a change of your own.

### Questions

#### Question 1

**You want to know which version of your app is in production. What tells you for certain?**

- [ ] A) The newest commit in Git
- [x] B) The commit in the running container's image name
- [ ] C) The last version that passed in staging
- [ ] D) The message on the app's home page

**Explanation**: The newest commit may not be deployed, as you saw in Step 4 of the lab. The image name comes from the commit it was built from. *Missed it? Run Step 3's `docker ps` again.*

---

#### Question 2

**You edited a file, didn't commit it, and ran `make deploy`. What was deployed?**

- [ ] A) Your edit
- [ ] B) Nothing, because it stops with an error
- [x] C) The last commit, without your edit
- [ ] D) Your edit, but only in staging

**Explanation**: `make deploy` releases commits. It prints a note that your changes weren't included. *Missed it? Do Step 4's prediction again.*

---

#### Question 3

**Why run the same image in staging and production, instead of building it again?**

- [ ] A) It uses less disk space
- [x] B) What you tried is exactly what your users get
- [ ] C) Docker can't build the same code twice
- [ ] D) Production has no build tools

**Explanation**: A second build can pick up something different, such as a newer library. *Missed it? Read "Build once, deploy the same thing everywhere".*

---

#### Question 4

**The same image works in staging and stops at once in production. Where do you look first?**

- [ ] A) The app's code
- [ ] B) The Dockerfile
- [x] C) What differs between the two environments, such as their settings
- [ ] D) The Score service

**Explanation**: The code and the image are the same in both places, so they can't be the only cause. *Missed it? Compare the two files in `deploy/`, as in Step 8.*

---

#### Question 5

**Production is down after your release. The last version worked, and the release changed no data. What do you do first?**

- [ ] A) Find the bug and fix it
- [x] B) Deploy the last version that worked
- [ ] C) Restart the container a few times
- [ ] D) Deploy the same version to staging again

**Explanation**: Users get the app back in seconds, and you can look for the bug without them waiting. *Missed it? Do Steps 5 and 6 again.*

---

#### Question 6

**A team deploys 20 times in a month and 3 deploys fail. What is its change failure rate?**

- [ ] A) 3%
- [x] B) 15%
- [ ] C) 17.6%
- [ ] D) 85%

**Explanation**: 3 of 20 is 15%. The failed deploys count in the total too. *Missed it? Work out yours from Step 7.*

---

#### Question 7

**Why doesn't `make deploy` send an event for staging?**

- [ ] A) Staging never fails
- [ ] B) uFawkesObs refuses events from staging
- [x] C) DORA's metrics are about changes that reach production
- [ ] D) Staging has no commit

**Explanation**: If staging counted, the numbers would describe your practice runs, not what your users got. *Missed it? Read the start of Step 7.*

---

#### Question 8

**When could going back to the older version make things worse?**

- [ ] A) When the older version is more than a week old
- [x] B) When the new version already changed the database in a way the older one can't read
- [ ] C) When staging still runs the new version
- [ ] D) When the older version has fewer features

**Explanation**: The older code would meet data it doesn't understand. *Missed it? Read "Every release should have a way back".*

---

### Two questions in your own words

No one marks these. Writing the answer helps you remember it.

1. Explain to a colleague, in three sentences, why your release passed in staging and
   failed in production.
2. How does your own team go back to an earlier version today? How long would it take?

---

## 5. Take it to work

Pick one app your team runs, and find out:

- Which commit is in production right now? How do you know?
- Do staging and production run the same build?
- When did someone last practise going back?

If any of these is hard to answer, that is a useful thing to bring to your team.

---

**Next**: Yellow Belt, [Module 5: CI Fundamentals](../yellow-belt/module-05-ci-fundamentals.md), where a pipeline runs these checks for you.

**Questions?** Ask in [Q&A](https://github.com/uFawkes/uFawkesDojo/discussions/categories/q-a), or [report a problem](https://github.com/uFawkes/uFawkesDojo/issues).

**Last Updated**: December 2026
