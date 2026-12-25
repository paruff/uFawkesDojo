# Module 2: DORA Metrics — Measuring Delivery Performance

**Belt Level**: 🥋 White Belt
**Estimated Time**: 85 minutes (40 min theory + 45 min hands-on labs)
**Prerequisites**: Module 1 completed. No Grafana or DORA experience assumed.
**DORA Capability**: Monitoring and Observability, Continuous Delivery

---

## Theory

Full theory content — the Four (now Five) Key Metrics, performance levels,
the business case, and common misconceptions — lives in
[`modules/white-belt/module-02-dora-metrics.md`](../../modules/white-belt/module-02-dora-metrics.md).
Read that first; this page is the lab launcher.

## Module Structure

| Section | Time   | Description                                                |
| ------- | ------ | ------------------------------------------------------------ |
| Theory  | 40 min | The DORA key metrics, performance levels, business case      |
| Lab 01  | 25 min | Watch real DORA metrics move live in Grafana (uFawkesObs)    |
| Lab 02  | 20 min | Send an event the way a pipeline does, and trace it         |

---

## Lab

➡️ **[Lab 01: See DORA Metrics Live in Grafana](lab-01/instructions.md)**

Unlike Module 1's lab (which runs against the Kubernetes-based `fawkes`
platform), this lab runs against **uFawkesObs** — the Docker Compose
observability plane — because that's where a real, working DORA pipeline
already exists today. You'll start the stack, send one real deployment
event, and watch the Deployment Frequency panel move within about a
minute. No Kubernetes required.

**Validation**: `bash lab-01/validate.sh` (run from inside your local
`uFawkesObs` checkout — see the lab for the exact path)

➡️ **[Lab 02: Emit a Delivery Event and See It in Grafana](lab-02/instructions.md)**

Do this one after Lab 01, on the same stack. You'll send an event with the
script a pipeline uses, then find it in the DORA metrics and in the logs.

---

## Success Criteria

You have mastered this module when you can:

- Explain each DORA key metric to a non-technical colleague in one sentence
- Look at the `dora-overview` and `dora-metrics` Grafana dashboards and say
  what each panel means
- Explain what a "deployment event" is and how it reaches a dashboard
- Say what changed in the DORA model in 2025 (four keys replaced by five)

---

## Next Steps

After completing this module, proceed to:

➡️ **Module 3: GitOps Principles**

For the deep-dive version of this material (metric correlation, building a
collector from scratch, benchmarking, presenting to leadership), see
**Brown Belt Module 14: DORA Metrics Deep Dive** once you've completed the
Green Belt modules.
