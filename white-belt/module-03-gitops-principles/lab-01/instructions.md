# Lab 01: Let Git Run Your App

**Module**: White Belt, Module 3: GitOps Principles
**Estimated Time**: 35 minutes (a guess until learners have timed it)
**Difficulty**: Beginner (Module 1 done)
**Needs**: Docker with Compose, Git and curl. No uFawkes stack has to be running.

You'll run an app without ever starting it yourself. You write down what should run and push
it to Git, and a small agent makes it so. Then you'll try to go around the agent, ship a
mistake, and take it back.

The agent is a 40-line script made for this lab. Real teams use a tool such as Argo CD, which
you'll meet in Green Belt. The idea is the same, and here you can read all of it.

---

## Before you start: two questions from earlier modules

Write your answers down without looking back. Ours are at the end.

1. Module 1: what is a golden path?
2. Module 2: which DORA metric tells you how long a change takes to reach production?

---

## Step 1: Make the place where the truth lives (5 minutes)

You need two copies of one Git repository:

- `environment.git` is the **shared** one. On a real team it would be on GitHub.
- `environment` is **your own** copy, where you edit.

From your uFawkesDojo checkout:

```bash
LAB="$PWD/white-belt/module-03-gitops-principles/lab-01"
mkdir -p ~/dojo-labs/gitops
cd ~/dojo-labs/gitops

git init -q --bare -b main environment.git
git init -q -b main environment
git -C environment remote add origin ~/dojo-labs/gitops/environment.git

cat > environment/compose.yaml <<'EOF'
# What should be running. The agent reads this file from Git and makes it so.
services:
  web:
    image: hashicorp/http-echo:1.0.0
    command: ["-listen=:5678", "-text=Version one"]
    ports: ["127.0.0.1:8093:5678"]
EOF
git -C environment add compose.yaml
git -C environment commit -q -m "Run version one"
git -C environment push -q -u origin main
git -C environment log --oneline
```

**Expected**: one line, with a short code and `Run version one`.

Read `compose.yaml` again. It says what should run: one app called `web`, which image it uses,
which text it shows, and its port. It doesn't say how to start it.

✅ **Checkpoint**: nothing is running yet. <http://localhost:8093> doesn't answer.

---

## Step 2: Start the agent, and watch (5 minutes)

Open a **second terminal**, and keep both in view. In the second one, from your uFawkesDojo
checkout:

```sh
bash white-belt/module-03-gitops-principles/lab-01/reconcile.sh ~/dojo-labs/gitops/environment.git
```

**Expected**, after a moment to download the image:

```text
09:30:02  Watching /home/you/dojo-labs/gitops/environment.git
09:30:09  Git is at 3f1c2a9 (Run version one). Applied it.
```

Leave it running. Back in your first terminal:

```bash
curl -s http://localhost:8093/
docker ps --filter name=dojo-gitops
```

**Expected**: `Version one`, and one container. You didn't start it. The agent did, because
Git says it should run.

Now open `reconcile.sh` and find its three steps: **pull**, **compare and apply**, **again**.
It does that every five seconds.

---

## Step 3: Release by pushing (5 minutes)

This step is a worked example. In `~/dojo-labs/gitops/environment/compose.yaml`, change
`Version one` to `Version two`, and save.

**Predict before each block**: what will the app show?

You saved the file, and nothing else:

```bash
sleep 10
curl -s http://localhost:8093/
```

You commit it:

```bash
git -C environment commit -q -am "Run version two"
sleep 10
curl -s http://localhost:8093/
```

You push it:

```bash
git -C environment push -q
sleep 10
curl -s http://localhost:8093/
```

**Expected**: `Version one`, `Version one`, then `Version two`. The agent reads the shared
repository and nothing else, so only a push changes what runs.

✅ **Checkpoint**: the agent's terminal shows `Run version two`, and you never told the agent
or Docker to do anything.

---

## Step 4: Go around the agent (5 minutes)

**Predict**: you remove the running app by hand. What happens next?

```bash
docker rm -f dojo-gitops-web-1
curl -s http://localhost:8093/ || echo "nothing answers"
sleep 15
curl -s http://localhost:8093/
```

**Expected**: `Version two` again. What runs had drifted away from what Git says, and the agent
put it back. Its terminal says so. (If the agent was quick, you may not see `nothing answers`.)

What if nobody is watching? Stop the agent: press `Ctrl+C` in its terminal. Then change the app
by hand, as someone might at 2 in the morning. This starts it with a text that isn't in Git:

```bash
sed 's/Version two/Changed by hand/' environment/compose.yaml \
  | docker compose -p dojo-gitops -f - up -d
sleep 1
curl -s http://localhost:8093/
```

**Expected**: `Changed by hand`, and it stays like that. Git still says `Version two`, so anyone
who reads Git is wrong about what runs, and doesn't know it.

**Predict**, then start the agent again with the command from Step 2, and look:

```bash
sleep 10
curl -s http://localhost:8093/
```

**Expected**: `Version two`. Leave the agent running from here on.

✅ **Checkpoint**: write one sentence. A colleague fixes a problem by hand on a system like
this one. What happens to their fix, and what should they have done?

---

## Step 5: Ship a mistake, and take it back (5 minutes)

In `environment/compose.yaml`, change `Version two` to `Verzion three`, typo included.

**Predict**: will the agent stop you?

```bash
git -C environment commit -q -am "Run version three"
git -C environment push -q
sleep 15
curl -s http://localhost:8093/
```

It didn't. The agent makes things match Git. It can't know whether what's in Git is right.

Take it back the same way you shipped it, through Git:

```bash
git -C environment revert --no-edit HEAD
git -C environment push -q
sleep 15
curl -s http://localhost:8093/
git -C environment log --format='%h  %an  %ad  %s' --date=short
```

**Expected**: `Version two`, and four commits. `git revert` didn't erase the mistake. It added
a commit that undoes it, so the history still shows what ran, when, and who changed it.

---

## Step 6: On your own (5 minutes)

No commands from us this time. Use only Git:

- Run a second app beside the first, called `status`, on port 8094, with a text of your own.
- Leave `web` as it is.

If you're stuck, look at how `web` is described in `compose.yaml`. The part inside the
container, `5678`, can stay the same. The agent's terminal tells you if it can't apply your
file.

✅ **Checkpoint**: <http://localhost:8094> shows your text.

---

## Step 7: Check your work

Leave the agent running. From your uFawkesDojo checkout:

```bash
bash "$LAB/validate.sh"
```

**Expected**: `Passed : 5`, `Failed : 0`. One of the checks removes your app, and waits for the
agent to put it back. Each line that fails says what to do next.

---

## Think about it

Write a few sentences. No script checks them.

1. Someone removes a container by hand, and the agent puts it back. When would that be a
   nuisance rather than a help?
2. The agent shipped your typo without a word. What would you put in place, and where, so
   that a mistake is caught before the agent sees it?
3. The agent asks Git for news. The other way round, Git's server would log in to your laptop
   and start the app. Who needs which password in each case?

**Compare with ours, after you've written yours:**

1. During an incident, when you need to stop something fast. You'd have to do that through Git
   too, or stop the agent first, and know how.
2. Before the change reaches `main`: a review, and checks that run on every change. That is
   what Module 5 is about.
3. When the agent asks, it needs to read the repository, and nobody outside needs a way in.
   The other way round, the server needs the right to change your machine.

**Answers to the first two questions**: 1. A supported, ready-made way to do a common job, such
as starting a new service. 2. Change lead time.

---

## Clean up

Stop the agent first: press `Ctrl+C` in its terminal. If you don't, you know what it will do.

```bash
docker compose -p dojo-gitops down
rm -rf ~/dojo-labs/gitops
```

---

## Troubleshooting

| Problem | Cause | Fix |
| --- | --- | --- |
| `Author identity unknown` | Git doesn't know your name | `git config --global user.name "Your Name"`, and the same for `user.email`. Then run the commit again |
| `git init` says `unknown switch 'b'` | Your Git is older than 2.28 | Update Git |
| The agent says `Couldn't apply` and names a port | Something else uses 8093 or 8094 | Change the first port number in `compose.yaml`, commit and push. Use your port wherever the lab says 8093 |
| The agent says `Couldn't apply` and mentions `yaml` | The file has a mistake, often spaces | Compare your new lines with the ones for `web`. What ran before keeps running |
| The app didn't change after a push | The agent stopped, or you pushed nothing | Look at the agent's terminal, then run `git -C environment status` |
| `LAB` is empty, or `environment` isn't found | You opened a new terminal | From your uFawkesDojo checkout, run the `LAB=` line from Step 1, then `cd ~/dojo-labs/gitops` |
| `already exists` in Step 1 | You did this lab before | Do **Clean up**, then start again |

---

➡️ **Next**: back to the [Module 3 README](../README.md). In Module 4 you deploy your own app,
break it, and bring it back.
