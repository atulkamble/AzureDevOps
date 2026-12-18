# Chapter 02 — DevOps Foundations

**Duration:** 2 hours (120 minutes) · **Outcome:** Understand DevOps principles, lifecycle, CI/CD, DORA, maturity, platform engineering and AZ-400.

[← Chapter 01](01-environment-setup.md) · [Back to syllabus](../README.md) · [Chapter 03 →](03-azure-devops-platform.md)

## 1. Session agenda

| No. | Topic | Minutes |
|---:|---|---:|
| 1 | DevOps Principles and Culture | 15 |
| 2 | DevOps Lifecycle and Value Stream | 15 |
| 3 | CI/CD Concepts and Demo | 25 |
| 4 | DORA Metrics | 15 |
| 5 | DevOps Maturity Levels | 10 |
| 6 | Platform Engineering | 10 |
| 7 | DevOps Toolchain | 15 |
| 8 | AZ-400 Exam Overview | 10 |
| 9 | Revision | 5 |
| | **Total** | **120** |

## 2. DevOps principles and culture (15 min)

**Definition:** DevOps is a collection of culture, practices and tools that helps development and operations collaborate to release reliable software continuously.

| Traditional IT | DevOps |
|---|---|
| Isolated teams | Shared accountability |
| Manual handoffs | Automated workflows |
| Large releases | Frequent, smaller changes |
| Reactive incidents | Continuous observation and feedback |
| Manual infrastructure | Infrastructure as Code |
| Testing late | Continuous testing |

**CAMS:** Culture, Automation, Measurement, Sharing. **CALMS:** Culture, Automation, Lean, Measurement, Sharing.

| CALMS principle | Explanation | Example |
|---|---|---|
| Culture | Cooperation and shared ownership | Cross-functional delivery team |
| Automation | Remove repeatable manual work | Pipeline |
| Lean | Reduce waiting and waste | Smaller code changes |
| Measurement | Track outcomes | DORA metrics |
| Sharing | Spread lessons and knowledge | Runbooks, demos, retrospectives |

```mermaid
flowchart LR
    subgraph Traditional["Traditional handoffs"]
        D1["Development"] --> T1["Testing"] --> O1["Operations"]
    end
    subgraph Collaborative["DevOps collaboration"]
        D2["Development + Testing + Operations"] --> A["Shared CI/CD, observability and feedback"]
    end
```

**Remember:** Agile emphasizes iterative delivery; DevOps expands collaboration across the complete delivery lifecycle.

## 3. DevOps lifecycle and value stream (15 min)

**Value stream:** The path from identifying a business need to delivering measurable customer value.

**Value Stream Mapping:** Visualization of activities, waiting and handoffs to find bottlenecks.

```mermaid
flowchart TD
    A["Customer Requirement"] --> B["Azure Boards: Plan"]
    B --> C["Azure Repos: Code"]
    C --> D["Azure Pipelines: Build and Test"]
    D --> E["Release and Deploy"]
    E --> F["Operate and Monitor"]
    F -.->|"Feedback"| B
```

| Activity | Processing | Waiting |
|---|---:|---:|
| Planning | 30 min | 60 min |
| Development | 120 min | 30 min |
| Code review | 20 min | 120 min |
| Build/test | 15 min | 30 min |
| Deployment | 10 min | 60 min |
| **Total** | **195 min** | **300 min** |

Total lead time = **495 min**. Flow efficiency = `195 / 495 × 100 = 39.4%`.

**Discussion:** Code review has 120 minutes of waiting; suggest shared reviewer rotation and smaller PRs.

## 4. CI/CD principles (25 min including demo)

**Continuous Integration (CI):** Frequent code integration combined with automated build/test.

**Continuous Delivery:** Keep changes tested and deployable, generally allowing an approval before production.

**Continuous Deployment:** Automatically deploy every change meeting the delivery checks, without a manual production approval.

| Question | CI | Continuous Delivery | Continuous Deployment |
|---|---|---|---|
| Automated build and tests? | Yes | Yes | Yes |
| Release-ready artifact? | Often | Yes | Yes |
| Manual approval possible? | Outside CI | Yes | Not for production deployment |
| Automatically deploy to production? | No requirement | Optional/manual gate allowed | Yes |

