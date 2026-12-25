# Module 2: DORA Metrics - The North Star

**Belt Level**: 🥋 White Belt
**Duration**: 60 minutes
**Prerequisites**: Module 1 completed
**DORA Capabilities**: Monitoring and Observability, Continuous Delivery

---

## 1. Learning Objectives (3 minutes)

### What You'll Learn

By the end of this module, you will be able to:

- ✅ Explain the five DORA metrics and why they predict software delivery performance
- ✅ Differentiate between Elite, High, Medium, and Low performers using data
- ✅ Calculate each DORA metric for your team
- ✅ Interpret DORA metrics dashboards and identify improvement opportunities
- ✅ Understand how Fawkes automates DORA metrics collection
- ✅ Articulate the business impact of improving these metrics

### Why It Matters

**The Research**: The DORA (DevOps Research and Assessment) program surveys people who build and run software. By its [2023 report](https://dora.dev/research/2023/dora-report/2023-dora-accelerate-state-of-devops-report.pdf) it had heard from more than 36,000 professionals. It asks one question:

> _"What separates high-performing software teams from everyone else?"_

**The Discovery**: Delivery performance goes with organizational performance. In [DORA's 2019 report](https://dora.dev/research/2019/dora-report/2019-dora-accelerate-state-of-devops-report.pdf), elite performers were **twice as likely to meet or exceed their organizational performance goals**. That measure covers profitability, productivity, market share and customer satisfaction, among others.

> **How strong is this evidence?** It comes from surveys: people rate their own teams and
> organizations. It shows what goes together across many teams. It doesn't prove that
> raising one metric will raise your profit.

> **Current model**: DORA uses five software delivery performance metrics.
> **Deployment Rework Rate** joined the model to measure unplanned deployments
> made in response to production incidents. The metrics are grouped into
> throughput (Deployment Frequency, Change Lead Time, and Failed Deployment
> Recovery Time) and instability (Change Fail Rate and Deployment Rework Rate).
> See [DORA's metrics guide](https://dora.dev/guides/dora-metrics/) for the
> current definitions.

**Your Opportunity**: Use these metrics to see whether your own changes help, by comparing the same application with itself over time.

### Success Criteria

You've mastered this module when you can:

- Explain each metric to a non-technical executive in business terms
- Look at a DORA dashboard and immediately spot problems
- Calculate metrics for your own team
- Recommend specific improvements based on metric trends
- Understand how platform engineering improves all five metrics

---

## 2. Theory & Concepts (15 minutes)

### 📺 Video: The DORA Metrics Explained (7 minutes) — _not built yet_

> **[VIDEO PLACEHOLDER]** > **See detailed script in supporting document** _(video not produced)_

### The Five DORA Metrics

DORA identifies five metrics that matter most for software delivery performance:

#### 1. 🚀 Deployment Frequency (DF)

**Definition**: How often does your organization deploy code to production?

**Why It Matters**: Deployment frequency is a proxy for **batch size**. Small, frequent deployments mean:

- Lower risk (less can go wrong)
- Faster feedback (find problems sooner)
- Faster time to market (features reach customers quickly)
- Better team morale (see your work in production)

**Performance Levels** (2023 report):

- **Elite**: Multiple deployments per day (on-demand)
- **High**: Between once per day and once per week
- **Medium**: Between once per week and once per month
- **Low**: Between once per week and once per month (the same band as Medium that year)

**Example**:

- **Low Performer**: "We deploy every 2 months during maintenance windows"
- **Elite Performer**: "We deploy 50+ times per day automatically"

**How It Is Tracked**: In this module's lab, uFawkesObs counts the deployment events you send it. On the Fawkes platform, the dashboard counts every successful Argo CD sync, in every environment, so it reads higher than production deployments alone.

---

#### 2. ⏱️ Lead Time for Changes (LT)

**Definition**: How long does it take for a commit to go from version control to running in production?

**Why It Matters**: Lead time measures **efficiency**. Short lead times mean:

- Faster feature delivery to customers
- Quicker response to market changes
- Reduced work-in-progress inventory
- Higher developer satisfaction

**Performance Levels** (2023 report):

- **Elite**: Less than one day
- **High**: Between one day and one week
- **Medium**: Between one week and one month
- **Low**: Between one week and one month (the same band as Medium that year)

**Example**:

- **Low Performer**: "I wrote this code 3 months ago. Still waiting for QA approval."
- **Elite Performer**: "I committed code 20 minutes ago. It's already in production."

**How It Is Tracked**: uFawkesObs uses the first commit time and the deploy time in each event; if the commit time is missing it falls back to the merge time and reports that separately. The Fawkes platform does not measure this yet: its panel shows how long the Tekton pipeline ran, which leaves out review and waiting.

**Important**: This is NOT "time to write code." It's "time code sits waiting" in your process.

---

#### 3. 🔧 Failed Deployment Recovery Time (FDRT)

**Definition**: How long does it take to recover when a deployment fails and needs immediate attention?

**Older name**: You will still see "time to restore service" or MTTR. DORA replaced it in 2023, because MTTR also counted outages that no change had caused.

**Why It Matters**: FDRT measures **resilience**. Fast recovery means:

- Less customer impact from incidents
- Lower stress for on-call engineers
- Better SLAs and reliability
- Confidence to move fast (you can recover quickly)

**Performance Levels** (2023 report):

- **Elite**: Less than one hour
- **High**: Less than one day
- **Medium**: Between one day and one week
- **Low**: Between one month and six months

**Example**:

- **Low Performer**: "Production is down. We need a 5-hour emergency change board meeting."
- **Elite Performer**: "Production issue detected. Automatic rollback completed in 4 minutes."

**How It Is Tracked**: uFawkesObs measures the gap from a failed deployment to the next successful one of the same service. The Fawkes platform does not measure recovery time yet: its panel shows how long outages open right now have lasted.

---

#### 4. ❌ Change Failure Rate (CFR)

**Definition**: What percentage of deployments cause failures in production?

**Why It Matters**: CFR measures **quality**. Low failure rates mean:

- Sustainable velocity (not breaking things constantly)
- Lower operational burden
- Better customer experience
- More time for feature development (less firefighting)

**Performance Levels** (2023 report):

- **Elite**: 5%
- **High**: 10%
- **Medium**: 15%
- **Low**: 64%

**Note**: You will still see "elite: 0-15%, everyone else: 16-30%". Those bands are from DORA's 2021 report.

**Example**:

- **Low Performer**: "Every Friday deployment requires weekend hotfixes."
- **Elite Performer**: "We deploy 100 times per week with 5% failure rate."

**How It Is Tracked**: uFawkesObs counts the changes whose deployment failed or was rolled back, over all changes deployed. The Fawkes platform does the same with Argo CD syncs, and shows a second rate from incidents that began soon after a sync.

**Important**: Even the elite group in 2023 had failures. If your rate reads 0% for months, check that failures are being reported.

---

#### 5. ♻️ Deployment Rework Rate (DRR)

**Definition**: What percentage of deployments are unplanned work performed in
response to a production incident?

**Why It Matters**: DRR exposes delivery capacity spent repairing production
problems. A lower rate means:

- More deployment capacity goes toward planned customer value
- Incidents create less follow-up work
- Teams can distinguish planned delivery from recovery work

**Example**: A team makes 50 deployments in a month. Five are unplanned fixes
for production incidents, so its Deployment Rework Rate is 10%.

**How It Is Tracked**: uFawkesObs matches the rework events it receives to
deployments, over all deployments. The Fawkes platform shows a stand-in, extra syncs per app, which is not the same thing.

---

### The Performance Spectrum

The bands below are from [DORA's 2023 report](https://dora.dev/research/2023/dora-report/2023-dora-accelerate-state-of-devops-report.pdf)
(page 12), which grouped teams as elite, high, medium and low. They are here so you
recognize them, not as targets. The bands are recalculated from each year's answers, so
they move. [DORA's 2025 report](https://services.google.com/fh/files/misc/2025_state_of_ai_assisted_software_development.pdf)
replaced them with seven team archetypes and says the goal is continuous learning and
improvement. The lab's dashboard has its own cut-offs, so its tier labels can differ.
Track Deployment Rework Rate alongside them and aim for a downward trend.

| Performance (2023) | Deployment frequency | Lead time | Recovery time | Change failure rate | Share of respondents |
| ------------------ | -------------------- | --------- | ------------- | ------------------- | -------------------- |
| **Elite** | On demand | < 1 day | < 1 hour | 5% | 18% |
| **High** | 1/day - 1/week | 1 day - 1 week | < 1 day | 10% | 31% |
| **Medium** | 1/week - 1/month | 1 week - 1 month | 1 day - 1 week | 15% | 33% |
| **Low** | 1/week - 1/month | 1 week - 1 month | 1 month - 6 months | 64% | 17% |

**Key Insight**: The gap between the groups is large, and its size depends on the year. In [DORA's 2021 report](https://dora.dev/research/2021/dora-report/2021-dora-accelerate-state-of-devops-report.pdf) (page 12), elite teams deployed 973 times more often than low performers, with a 6,570 times faster lead time and a change failure rate three times better. When you quote a figure like these, name the report year.

---

### Why These Five Metrics?

#### They Balance Speed and Stability

**Speed Metrics**:

- Deployment Frequency
- Lead Time for Changes

**Stability Metrics**:

- Failed Deployment Recovery Time
- Change Failure Rate
- Deployment Rework Rate

You can't optimize for speed alone (you'll break everything) or stability alone (you'll move too slowly). High-performing teams improve throughput and stability together.

#### They Go With Business Results

DORA finds that delivery performance goes with organizational results:

- **2014**: high performers were twice as likely to exceed their profitability, market share and productivity goals ([2014 report](https://dora.dev/research/2014/))
- **2019**: elite performers were twice as likely to meet or exceed their organizational performance goals ([2019 report, page 54](https://dora.dev/research/2019/dora-report/2019-dora-accelerate-state-of-devops-report.pdf))

#### They Focus on Outcomes, Not Activities

Bad metrics: Lines of code written, hours worked, tickets closed
Good metrics (DORA): How fast you deliver value and how reliably

---

### The Business Case for DORA Metrics

#### Scenario: Legacy Bank vs. Digital Startup

This is an invented example. The companies and every number in it are made up, to show how the metrics read side by side.

**Legacy Bank** (Low Performer):

- Deploys every 3 months
- Lead time: 4 months from idea to production
- Recovery time: 3 days (requires emergency change approval)
- CFR: 25% (1 in 4 releases has issues)

**Impact**:

- New credit card feature takes 1 year to launch (competitors launch in 6 weeks)
- When mobile app crashes, customers can't access accounts for 3 days
- Developer turnover: 35% annually (frustration with slow process)

**Digital Startup** (Elite Performer):

- Deploys 20x per day
- Lead time: 2 hours from commit to production
- Recovery time: 15 minutes (automated rollback)
- CFR: 8% (rigorous testing catches issues)

**Impact**:

- New feature ideas tested with customers within days
- Production incidents resolved in minutes, not days
- Developer retention: 95% (engineers love working there)

**Question to ask**: Which of these differences could you check with your own delivery data, and which would need other evidence?

---

### How Platform Engineering Improves DORA Metrics

A well-designed platform (like Fawkes) directly improves all five metrics:

#### Deployment Frequency ↑

- **Automation**: CI/CD pipelines remove manual deployment steps
- **Self-Service**: Teams deploy when ready, no waiting for tickets
- **Reduced Fear**: Good testing and rollback make deployments safe

#### Lead Time ↓

- **Automated Testing**: No waiting for manual QA
- **Fast Pipelines**: Optimized builds complete in minutes
- **Simplified Process**: Golden paths remove decision paralysis

#### Failed Deployment Recovery Time ↓

- **Observability**: Know immediately when things break
- **Quick Rollback**: Automated rollback via GitOps
- **Runbooks**: Standardized incident response

#### Change Failure Rate ↓

- **Quality Gates**: Automated security scanning, testing
- **Consistent Patterns**: Golden paths reduce errors
- **Progressive Delivery**: Canary deployments catch issues early

#### Deployment Rework Rate ↓

- **Incident Correlation**: Connect repair deployments to the incidents that caused them
- **Root-Cause Learning**: Feed recurring failure patterns back into platform guardrails
- **Planned Recovery**: Standardize rollback and remediation paths so fixes require less rework

**The Platform Advantage**: Manual processes hit scaling limits. Platforms enable teams to improve metrics continuously.

---

### Common Misconceptions

#### ❌ "We can't measure that in our organization"

**Reality**: If you deploy software, you can measure these metrics. Start simple with manual tracking if needed.

#### ❌ "Our industry is different; this doesn't apply"

**Reality**: DORA's respondents come from organizations of every size and many different industries. Your context still matters, so compare an application with its own past, not with a different kind of application.

#### ❌ "We need to slow down to improve quality"

**Reality**: In the 2023 table above, the teams that deployed most often also had the lowest change failure rate. Speed and stability can improve together.

#### ❌ "Our legacy systems prevent us from improving"

**Reality**: Legacy systems are a constraint, but you can still measure them and improve on last quarter.

#### ❌ "Leadership only cares about features, not metrics"

**Reality**: DORA links delivery performance with goals leaders do care about, like profitability, market share and customer satisfaction.

#### ❌ "100% success rate is the goal"

**Reality**: The elite group in DORA's 2023 report still had a 5% change failure rate. Aim to catch failures early and recover fast.

---

### How Fawkes Is Meant to Automate DORA Metrics

This is the design. Today the Fawkes platform measures parts of it and shows stand-ins for the rest, as each metric's "How It Is Tracked" says:

```
Developer commits code
    ↓
    (Lead Time measurement starts at the commit)
Git webhook triggers CI pipeline
    ↓
CI builds, tests, packages
    ↓
Artifact pushed to Harbor registry
    ↓
ArgoCD detects new image version
    ↓
ArgoCD syncs to Kubernetes (Deployment event recorded)
    ↓ (Lead Time measurement ends)
Prometheus records metrics
    ↓
Grafana dashboard updates in real-time
    ↓
Alertmanager detects any incidents
    ↓ (Recovery time measurement if incident occurs)
```

**Data Sources**:

- **Git**: Commit timestamps (lead time start)
- **CI** (Tekton on Fawkes, Woodpecker on uFawkesPipe): Build results (quality signals)
- **ArgoCD**: Deployment events (DF, lead time end, CFR)
- **Prometheus/Alertmanager**: Incident detection and resolution (recovery time)

**Check before you trust a number**: ask what event starts the clock, what stops it, and which environments count.

---

## 3. Demonstration (10 minutes)

### 📺 Video: Navigating Fawkes DORA Dashboards (10 minutes) — _not built yet_

> **[VIDEO PLACEHOLDER]** > **See detailed script in supporting document** _(video not produced)_

### Key Takeaways from Demo

1. **Real-Time Updates**: Metrics update with every deployment
2. **Multiple Views**: Team-level, service-level, and organization-level dashboards
3. **Drill-Down Capability**: Click any metric to see underlying data
4. **Trend Analysis**: Compare current period to previous periods
5. **Actionable Insights**: Dashboard highlights improvement opportunities

---

## 4. Hands-On Lab (20 minutes)

> **Update (2026)**: This section previously described a simulated,
> LMS-provisioned lab ("click Start Lab", auto-graded submissions,
> fictional Team Alpha/Bravo/Charlie sample data). That environment was
> never built. It has been replaced with a real lab that runs against
> [uFawkesObs](https://github.com/paruff/uFawkesObs)'s actual,
> self-contained DORA pipeline — you send real events over HTTP and watch
> real dashboard panels respond.

➡️ **[Lab 01: See DORA Metrics Live in Grafana](../../white-belt/module-02-dora-metrics/lab-01/instructions.md)**

In this lab you will:

- Start uFawkesObs's Docker Compose stack (`make up-dora` — no Kubernetes
  required)
- Tour the already-built `DORA Overview` and `DORA Metrics` Grafana
  dashboards as a worked example
- Send a real deployment event via `curl` and watch Deployment Frequency
  move within about a minute
- Send a failed deployment and watch Change Failure Rate respond
- Answer retrieval-practice questions to check your own understanding

**Time Estimate**: 25 minutes
**Difficulty**: Beginner
**Validation**: `bash lab-01/validate.sh` (script-checked, not manually graded)

➡️ **[Lab 02: Emit a Delivery Event and See It in Grafana](../../white-belt/module-02-dora-metrics/lab-02/instructions.md)**

Do this one next, on the same stack: send an event with the script a pipeline
uses, then find it in the DORA metrics and in the logs (20 minutes).

---

## 5. Knowledge Check (5 minutes)

### Quiz: DORA Metrics Mastery

**Instructions**: Answer all 10 questions. You need 8/10 (80%) to pass. Unlimited attempts allowed.

#### Question 1

**Which metric measures "how often" you deploy to production?**

- [x] A) Deployment Frequency
- [ ] B) Lead Time for Changes
- [ ] C) Failed Deployment Recovery Time
- [ ] D) Change Failure Rate

**Explanation**: **Deployment Frequency** measures how often deployments occur.

---

#### Question 2

**In DORA's 2023 report, an elite performer's Lead Time for Changes was:**

- [ ] A) Between one week and one month
- [ ] B) Between one day and one week
- [x] C) Less than one day
- [ ] D) More than one month

**Explanation**: The 2023 elite group took **less than one day** from commit to production. The 2021 report put it at less than one hour, which is why the year matters.

---

#### Question 3

**What does Failed Deployment Recovery Time measure?**

- [ ] A) How long a deployment takes to run
- [ ] B) How long any outage lasts, whatever caused it
- [x] C) How long it takes to recover from a deployment that failed
- [ ] D) How long a rollback script takes

