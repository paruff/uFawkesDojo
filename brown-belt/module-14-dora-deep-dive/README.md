# Module 14: DORA Metrics Deep Dive with uFawkesObs

**Belt Level**: 🟤 Brown Belt
**Estimated Time**: 3-4 hours (25 min theory + 60 min lab + 10 min quiz)
**Prerequisites**: Module 13 completed, uFawkesObs v1.0.1 running with DORA profile
**DORA Capability**: All five DORA metrics, Monitoring & Observability, Data-Driven Decision Making

---

## Learning Objectives

By the end of this module, you will be able to:

- ✅ Calculate and track all five DORA metrics automatically using uFawkesObs DORA profile
- ✅ Build comprehensive DORA dashboards in Grafana using uFawkesObs datasources
- ✅ Implement metric collection across the entire delivery pipeline with uFawkesPipe/Score Service
- ✅ Analyze trends and identify improvement opportunities
- ✅ Benchmark against industry standards
- ✅ Use metrics to drive platform improvements
- ✅ Present DORA metrics to leadership effectively

---

## Module Structure

| Section       | Time   | Description                                         |
| ------------- | ------ | --------------------------------------------------- |
| Theory        | 25 min | DORA metrics refresher, uFawkesObs DORA architecture |
| Architecture  | 15 min | dora-api in-process compute, event flow, scrape    |
| Calculations  | 15 min | How each metric is computed in uFawkesObs          |
| Lab 01        | 60 min | Deploy DORA profile, send events, build dashboard   |
| Quiz          | 10 min | 10-question knowledge check                        |

---

## Theory Summary (25 minutes)

### The Five DORA Metrics (Refresher)

| Metric | What It Measures | Elite group, 2023 |
|--------|-------------------|-------------------|
| **Deployment Frequency** | How often you deploy | On demand |
| **Lead Time for Changes** | Commit → Production time | Less than one day |
| **Change Failure Rate** | % of deployments causing failures | 5% |
| **Failed Deployment Recovery Time** | Time to recover from a failed deployment | Less than one hour |
| **Deployment Rework Rate** | % of deployments caused by incidents | Not measured until 2024 |

The last column is from [DORA's 2023 report](https://dora.dev/research/2023/dora-report/2023-dora-accelerate-state-of-devops-report.pdf), page 12. Use it for scale, not as a target: compare an application with its own past.

### uFawkesObs DORA Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                    uFawkesObs DORA Architecture                             │
├─────────────────────────────────────────────────────────────────────────────┤
│                                                                             │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐                 │
│  │   uFawkes    │───▶│  dora-api    │───▶│  SQLite DB   │                 │
│  │   Pipe /     │    │  (Port 8088) │    │  (Events)    │                 │
│  │  Score Svc   │    └──────┬───────┘    └──────────────┘                 │
│  └──────────────┘         │                               │               │
│                           ▼                               │               │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │        dora-api — in-process compute loop                        │   │
│  │              (Aggregates events → DORA metrics)                 │   │
│  │                            │                                    │   │
│  │                            ▼                                    │   │
│  │  ┌─────────────────────────────────────────────────────────┐   │   │
│  │  │              Prometheus (PromQL queries)                  │   │   │
│  │  │         PromQL queries → Grafana dashboards               │   │   │
│  │  └─────────────────────────────────────────────────────────┘   │   │
│  └─────────────────────────────────────────────────────────────────┘   │
│                               │                                      │
│                               ▼                                      │
│  ┌─────────────────────────────────────────────────────────────────┐   │
│  │                        Grafana                                   │   │
│  │   DORA Dashboards (5 panels)                                    │   │
│  └─────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Components

| Component | Role in DORA |
|-----------|--------------|
| **dora-api** | Receives deployment events via HTTP, stores in SQLite, computes DORA metrics in-process, exposes them on `/metrics` |
| **Prometheus** | Scrapes `dora-api:8088/metrics`, stores time-series metrics, PromQL queries |
| **Grafana** | Dashboards, visualization, alerting UI |

---

## Lab

➡️ **[Lab 01: DORA Metrics with uFawkesObs](lab-01/instructions.md)**

This lab walks you through:
1. Verifying DORA profile is running (`make up-dora`)
2. Sending deployment events to dora-api
3. Querying DORA metrics via PromQL
4. Building Grafana dashboard with all 5 DORA metrics
5. Testing failure/recovery scenarios
6. Configuring DORA-specific alerting

**Runs against**: [uFawkesObs `v1.0.1`](https://github.com/paruff/uFawkesObs/releases/tag/v1.0.1) with DORA profile

> **Run for real on 2026-11-10 against `v1.0.1` (stable), from a fresh clone, through the stack's APIs.** Grafana's browser-only clicks were not exercised in a browser. See the [audit](../../docs/ai-sdlc/compose-curriculum/audit-2026-10-06.md).

**Prerequisites**: Module 13 completed, uFawkesObs running with `make up-dora`

**Validation**: `bash brown-belt/module-14-dora-deep-dive/lab-01/validate.sh`

---

## Success Criteria

You have mastered this module when you can:

- Deploy uFawkesObs with DORA profile (`make up-dora`)
- Send deployment events to dora-api and verify they're processed
- Query all 5 DORA metrics via PromQL in Grafana
- Build a complete DORA dashboard with all 5 metrics
- Configure alerting on DORA metric thresholds
- Analyze trends and identify bottlenecks

---

## Next Steps

After completing this module, proceed to:

➡️ **[Module 15: SLIs, SLOs, and Error Budgets](../module-15-slis-slos/README.md)**
