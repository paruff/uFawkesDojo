# Module 0: From Vibe Coding to Agentic Engineering

**Belt Level**: 🥋 White Belt
**Duration**: 10 minutes (theory) + Start-here lab
**Prerequisites**: None — this is the entry point
**DORA Capabilities**: AI Capability 1 — Clear and communicated AI stance

---

## 1. Learning Objectives (2 minutes)

### What You'll Learn

By the end of this primer, you will be able to:

- ✅ Distinguish **vibe coding** from **agentic engineering**
- ✅ Explain why vibe coding doesn't scale for team delivery
- ✅ Name the six lifecycle stages in the AI-Native SDLC Playbook, and what changes in each
- ✅ Identify which uFawkes stack supports each stage
- ✅ Know your first step: the "Start here" lab on uFawkesAI (pinned to `v2.0.0`)

### Why It Matters

**The Problem**: *Vibe coding* means prompt, accept, move on. No verification, no shared standards, no measurement. That can be enough for a prototype. On a team it carries risks:
- Inconsistent AI use → unreviewable PRs, hidden quality variance
- No guardrails → security issues, technical debt, test gaps
- "It works" replaces "it's correct" → incidents from AI-introduced bugs
- No feedback loop → can't justify tooling cost or improve usage

**What the research shows**: AI use and stable delivery don't automatically go together. In DORA's survey data:

- **2024**: a 25% increase in AI adoption was associated with an estimated 1.5% decrease in delivery throughput and a 7.2% decrease in delivery stability ([Google's summary of the 2024 report](https://cloud.google.com/blog/products/devops-sre/announcing-the-2024-dora-report)).
- **2025**: AI adoption was associated with higher throughput, but still with lower stability ([Google's summary of the 2025 report](https://cloud.google.com/blog/products/ai-machine-learning/announcing-the-2025-dora-report)).

These are associations in survey answers, not proof of cause. The 2025 summary points to strong automated testing, mature version control and fast feedback as the controls that matter.

**The Solution**: *Agentic engineering* treats AI as a capability to be engineered:
- Structured workflows (intent → spec → plan → execute → verify)
- Explicit guardrails (policy-as-code, automated checks, human gates)
- Measurable outcomes (DORA metrics track whether AI improves delivery)
- Observable agent behavior (telemetry on what agents do, decide, produce)
- Continuous improvement (eval-driven prompt/rule refinement)

### Success Criteria

You've mastered this primer when you can:
- Explain the difference between vibe coding and agentic engineering to a colleague
- Name the six lifecycle stages and say which one your team has changed least
- Articulate why platform teams must build the platform that makes AI safe for the org
- Start the "Start here" lab with confidence

**Mastery bar**: the lab's `validate.sh` passes all 14 checks, and you can answer the lab's two recall questions in your own words. Move on to Module 1 when both are true. If a check fails, its line names the step to redo.

---

## 2. Theory & Concepts (8 minutes)

### The Paper: AI-Native SDLC Playbook

This primer cites **[The AI-Native SDLC Playbook](https://claude.com/blog/the-ai-native-sdlc-playbook)** (Claxton, Anthropic, 2026-08-21).

The playbook covers **six stages of the software lifecycle**. It calls them non-linear, and it does not rank teams by maturity. For each stage it contrasts a traditional way of working with an AI-native one. The first three columns below summarize it; the last column is this course's own mapping.

| Stage | Traditional | AI-native | Where uFawkes supports it (our mapping) |
|-------|-------------|-----------|------------------------------------------|
| **Plan** | Requirements gathered in workshops, written up by hand | An agent draws pain points from the sources into `intent.md` | uFawkesAI templates |
| **Design** | Analysts write a spec that designers then parse | Requirements and design in one session with an agent, versioned in git | uFawkesAI templates |
| **Build** | Tests and code written by hand, documentation afterwards | AI generates tests and code; team knowledge lives in versioned files | uFawkesAI, uFawkesDevX |
| **Test** | QA gates at stage boundaries | Continuous evals during implementation | uFawkesAI evals, uFawkesPipe |
| **Deploy** | People review every line; governance happens in review cycles | Layers of agent review, with human review kept for regulated and critical code | uFawkesPipe policy checks |
| **Maintain** | People watch production for bugs | Agents monitor deployments and write what they find into a new `intent.md` | uFawkesObs |

> **Key insight**: The thread between the stages is the committed artifact. Each stage ends by writing one to version control, and the next stage begins by reading it. The playbook says most organizations sit somewhere between the two columns.

### Vibe Coding vs. Agentic Engineering: The Platform View

Platform engineers don't just *use* AI — they build the **platform that makes AI safe and effective for the whole organization**.

| Platform Responsibility | Vibe Coding Approach | Agentic Engineering Approach |
|-------------------------|----------------------|------------------------------|
| **CI/CD pipelines** | Manual AI-generated YAML | Golden-path templates with policy checks |
| **Code review** | Human reads AI output | Automated rule evaluation + human review |
| **Testing** | "AI wrote tests, good enough" | Mutation testing, contract tests, eval suites |
| **Observability** | None | Agent telemetry, DORA metrics, eval dashboards |
| **Security** | Post-hoc scanning | Shift-left policy-as-code (Rego/OPA) |
| **Onboarding** | "Figure it out" | Runnable "Start here" lab with validation |

### The uFawkes Suite: Built for Agentic Engineering

| Stack | Role in Agentic Engineering |
|-------|------------------------------|
| **uFawkesAI** | Template + devcontainer + agent harnesses (the "Start here" lab runs here) |
| **uFawkesObs** | Observability plane: metrics, logs, traces, DORA dashboards for AI workflows |
| **uFawkesPipe** | CI/CD + policy plane: Woodpecker, Conftest/Rego, DefectDojo, golden paths |
| **uFawkesDevX** | Developer experience: Backstage catalog, Coder workspaces, Cookiecutter golden paths |
| **fawkes** | Kubernetes-native graduation target (Tekton, ArgoCD, CloudNativePG) |

---

## 3. Your First Step: The "Start Here" Lab

The Dojo's entry-point lab (built on **uFawkesAI `v2.0.0`**) walks you through one complete **intent → spec → plan → execute → verify** cycle:

1. **Generate a repo** from the uFawkesAI template (pinned to `v2.0.0`)
2. **Open the devcontainer** — all tooling pre-installed (Claude Code, OpenCode, pre-commit, evals)
3. **Write an intent** for a small change
4. **Produce a spec** with acceptance criteria
5. **Create a plan** the planner accepts
6. **Execute** and run `make validate`
7. **Verify** the eval passes against `baseline.json`

> This is **agentic engineering in miniature**: structured, verified, measurable.

---

## 4. Retrieval Check (1 minute)

Answer without looking back:

1. What is the fundamental difference between vibe coding and agentic engineering?
2. Name the six lifecycle stages in the AI-Native SDLC Playbook.
3. What did DORA's 2024 and 2025 reports both find about AI adoption and delivery stability?
4. What is the platform engineer's role in the shift to agentic engineering?

*(Suggested answers: 1 = vibe coding = ad-hoc, no verification; agentic engineering = structured workflows, guardrails, measurement. 2 = Plan, Design, Build, Test, Deploy, Maintain. 3 = Higher AI adoption was associated with lower stability in both years. 4 = Build the platform that makes AI safe/effective for the org — golden paths, policy-as-code, observability.)*

---

## 5. Key Takeaways

1. **Vibe coding skips verification** — fine for a throwaway prototype, risky for team delivery
2. **Agentic engineering changes all six stages** — each one commits an artifact the next stage can read
3. **The platform enables the shift** — golden paths, policy-as-code, observability
4. **Measure delivery, not only output** — DORA metrics show whether faster coding reaches users safely
5. **Start with the lab** — the "Start here" lab is your first calibrated step

---

## 6. Continue Learning

- **Next module**: [Module 1 — What is an Internal Delivery Platform?](../white-belt/module-01-what-is-idp.md) — the platform that makes agentic engineering possible
- **Next guide**: [DORA Primer](https://ufawkes.dev/learn/dora-primer.html) — the five metrics that measure whether agentic engineering works
- **Hands-on**: Run the [Dojo "Start here" lab](https://dojo.ufawkes.dev/lesson.html?src=white-belt/module-00-vibe-coding-to-agentic/lab-01/instructions.md)
- **Reference**: [The AI-Native SDLC Playbook](https://claude.com/blog/the-ai-native-sdlc-playbook) (Claxton, Anthropic, 2026-08-21)

---

## Module Footer

**Version**: 0.1.1 | **Last Updated**: 2026-12-25 | **Part of Dojo 0.2 release**
**Upstream citation**: Claxton, *The AI-Native SDLC Playbook*, Anthropic, 2026-08-21
**License**: CC-BY-4.0 — share and adapt with attribution