```mermaid
flowchart LR
    G["Git push"] --> B["Build"] --> T{"Unit tests passed?"}
    T -->|No| F["Fail and notify"]
    T -->|Yes| A["Package artifact"]
    A --> S["Stage environment"]
    S --> P{"Production approval?"}
    P -->|Approved| PR["Production"]
```

### Lab 08 — Simulate a CI pipeline locally

The working files for this lab live in [`../labs/`](../labs/).

**Step 1: Install Python and clone this repository**

```bash
sudo apt update
sudo apt install -y python3 git
git clone https://github.com/atulkamble/AzureDevOps.git
cd AzureDevOps/labs
```

**Step 2: Examine `app.py`**

```python
def add(a, b):
    return a + b

if __name__ == "__main__":
    print("Welcome to Azure DevOps")
    print(add(10, 20))
```

**Step 3: Examine `test_app.py`**

```python
import unittest
from app import add

class TestApplication(unittest.TestCase):
    def test_add(self):
        self.assertEqual(add(10, 20), 30)

if __name__ == "__main__":
    unittest.main()
```

**Step 4: Run the build pipeline**

```bash
chmod +x build.sh
./build.sh
ls -lh artifacts/
```

The `build.sh` script is intentionally simple:

```bash
#!/usr/bin/env bash
set -euo pipefail

python3 -m py_compile app.py
python3 -m unittest -v
mkdir -p artifacts
tar -czf artifacts/app.tar.gz app.py
echo "Build successful"
```

**Expected:** Syntax check and unit tests pass; `artifacts/app.tar.gz` is created.

**Step 5: Demonstrate an automated test failure**

Temporarily change the assertion to `self.assertEqual(add(10, 20), 50)`; rerun `./build.sh`. The build stops before packaging. An artifact from the prior run may remain, so inspect timestamps rather than assuming any artifact is new. Restore `30`, then rerun.

**CI message:** Automatically detect bad changes before they are promoted to release.

## 5. DORA software delivery metrics (15 min)

**DORA:** DevOps Research and Assessment. Metrics help teams understand delivery throughput and instability.

| Metric | What it measures | Improvement direction |
|---|---|---|
| Deployment Frequency | How often production is deployed | Higher, sustainably |
| Change Lead Time | Time from code commit to production | Lower |
| Change Fail Rate | Percentage of deployments requiring remediation | Lower |
| Failed Deployment Recovery Time | Time taken to recover from failed deployments | Lower |
| Deployment Rework Rate | Proportion of deployments with unplanned rework | Lower |

The classic four-key-metrics model commonly mentioned **MTTR / Mean Time to Restore**; newer reporting uses a more precise failed-deployment recovery measure and includes deployment rework. Define your measurement window consistently.

**Teaching example:** 40 production deployments over 20 working days, 4 failed deployments, 120 minutes total recovery, 2 unplanned rework deployments.

| Calculation | Formula | Result |
|---|---|---|
| Deployment frequency | 40 ÷ 20 | 2 deployments/day |
| Change fail rate | 4 ÷ 40 × 100 | 10% |
| Mean recovery per failure | 120 ÷ 4 | 30 min |
| Deployment rework rate | 2 ÷ 40 × 100 | 5% |

**Change lead time:** Collect timestamps for each change's commit and production deployment; average or use percentile. Do **not** confuse it with time from creating a ticket to first commit.

### Illustrative trend

| Month | Deployments/month | Change fail rate |
|---|---:|---:|
| Jan | 4 | 35% |
| Feb | 8 | 28% |
| Mar | 15 | 22% |
| Apr | 24 | 18% |
| May | 32 | 12% |
| Jun | 40 | 10% |

These are example training values rather than real benchmark data.

## 6. DevOps maturity (10 min)

**Definition:** The sophistication and consistency of an organization's software delivery practices. The five levels below are **illustrative teaching categories**, not an official DORA maturity scale.

| Level | Name | Characteristics |
|---:|---|---|
| 1 | Initial | Ad hoc, manual work |
| 2 | Managed | Git and basic scripting |
| 3 | Defined | Standardized CI/CD |
| 4 | Measured | Monitoring, security checks and performance metrics |
| 5 | Optimized | Continuous improvement and self-service platforms |

**Exercise:** Classify a company deploying manually over SSH, and identify its next two improvements (e.g. Git review and CI).

## 7. Platform engineering overview (10 min)

**Platform engineering:** Creating a secure, repeatable internal platform that gives developers self-service access to approved development and delivery tools.

