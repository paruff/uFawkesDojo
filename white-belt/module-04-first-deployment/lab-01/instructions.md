# Lab 01: Release, Break and Recover Your Own App

**Module**: White Belt, Module 4: Your First Deployment
**Estimated Time**: 45 minutes (a guess until learners have timed it)
**Difficulty**: Beginner (Modules 1 to 3 done)
**Runs against**: [uFawkesDevX v1.5.0](https://github.com/uFawkes/uFawkesDevX/releases/tag/v1.5.0) and [uFawkesObs v1.0.0](https://github.com/uFawkes/uFawkesObs/releases/tag/v1.0.0) (Docker Compose)

You'll put your own app into production on your laptop, change it, break it, and bring it
back. Then you'll read the DORA metrics your own releases made.

"Production" here is a second copy of the app, with its own settings and its own port. The
steps are the ones a team uses. The scale is not.

---

## Before you start: three questions from earlier modules

Write your answers down without looking back. The answers are at the end.

1. Module 1: what does the Score service do with a `score.yaml`?
2. Module 2: a team deployed ten times and one deploy failed. What is the change failure rate?
3. Module 3: what does it mean that Git is the source of truth?

---

## Step 1: Start both stacks (5 minutes)

You need the uFawkesDevX folder from Module 1 and the uFawkesObs folder from Module 2. The
commands below expect both in `~/dojo-labs`. If yours are somewhere else, change the paths.

```bash
cd ~/dojo-labs/uFawkesObs
make up-dora

cd ~/dojo-labs/uFawkesDevX
make up
make status
```

**Expected**: every service in the last table says `(healthy)`.

You also need Git to know your name, because every release here is a commit:

```bash
git config --global user.name
git config --global user.email
```

If either prints nothing, set it with `git config --global user.name "Your Name"`, and the
same for `user.email`.

---

## Step 2: Make an app and commit it (5 minutes)

```bash
cd ~/dojo-labs/uFawkesDevX
cookiecutter templates/python-flask-app --no-input \
  project_name="My First App" \
  project_slug="my-first-app"

git -C my-first-app init -q -b main
git -C my-first-app add .
git -C my-first-app commit -q -m "First version"
git -C my-first-app log --oneline
```

**Expected**: one line, with a short code and `First version`. That code names this exact
version of your app. You'll see it again.

Look at the three files a release is made from:

```bash
cat my-first-app/src/app.py
cat my-first-app/score.yaml
cat my-first-app/deploy/staging.env my-first-app/deploy/production.env
```

- `src/app.py` is the app. `/` shows a message, and `/health` says whether it's working.
- `score.yaml` says what the app needs to run, without saying how.
- `deploy/` has one settings file for each environment. Only the port differs so far.

---

## Step 3: Deploy it, first to staging, then to production (5 minutes)

This step is a worked example. Run it, then read what happened.

```bash
cd ~/dojo-labs/uFawkesDevX
export DORA_INGESTION_URL=http://localhost:8088

make deploy APP=my-first-app ENV=staging
make deploy APP=my-first-app ENV=production
```

**Expected**, with your own code in place of `3f1c2a9b7d10`:

```text
Building my-first-app:3f1c2a9b7d10
Deploying my-first-app:3f1c2a9b7d10 to staging
staging is healthy: my-first-app 3f1c2a9b7d10 at http://localhost:8091 (2s)
Deploying my-first-app:3f1c2a9b7d10 to production
production is healthy: my-first-app 3f1c2a9b7d10 at http://localhost:8092 (2s)
```

"Building" appears once. Both environments run the same image, so what you tried in staging
is what production got:

```bash
docker ps --filter name=my-first-app --format '{{.Image}}  {{.Ports}}'
curl -s http://localhost:8092/
```

```text
  one commit ──▶ one image ──┬──▶ staging     deploy/staging.env     localhost:8091
                             └──▶ production  deploy/production.env  localhost:8092
```

For each deploy, `make deploy` built an image from the commit (or reused it), asked the
Score service to turn `score.yaml` into a Compose file, started it with that environment's
settings, and waited for `/health` to answer.

✅ **Checkpoint**: <http://localhost:8092> shows `My First App is running`.

---

## Step 4: Change it (5 minutes)

Open `my-first-app/src/app.py` in your editor. Change the message in `index()` from
`My First App is running` to `Version two is running`, and save.

**Predict before you run this**: you haven't committed the change. What will staging show?

```bash
make deploy APP=my-first-app ENV=staging
curl -s http://localhost:8091/
```

Were you right? `make deploy` releases commits, not unsaved work, so anyone can tell what is
running. Now commit it and release it properly:

```bash
git -C my-first-app commit -q -am "Say version two"

make deploy APP=my-first-app ENV=staging
make deploy APP=my-first-app ENV=production
curl -s http://localhost:8092/
```

✅ **Checkpoint**: production shows `Version two is running`.

---

## Step 5: Break it (10 minutes)

Two edits, as a colleague in a hurry might make them.

1. In `my-first-app/src/app.py`, add this line right under `app = Flask(__name__)`:

   ```python
   GREETING = os.environ["GREETING"]
   ```

2. In `my-first-app/deploy/staging.env`, add this line at the end:

   ```text
   GREETING=hello
   ```

**Predict**: write down what will happen in staging, and what will happen in production.

```bash
git -C my-first-app commit -q -am "Read a greeting from the settings"

make deploy APP=my-first-app ENV=staging
```

Staging first, as before. Then production:

```bash
make deploy APP=my-first-app ENV=production || echo "make stopped with exit code $?"
curl -s http://localhost:8092/ || echo "production does not answer"
```

Read the last lines it printed. They hold the reason, and the way back.

✅ **Checkpoint**: staging answers on port 8091, and production doesn't answer on 8092.
Before you go on, write one sentence: why did staging pass and production fail?

---

## Step 6: Recover it (5 minutes)

Your users are waiting, so bring back the last version that worked. Finding the bug can come
later. That version is one commit back:

```bash
GOOD=$(git -C my-first-app rev-parse --short=12 HEAD~1)
make deploy APP=my-first-app ENV=production VERSION="$GOOD"
curl -s http://localhost:8092/
```

✅ **Checkpoint**: production shows `Version two is running` again.

It took seconds, because the image, the spec and the settings of that commit were all still
there. Nothing had to be rebuilt or remembered.

---

## Step 7: Read the metrics your releases made (5 minutes)

In Module 2 you typed the deployment events yourself. This time `make deploy` sent one for
every production deploy. Staging sends none, because its deploys don't reach users.

You deployed to production four times. **Predict** the change failure rate, then look:

```bash
sleep 20
curl -s http://localhost:8088/metrics | grep 'team_id="local/my-first-app"'
```

**Expected**, among other lines:

```text
dora_deployment_frequency_per_week{team_id="local/my-first-app",...} 0.7
dora_cfr_pct{team_id="local/my-first-app",...} 0.25
```

- **Change failure rate**: one of four deploys failed, so 0.25, or 25%.
- **Deployment frequency**: three good deploys in the last 30 days, written as a weekly rate.
- **Lead time** and **recovery time** are there too. Yours are minutes, because you
  committed, released and recovered within this lab. A real team's are not.

These numbers describe one lab. They show where such numbers come from, and say nothing
about how good you are.

---

## Step 8: Finish the job yourself (5 minutes)

Production is back, but the new version still can't run there. Fix it, with no commands from
us this time:

- Production has to answer again with your newest commit, not the older one.
- Release it to staging first.

If you're stuck, compare the two files in `my-first-app/deploy/`.

---

## Step 9: Check your work

```bash
# From your uFawkesDojo checkout
cd /path/to/uFawkesDojo
bash white-belt/module-04-first-deployment/lab-01/validate.sh
```

**Expected**: `Passed : 6`, `Failed : 0`. Each line that fails says what to do next.

---

## Think about it

Write a few sentences. No script checks them.

1. Why did staging pass and production fail, although both ran the same image?
2. What could catch this before production does?
3. You went back to the older version before looking for the bug. When would that be the
   wrong choice?

**Compare with ours, after you've written yours:**

1. The image was the same, but the settings weren't. The new code needs `GREETING`, and only
   `deploy/staging.env` had it.
2. A check that both settings files hold the same names. Or code that starts with a sensible
   default and says so. Another look at the change before it's merged could help too.
3. When going back is worse than the bug. If the new version had already changed the
   database, the old one might not be able to read it.

**Answers to the first three questions**: 1. It checks the file against the Score schema, and
can turn it into a Compose file. 2. 10%, one in ten. 3. What's in Git is what should be
running, so you change the system by changing Git.

---

## Clean up

This was the last lab that uses these stacks in White Belt. Stop your app, then the stacks:

```bash
docker compose -p my-first-app-staging down
docker compose -p my-first-app-production down

cd ~/dojo-labs/uFawkesDevX && make stop
cd ~/dojo-labs/uFawkesObs && docker compose --profile core --profile dora down
```

Keep both folders: Yellow Belt uses uFawkesDevX's templates again.

---

## Troubleshooting

| Problem | Cause | Fix |
| --- | --- | --- |
| `No rule to make target 'deploy'` | Your uFawkesDevX is older than v1.5.0 | In that folder: `git fetch --depth 1 origin tag v1.5.0 && git checkout v1.5.0`, then `make build && make up` |
| `my-first-app is not a Git repository yet` | Step 2's `git init` didn't run | Run Step 2's second half again |
| `Author identity unknown` | Git doesn't know your name | Set `user.name` and `user.email`, as in Step 1 |
| `the Score service isn't running` | uFawkesDevX is stopped | `make up` in the uFawkesDevX folder |
| `address already in use` on 8091 or 8092 | Something else has the port | Change `HOST_PORT` in that environment's file, commit, and deploy again. Use your port wherever the lab says 8091 or 8092 |
| `Warning: http://localhost:8088 didn't take the event` | uFawkesObs isn't up | `make up-dora` in the uFawkesObs folder. The deploy itself worked |
| No lines for `local/my-first-app` in Step 7 | `DORA_INGESTION_URL` wasn't set, or you opened a new terminal | Run the `export` line from Step 3, then deploy to production again |
| Your numbers differ from Step 7 | You deployed to production more or fewer times | Nothing is broken. Count your deploys and work out the rate |
| `destination ... already exists` in Step 2 | You did this lab before | `rm -rf my-first-app`, then run Step 2 again |

---

➡️ **Next**: back to the [Module 4 README](../README.md). In Module 5, a pipeline runs the
checks for you.
