# Module 1: What is an Internal Delivery Platform?

**Belt Level**: 🥋 White Belt
**Estimated Time**: 60 minutes (15 min theory + 20 min hands-on lab + 5 min quiz + 5 min reflection + 10 min demo)
**Prerequisites**: Basic command line, Git, and Docker knowledge
**DORA Capability**: Continuous Delivery (introduction)

---

## Learning Objectives

By the end of this module, you will be able to:

- ✅ Define what an Internal Delivery Platform (IDP) is and explain its core components
- ✅ Articulate why organisations need IDPs using concrete DORA metrics
- ✅ Explain the "Platform as a Product" mindset and its benefits
- ✅ Navigate the uFawkesDevX platform (Backstage portal, Coder, Score service)
- ✅ Scaffold a new service using a golden-path Cookiecutter template
- ✅ Register a service in the Backstage catalog and verify it

---

## Module Structure

| Section   | Time   | Description                                              |
| --------- | ------ | -------------------------------------------------------- |
| Theory    | 15 min | What is an IDP, DORA metrics, Platform as a Product      |
| Demo      | 10 min | uFawkesDevX platform tour (video not produced)            |
| Lab 01    | 20 min | Start uFawkesDevX, explore catalog, scaffold service     |
| Quiz      | 5 min  | 10-question knowledge check                              |
| Reflection| 5 min  | Connect learnings to your work                           |

---

## Theory Summary (15 minutes)

### What is an Internal Delivery Platform?

An **Internal Delivery Platform (IDP)** is a curated set of tools, services, and
self-service capabilities that application teams use to deliver and manage their
software with minimal friction.

Think of it as **"paved roads for software delivery"** — just as cities build roads
so citizens do not have to navigate rough terrain, platforms build golden paths so
developers do not have to navigate infrastructure complexity.

#### The Three Characteristics of an IDP

1. **Self-Service** — developers provision resources and deploy without waiting for tickets
2. **Curated & Opinionated** — the platform team makes thoughtful tool and pattern decisions
3. **Built on Standards** — uses industry-standard tools to avoid vendor lock-in

### Why DORA Metrics Matter

An IDP should make delivery faster and safer by removing toil, adding quality gates and
providing golden paths. DORA metrics tell you whether yours does. It isn't automatic: in
[DORA's 2024 research](https://dora.dev/research/2024/2024-DORA-Report-Infographic.pdf),
organizations with a dedicated platform team saw 6% higher team productivity, while people
using a platform saw 8% lower delivery throughput than those without one.

### The uFawkesDevX Platform Components

| Component                | Purpose                                                             |
| ------------------------ | ------------------------------------------------------------------- |
| **Backstage**            | Developer portal — service catalog, TechDocs, golden path scaffolder |
| **Coder**                | Cloud IDE — provisions ephemeral devcontainer workspaces            |
| **Score Service**        | Workload spec validation and pipeline triggering                    |
| **Plugin Manager**       | Platform extension and plugin management                            |
| **API Gateway**          | Unified entry point for all platform APIs                           |
| **Golden Path Templates**| Cookiecutter templates pre-wired with devcontainer, Score, CI/CD   |

---

## Lab

➡️ **[Lab 01: Scaffold a Service via Golden Path Template](lab-01/instructions.md)**

This lab walks you through starting the uFawkesDevX platform, exploring the Backstage
catalog, and scaffolding a new service (`hello-devx`) using the Fawkes golden path
template. You will register the service with the Score service API and verify it there.

**Runs against**: [uFawkesDevX v1.2.0](https://github.com/paruff/uFawkesDevX/releases/tag/v1.2.0) (Docker Compose), not `fawkes`/Kubernetes

> **Run for real on 2026-11-21** against uFawkesDevX v1.2.0; see the lab for what is and is not covered.

**Validation**: `bash white-belt/module-01-what-is-idp/lab-01/validate.sh`

---

## Success Criteria

You have mastered this module when you can:

- Explain to a colleague why your organisation needs a platform (in business terms)
- Navigate the uFawkesDevX Backstage portal and find a service's TechDocs
- Scaffold a new service using the golden path template and confirm it is registered
- Describe how the Score service validates workload specs and triggers pipelines

---

## Next Steps

After completing this module, proceed to:

➡️ **Module 02: DORA Metrics — Measuring Delivery Performance**
