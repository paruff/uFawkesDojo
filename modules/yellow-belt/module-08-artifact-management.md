# Module 8: Artifact Management

**Belt Level**: 🟡 Yellow Belt
**Duration**: about 65 minutes: 5 to read, 50 for the lab, 10 for the check
**Prerequisites**: Modules 5 to 7
**DORA Capabilities**: Deployment automation, Version control

---

## 1. What you'll be able to do

By the end you can:

- say which commit and which image production runs, and prove it
- move one image from staging to production without building it again
- explain why a tag isn't proof of what's inside, and what a signature adds
- clean up old images without losing the one production needs

You've mastered this module when the lab's check passes and you score 80% or more on the
questions below.

---

## 2. Read this first (5 minutes)

### What an artifact is

An **artifact** is what a build leaves behind and what you deploy: here, a container image. A
**registry** stores images, so that every environment can fetch the same one.

```text
  commit ──build once──▶ image ──push──▶ registry ──┬──▶ staging
                                            │       └──▶ production
                                            └── old images are removed
```

*One commit makes one image. Staging and production fetch that same image from the registry.
Images that nobody needs any more are removed.*

### Two names for one image

| | Tag | Digest |
| --- | --- | --- |
| **Looks like** | `my-app:3f1c2a9` | `my-app@sha256:9b2e...` |
| **Who picks it** | You | It's worked out from the content |
| **Can it move to another image?** | Yes, unless the registry locks it | No |
| **Good for** | People: "which commit is this?" | Machines: "is it exactly this one?" |

You need both. Tag each image with its commit, so that a person can find the code. Deploy by
digest, so that you know what runs. `latest` helps with neither: it says nothing about the
commit, and it moves with every push.

### Build once, then promote

**Promotion** means that the image you tried in staging goes on to production, unchanged. DORA's
guidance on [deployment automation](https://dora.dev/capabilities/deployment-automation/) asks
for the same packages in every environment. If you built again, you'd ship something nobody has
tried.

### What a signature tells you

You sign a digest with a private key. Anyone with the public key can check two things: this is
exactly the image that was signed, and whoever signed it had the key.

It doesn't say that the image is safe or that it works. And it helps only if something **checks**
it and refuses an image without one.

### Cleaning up

Every build adds an image, and space costs money. A rule like "keep the newest ten" sounds safe,
until production has run the same version for a month. So a clean-up has to know what's in use.

### What the research says, and doesn't

- [NIST's framework for secure software](https://nvlpubs.nist.gov/nistpubs/specialpublications/nist.sp.800-218.pdf)
  asks teams to let others check that a release wasn't changed, and to keep what they need for
  that. It's guidance from a standards body, not a measurement.
- A [2024 study of four public package registries](https://arxiv.org/abs/2401.14635) found that
  more packages get signed where it's required, and that dedicated tools make for better
  signatures. So let a pipeline sign, rather than asking people to remember it.
- We found no study that measures whether signing or clean-up makes a team deliver better. We do
  them for what they prevent.

---

## 3. Do the lab (50 minutes)

➡️ **[Lab 01: One Image, From Build to Clean-up](../../yellow-belt/module-08-artifact-management/lab-01/instructions.md)**

Everything runs on your machine, the registry too. You do by hand what a pipeline does in a
team, because uFawkesPipe [can't do all of it yet](https://github.com/uFawkes/uFawkesPipe/issues/292).

---

## 4. Check yourself (10 minutes)

Answer without looking back. 80% is 7 of the 8. If you miss one, the note under it says
where to look. Then you can try that part of the lab again with a new version of your app.

### Questions

#### Question 1

**Production runs `my-app:latest`. A user reports a bug. What's your first problem?**

- [ ] A) `latest` is slower to download
- [x] B) You can't tell which commit it was built from
- [ ] C) `latest` can't be signed
- [ ] D) Staging can't use the same tag

**Explanation**: `latest` moves with every push and names no commit. *Missed it? Do Step 2 again.*

---

#### Question 2

**Which name proves that two servers run exactly the same image?**

- [ ] A) The tag
- [x] B) The digest
- [ ] C) The container's name
- [ ] D) The date it was built

**Explanation**: The digest is worked out from the content, so the same digest means the same image. *Missed it? Do Step 4 again.*

---

#### Question 3

**Staging looks good. How does the version get to production?**

- [ ] A) Build the same commit again, for production
- [x] B) Deploy the image that staging runs
- [ ] C) Copy the code to the production server
- [ ] D) Push the image again as `latest`

**Explanation**: You tried that image, so that's the one your users should get. *Missed it? Read "Build once, then promote".*

---

#### Question 4

**Someone pushes another image under your tag, and you deploy the tag. What stops it?**

- [ ] A) The registry notices the change
- [ ] B) Docker compares it with the old one
- [x] C) The deploy checks the signature, and that image has none from your key
- [ ] D) Nothing can

**Explanation**: The signature belongs to the digest you signed. *Missed it? Do Step 5 again.*

---

#### Question 5

**An image has a valid signature from your team's key. What do you know?**

- [ ] A) It has no known holes
- [ ] B) It passed all tests
- [x] C) It's exactly the image that someone with the key signed
- [ ] D) It was built today

**Explanation**: A signature says who and what, not how good. *Missed it? Read "What a signature tells you".*

---

#### Question 6

**All your images are signed, but nothing checks the signatures. How much safer are you?**

- [ ] A) Fully safe
- [ ] B) Safe in production only
- [x] C) Hardly at all, because an unsigned image still gets deployed
- [ ] D) Less safe than before

**Explanation**: It's the refusal that protects you. *Missed it? Look at the second step in `deploy.sh`.*

---

#### Question 7

**Your clean-up keeps the ten newest images. When does that break production?**

- [ ] A) When two images have the same size
- [x] B) When production runs an older image and has to fetch it again
- [ ] C) When you build on a weekend
- [ ] D) Never

**Explanation**: It may keep running for weeks. Then the server restarts, and the image is gone. *Missed it? Do Step 6 again.*

---

#### Question 8

**You deleted old tags, and the registry is as big as before. Why?**

- [ ] A) The tags come back after a restart
- [ ] B) Digests can't be deleted
- [x] C) Removing a tag only removes a name. The content goes in a separate step
- [ ] D) Signatures take up the space

**Explanation**: That step is called garbage collection. *Missed it? Look at the end of `cleanup.sh`.*

---

### Two questions in your own words

No one marks these. Writing the answer helps you remember it.

1. Explain to a colleague why you deploy a digest and not a tag.
2. Write a clean-up rule for your team in two sentences. What does it have to know?

---

## 5. Take it to work

Pick one app your team ships, and find out:

- From the running container, can you get to the commit? How long does it take?
- Does production run the image that staging ran, or a new build?
- Who deletes old images, and how do they know what's still in use?

---

**Next**: Green Belt, [Module 9: GitOps with ArgoCD](../green-belt/module-09-gitops-argocd.md), where images run on Kubernetes. A Yellow Belt assessment is not built yet.

**Questions?** Ask in [Q&A](https://github.com/uFawkes/uFawkesDojo/discussions/categories/q-a), or [report a problem](https://github.com/uFawkes/uFawkesDojo/issues).

**Last Updated**: December 2026