**Explanation**: It counts failures caused by a deployment. DORA used it to replace time to restore (MTTR), which mixed in other outages.

---

#### Question 4

**In DORA's 2023 report, the elite group's Change Failure Rate was:**

- [x] A) 5%
- [ ] B) 10%
- [ ] C) 15%
- [ ] D) 64%

**Explanation**: The groups were at **5%** (elite), 10% (high), 15% (medium) and 64% (low).

---

#### Question 5

**What does Deployment Rework Rate measure?**

- [ ] A) Deployments that fail before reaching production
- [x] B) Unplanned deployments made in response to production incidents
- [ ] C) Code changes requested during review
- [ ] D) Time spent refactoring planned features

**Explanation**: Deployment Rework Rate is the percentage of deployments that
are unplanned responses to production incidents.

---

#### Question 6

**Your team deploys twice a week. Which group in DORA's 2023 report deployed that often?**

- [ ] A) Elite
- [x] B) High
- [ ] C) Medium
- [ ] D) Low

**Explanation**: Twice a week is in the **High** band (between once per day and once per week). It says how often you deploy, not how well: compare all five metrics, over time.

---

#### Question 7

**Lead Time for Changes measures:**

- [ ] A) Time spent writing code
- [x] B) Time from commit to production
- [ ] C) Time in code review
- [ ] D) Time spent in planning

