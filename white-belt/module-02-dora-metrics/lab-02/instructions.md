# Lab 02: Emit a Delivery Event and See It in Grafana

**Module**: White Belt — Module 2: DORA Metrics
**Estimated Time**: 20 minutes
**Difficulty**: Beginner (no CI/CD pipeline experience required)
**Prerequisites**: [Lab 01](../lab-01/instructions.md) completed. This lab uses the same uFawkesObs checkout and the two events you sent there.
**Runs against**: [uFawkesObs `v1.0.0`](https://github.com/uFawkes/uFawkesObs/releases/tag/v1.0.0) (your Lab 01 checkout, Docker Compose) + [uFawkesAI `v2.3.1`](https://github.com/uFawkes/uFawkesAI/releases/tag/v2.3.1) scripts

---

## What this lab does

In Lab 01 you wrote a deployment event by hand. A real pipeline uses a script.
Here you run that script, `emit-dora-event.sh`, and follow its event to the two
places it goes:

| The event goes to | Through | You see it in |
| --- | --- | --- |
| **`dora-api`**, which computes the DORA metrics | `POST /event` on port 8088, as in Lab 01 | The **DORA Metrics** dashboard |
| **Loki**, which stores logs | The OpenTelemetry collector on port 4318 | **Explore** |

They are separate. An event that only reaches the logs never changes a DORA
number.

---

## Prerequisites

Run this lab in one terminal: the settings in Step 1 last until you close it.

```bash
# From inside your uFawkesObs checkout (Lab 01).
# Starts the stack if you stopped it. Your Lab 01 events are kept.
make up-dora
make status

# Get the scripts, in a folder next to uFawkesObs
cd ..
git clone -c advice.detachedHead=false --depth 1 --branch v2.3.1 \
  https://github.com/uFawkes/uFawkesAI.git
cd uFawkesAI
```

Every line of `make status` should show ✅. If one shows ❌, wait half a minute
and run it again in uFawkesObs.

**Tools required**: everything from Lab 01, plus `jq` (`brew install jq` or
`sudo apt install jq`). `gh`, the GitHub CLI, is optional.

---

## Step 1 — Predict, then emit (5 minutes)

After Lab 01 you have one successful and one failed deployment. The dashboard
shows a Deployment Frequency of about **0.23** per week and a Change Failure
Rate of **50%**.

You are about to send one more **successful** deployment. Write down what you
think both numbers will become.

Then tell the script what a pipeline would tell it, and emit the event:

```bash
# From inside your uFawkesAI checkout:
export GITHUB_REPOSITORY=your-name/dojo-lab               # keep this value: it matches Lab 01
export CI_PIPELINE_URL=https://example.com/ci/3           # the pipeline run that deployed it
export DORA_INGESTION_URL=http://localhost:8088           # dora-api: the DORA metrics
export OTEL_EXPORTER_OTLP_ENDPOINT=http://localhost:4318  # the collector: the logs

bash scripts/emit-dora-event.sh deploy-marker --status success --environment production
```

**Expected output**: one line of JSON. The part that `dora-api` receives is
`dora_event`:

```json
{"schema_version":"1.0","event_type":"deployment","repo":"your-name/dojo-lab","service":"dojo-lab","environment":"production","commit_sha":"2cf67b4afc9bfa934fd69f9da138a1449deb7d82","deployed_at":"2026-12-25T07:51:59Z","status":"success","pipeline_url":"https://example.com/ci/3","ai_assisted":false}
```

If you have `gh` installed, you also see warnings about looking up a pull
request. That is expected: `your-name/dojo-lab` isn't a real repository.

> **What just happened**: the script took the repository and pipeline from the
> settings you exported, and the commit from the checkout you are in. It sent the
> same event to `dora-api` and to the collector. Run it **once**: each run counts
> as another deployment.

---

## Step 2 — Watch the DORA numbers move (5 minutes)

`dora-api` recomputes every 15 seconds. Wait 20 seconds, then ask it:

```bash
sleep 20
curl -s http://localhost:8088/metrics | grep -E '^dora_(deployment_frequency_per_week|cfr_pct)'
```

**Expected output**:

```
dora_deployment_frequency_per_week{team_id="your-name/dojo-lab",tier="medium"} 0.4666666666666667
dora_cfr_pct{team_id="your-name/dojo-lab",tier="low"} 0.3333333333333333
```

Now see the same numbers in Grafana. Open **<http://localhost:3000>** and log in
as `admin` with the password in your uFawkesObs `.env`. Go to **Dashboards →
uFawkesObs — DORA Metrics** and refresh. The panels take up to two minutes to
catch up.

| Panel | Before | After | Why |
| --- | --- | --- | --- |
| **Deployment Frequency** | 0.23 | 0.47 | Two successful deployments in 30 days, per week |
| **Change Failure Rate** | 50% | 33.3% | One failure out of three deployments |
| **Lead Time for Changes** | 0 | 0 | Needs the time of the first commit, which the script reads from a real pull request |

✅ **Checkpoint**: Deployment Frequency reads about **0.47**. Compare it with
your prediction. If you were off, was it the weekly rate, or which deployments
count?

---

## Step 3 — Find the same event in the logs (5 minutes)

When a number on a dashboard looks wrong, the logs show what was really sent.

1. In Grafana, open **Explore** and choose the **Loki** data source.
2. Switch the query editor to **Code** and run:

   ```logql
   {service_name="dojo-lab", exporter="OTLP"} | json | line_format "{{.body}}" | json | event="deploy-marker"
   ```

3. Open the log line. You should see the event from Step 1, with the same
   `commit_sha`.

The query reads from left to right: pick the log stream of your service, unwrap
the collector's envelope to get the event itself, then keep only deployments.

uFawkesAI has a script that checks this path without a browser. It sends a
marked `job-finish` event, which is not a deployment and changes no DORA number,
and waits for it to arrive:

```bash
# From inside your uFawkesAI checkout:
bash scripts/verify-dora-event-in-loki.sh
```

**Expected output** (your marker differs):

```
LogQL: {service_name="dojo-lab", exporter="OTLP"} | json | line_format "{{.body}}" | json | event="job-finish" | step="verify-20261225T075159Z-22822"
✅ Event found in Loki:
{"@timestamp":"2026-12-25T07:51:59Z","level":"info","logger":"dora",...}
```

✅ **Checkpoint**: you have seen one event in two places: as a number on the
dashboard and as a line in the logs.

---

## Step 4 — Retrieval check (3 minutes)

Answer these without looking back. Write your answers down.

1. Which two places did the script send your event to, and what does each one do
   with it?
2. A teammate's deployment shows up in the logs, but Deployment Frequency didn't
   move. What would you check first?
3. You sent one more successful deployment. Why did Change Failure Rate go down
   when nothing was fixed?
4. Why is Lead Time still empty, and what would the event need?

(Suggested answers: 1 = `dora-api`, which computes the metrics, and Loki, through
the collector, which stores the log line; 2 = whether the event was also sent to
`dora-api`, so whether `DORA_INGESTION_URL` was set and the script printed a
warning; 3 = it is a ratio: still one failure, now out of three deployments;
4 = `first_commit_at`, the time of the first commit, which comes from the pull
request. Missed question 1 or 2? Look at the table under "What this lab does".
Missed 3 or 4? Look at the "Why" column in Step 2.)

---

## Step 5 — Run the validation script

```bash
# From inside your uFawkesAI checkout, in the same terminal:
bash /path/to/uFawkesDojo/white-belt/module-02-dora-metrics/lab-02/validate.sh
```

It finds your Grafana password in the uFawkesObs folder next to this one.

**Expected output** (all checks pass):

```
[INFO] Starting White Belt Module 02 Lab 02 validation...
[✓] Prerequisite: docker is installed
[✓] Prerequisite: curl is installed
[✓] Prerequisite: jq is installed
[✓] Prerequisite: gh is installed
[✓] Stack: ufawkesdora-ingestion container is running
[✓] dora-api DORA metrics (in-process compute): reachable
[✓] Stack: grafana container is running
[✓] dora-api Health: reachable
[✓] Grafana Health: reachable
[✓] uFawkesAI scripts: found in /path/to/uFawkesAI
[✓] DORA metrics: dora-api counted your deployment (0.4666666666666667 per week for your-name/dojo-lab)
[✓] Loki: your deploy-marker event is in the logs
[✓] verify-dora-event-in-loki.sh: marker event found in Loki
[INFO] Checking DORA Metrics dashboard via Grafana API...
[✓] Grafana Dashboard: DORA Metrics Dashboard reachable via Grafana API

==========================================
Total Tests: 14
Passed: 14
Failed: 0
==========================================
[✓] All tests passed! ✅
```

Without `gh` there are 13 tests, and the `gh` line reads `[⊘]`. That is fine.

---

## Clean Up

```bash
# From your uFawkesObs checkout:
docker compose --profile core --profile dora down
```

This stops the containers and keeps your events. Nothing else needs removing.

---

## Troubleshooting

| Problem | Cause | Fix |
| --- | --- | --- |
| `deploy-marker needs a commit SHA … and a pipeline URL` | `CI_PIPELINE_URL` isn't set, or you opened a new terminal | Run the whole Step 1 block again |
| `POST to http://localhost:8088/event failed` | The stack isn't up | `make up-dora`, then `make status`, in uFawkesObs |
| The logs show the event, but the numbers didn't change | `DORA_INGESTION_URL` wasn't set, so the event only went to the logs | Run the whole Step 1 block again |
| Deployment Frequency reads 0.7 or more | You ran the emit command more than once, and each run is a deployment | Nothing is broken: every extra success adds about 0.23 |
| Deployment Frequency reads 0.23 | Lab 01's events aren't in this stack, so this is your first deployment | Do Lab 01, Steps 2 and 3, in this uFawkesObs checkout |
| The dashboard still shows the old numbers | The panels refresh every 60 seconds | Check `curl` in Step 2 first, then wait up to two minutes |
| `verify-dora-event-in-loki.sh` prints `SKIP` | Loki isn't reachable | `make up-dora`, then `make status`, in uFawkesObs |
| `destination path 'uFawkesAI' already exists` | You cloned an older version before | Rename the old folder, then clone again |

---

➡️ **Next**: Return to [Module 2 README](../README.md), then continue to
Module 3: GitOps Principles.