| Term | Definition |
|---|---|
| Internal Developer Platform (IDP) | Self-service developer capabilities |
| Golden Path | Supported, standardized workflow/template |
| IaC | Infrastructure described as versioned code |
| GitOps | Git as desired-state source with reconciliation |
| DevSecOps | Security integrated into DevOps lifecycle |
| SRE | Engineering discipline supporting service reliability |

```mermaid
flowchart TD
    DA["Developer A"] --> IDP["Internal Developer Platform"]
    DB["Developer B"] --> IDP
    IDP --> P["Golden-path templates"]
    P --> CI["CI/CD automation"]
    P --> IAC["Terraform / Bicep"]
    P --> SEC["Security policies"]
    CI --> AZ["Azure: AKS / App Service / VM"]
    IAC --> AZ
    SEC --> AZ
```

| Focus | DevOps | Platform Engineering | SRE |
|---|---|---|---|
| Main objective | Faster, reliable delivery | Developer experience and self-service | Reliable systems |
| Typical practices | CI/CD, feedback, shared ownership | Platform APIs, paved roads | SLOs, error budgets, incidents |

## 8. DevOps toolchain (15 min)

| Lifecycle | Azure tooling | Common alternatives |
|---|---|---|
| Plan | Azure Boards | Jira |
| Code | Azure Repos | GitHub, GitLab |
| Build/release | Azure Pipelines | Jenkins, GitHub Actions |
| Test | Azure Test Plans | Selenium, pytest |
| Quality | SonarQube integration | ESLint |
| Artifacts | Azure Artifacts | Nexus, JFrog |
| Containers | Azure Container Registry | Docker Hub |
| Runtime | Azure Kubernetes Service | Kubernetes |
| IaC | Bicep, ARM | Terraform |
| Configuration | Azure Machine Configuration | Ansible |
| Secrets | Azure Key Vault | HashiCorp Vault |
| Monitor | Azure Monitor | Prometheus, Grafana |

```mermaid
flowchart TD
    A["Boards: work item"] --> B["Repos: source code"]
    B --> C["Pipelines: build / unit test"]
    C --> Q["SonarQube: code quality"]
    Q --> D["Azure Container Registry: image"]
    D --> E["AKS: application deployment"]
    E --> F["Azure Monitor: metrics / logs"]
    F -.-> A
```

**Reminder:** ACR/AKS deployment here is an architecture example, not a lab provisioned in the six-hour course.

## 9. AZ-400 exam overview (10 min)

**Exam:** Designing and Implementing Microsoft DevOps Solutions (AZ-400). The DevOps Engineer Expert certification also requires a qualifying certification under Microsoft's current rules.

| Study domain | Key areas |
|---|---|
| Processes and communication | Planning, collaboration, measurement |
| Source control | Git, branching, pull requests |
| Build/release pipelines | YAML, agents, artifacts, deployment |
| Security and compliance | Permissions, secrets, validation, approvals |
| Instrumentation | Monitoring, reliability, incident response |

```mermaid
flowchart TD
    A["Qualifying Azure Administrator or Developer certification"] --> C["DevOps Engineer Expert"]
    B["Pass AZ-400"] --> C
```

Use the [current AZ-400 study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-400) for official skills measured, weights, and certification prerequisites.

## 10. Review (5 min) — points to remember

1. DevOps means collaboration and shared responsibility, not only Jenkins or pipelines.
2. CI integrates and validates changes frequently.
3. Continuous Delivery allows manual approval; Continuous Deployment normally has no manual production gate.
4. A build artifact is an immutable output of a successful build process.
5. DORA metrics measure throughput and instability, not team productivity alone.
6. Smaller changes reduce review and deployment risk.
7. Platform engineering provides developer self-service and secure standards.
8. DevSecOps shifts security into all stages of software delivery.

### Chapter 02 checklist

- [ ] CAMS / CALMS explained
- [ ] Value stream bottleneck identified
- [ ] CI vs Continuous Delivery vs Continuous Deployment explained
- [ ] Python application and unit tests run
- [ ] Build script packaged an artifact
- [ ] Failing test stopped pipeline
- [ ] DORA example calculated
- [ ] Five maturity levels discussed
- [ ] Platform engineering and toolchain diagram explained
- [ ] AZ-400 certification path reviewed

**Further reading:** [DORA](https://dora.dev/) · [Microsoft Learn AZ-400](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-400).