**Explanation**: Lead time is **commit to production**—how long code waits in your process.

---

#### Question 8

**Why do DORA metrics matter to business leaders?**

- [ ] A) They're required for compliance
- [x] B) Good delivery performance goes with meeting goals like profitability, market share and customer satisfaction
- [ ] C) They make engineers look good
- [ ] D) They're easy to game

**Explanation**: In DORA's 2019 report, elite performers were **twice as likely to meet or exceed their organizational performance goals**. It is a link found in survey answers, not a guarantee.

---

#### Question 9

**A team has 20 deployments and 5 failures in a month. What's their CFR?**

- [ ] A) 5%
- [ ] B) 15%
- [x] C) 25%
- [ ] D) 50%

**Explanation**: CFR = (5 failures / 20 deploys) × 100 = **25%**

---

#### Question 10

**How does a platform like Fawkes improve DORA metrics?**

- [ ] A) By forcing teams to deploy more frequently
- [ ] B) By hiding failure metrics
- [x] C) By automating pipelines, testing, and providing fast feedback
- [ ] D) By reducing the number of engineers needed

**Explanation**: Platforms improve metrics through **automation, quality gates, and fast feedback loops**—making the right things easy.

---

### Quiz Results

**Score: X / 10**

- ✅ **Passed** (8+): Excellent! You understand DORA metrics deeply.
- ❌ **Not Yet** (<8): Review the content and try again.

---

## 6. Reflection & Next Steps (5 minutes)

### What You Learned

Congratulations! 🎉 You've completed Module 2. Let's recap:

✅ **You now understand**:

- The five DORA metrics and what they measure
- What the research links these metrics to, and how strong that evidence is
- How to calculate and interpret DORA metrics
- The difference between Elite and Low performers
- How Fawkes automates metrics collection

✅ **You can now**:

- Analyze DORA dashboards and spot issues
- Make data-driven recommendations for improvement
- Explain metrics to business stakeholders
- Use metrics to prioritize platform improvements

### How This Connects to Your Work

**For Developers**:

- You can read DORA's performance bands and know which year they come from
- You can advocate for improvements using data
- You know how to track your team's progress

**For Platform Engineers**:

- You can measure platform impact objectively
- You know which improvements matter most
- You can demonstrate ROI to leadership

**For Leaders**:

- You have a data-driven framework for investment decisions
- You can benchmark against industry standards
- You can track improvement over time

### Real-World Application Exercise

**This Week, Try This**:

1. **Measure Your Current State**

   - Track deployments for one week
   - Calculate your team's current DORA metrics
   - Be honest—no judgment, just data

2. **Identify One Improvement**

   - Pick the metric with the most room for improvement
   - Brainstorm 3 concrete actions to improve it
   - Estimate impact and effort

3. **Share Your Findings**
   - Present current state to your team (5 min standup)
   - Discuss: "What's our biggest bottleneck?"
   - Agree on one improvement to try

### Reflection Questions

Take 2 minutes to think about:

1. **Which metric surprised you most?**

   - Did your team's performance match your intuition?

2. **What's your team's biggest opportunity?**

   - Which metric, if improved, would have the most impact?

3. **What's blocking improvement?**

   - Technical debt? Process issues? Cultural resistance?

4. **Who needs to know this?**
   - Which leader should see your team's DORA metrics?

### Additional Resources

**📚 Further Reading**:

- [DORA State of DevOps Report](https://dora.dev/research) - Annual research findings
- [Accelerate Book](https://itrevolution.com/accelerate-book/) - The foundational research
- [DORA Quick Check](https://dora.dev/quickcheck/) - Assess your team in 5 minutes
- [Google Cloud DORA Resources](https://cloud.google.com/blog/products/devops-sre/the-2023-accelerate-state-of-devops-report-is-here) - Implementation guides

**🛠️ Tools**:

- [Four Keys Project](https://github.com/dora-team/fourkeys) - Open source DORA metrics tool (historical name: it predates the fifth metric)
- [Sleuth](https://www.sleuth.io/) - Commercial DORA tracking (Fawkes alternative)
- [LinearB](https://linearb.io/) - Engineering intelligence platform

**💬 Community**:

- Share your team's metrics (anonymously!) in [Show and tell](https://github.com/paruff/uFawkesDojo/discussions/categories/show-and-tell)
- Join the DORA community discussions
- Help others interpret their data

### Preview: Module 3

**Next Up: GitOps Principles**

In Module 3, you'll learn:

- What GitOps is and why it's transforming deployments
- Declarative infrastructure and desired state
- How ArgoCD implements GitOps
- Pull-based vs. push-based deployments
- Making your first GitOps change

**Time**: 60 minutes
**Hands-On**: Make a GitOps deployment using ArgoCD

**Get Ready**: Think about how your team currently deploys applications. Who has access? How is it documented? What could go wrong?

---

## Module Completion

### ✅ You've Completed Module 2

**Next Steps**:

1. ✅ Mark this module complete in your Backstage profile
2. 📊 View your progress on the Dojo dashboard
3. 💬 Share your DORA metrics insights in [Show and tell](https://github.com/paruff/uFawkesDojo/discussions/categories/show-and-tell)
4. ➡️ **Continue to Module 3** when ready

**Time Investment**: 60 minutes
**Skills Gained**: DORA metrics analysis, performance benchmarking
**Progress**: 2 of 4 modules toward White Belt (50% complete)

---

**Questions or Issues?**

- 💬 Ask in [GitHub Discussions](https://github.com/paruff/uFawkesDojo/discussions) ([Q&A](https://github.com/paruff/uFawkesDojo/discussions/categories/q-a))
- 📧 Email: dojo@ufawkes.dev
- 🐛 Report bugs: [GitHub Issues](https://github.com/paruff/fawkes/issues)

**Feedback?**

- Rate this module (takes 30 seconds)
- What worked well? What could be better?
- Help us improve the learning experience!

---

**Module Author**: Fawkes Learning Team
**Last Updated**: December 2026 — each research figure checked against the DORA
report it comes from
**Version**: 1.2
**Based On**: DORA State of DevOps 2023 Report; five-metric update per
[dora.dev](https://dora.dev/guides/dora-metrics-four-keys/) (2025)
