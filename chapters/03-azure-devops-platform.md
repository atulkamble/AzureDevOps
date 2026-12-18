# Chapter 03 — Azure DevOps Platform

**Duration:** 2 hours (120 minutes) · **Outcome:** Create an organization/project, understand Boards/Repos/Pipelines, configure a service connection and run a basic YAML build.

[← Chapter 02](02-devops-foundations.md) · [Back to syllabus](../README.md)

## 1. Session agenda

| No. | Topic | Minutes |
|---:|---|---:|
| 1 | Azure DevOps Services Overview | 15 |
| 2 | Organization & Project Setup | 20 |
| 3 | Azure DevOps vs GitHub | 10 |
| 4 | Azure DevOps Navigation | 10 |
| 5 | Access Levels and Licensing | 10 |
| 6 | Service Connections | 20 |
| 7 | Integration and First YAML Pipeline | 25 |
| 8 | Best Practices and Revision | 10 |
| | **Total** | **120** |

## 2. Overview (15 min)

**Azure DevOps Services:** A Microsoft-managed platform for planning, version control, CI/CD, testing and package management. **Azure DevOps Server:** Customer-hosted edition.

| Azure DevOps Service | Purpose | Examples |
|---|---|---|
| Boards | Agile planning | Epics, stories, tasks, sprints |
| Repos | Version control | Git repos, PRs, branches |
| Pipelines | CI/CD | YAML, agents, jobs, releases |
| Test Plans | Test case management | Manual/exploratory testing |
| Artifacts | Package feeds | npm, NuGet, Maven, Python, Universal |

```mermaid
flowchart TD
    A["Azure DevOps Organization"] --> P["Project: azure-devops-project"]
    P --> B["Azure Boards"]
    P --> R["Azure Repos"]
    P --> I["Azure Pipelines"]
    P --> T["Azure Test Plans"]
    P --> F["Azure Artifacts"]
    I --> Z["Azure Cloud / External Systems"]
```

| Term | Definition |
|---|---|
| Organization | Top-level container for Azure DevOps Services |
| Project | Teams and project resources |
| Team | Collaborating users |
| Agent | Computer executing pipeline job |
| Agent pool | Shared collection of pipeline agents |
| Artifact | File/package produced by build |
| Environment | Deployment target and controls |
| Service connection | Authenticated access to external systems |

## 3. Lab 09 — Create organization and project (20 min)

**Create organization:**

1. Visit [https://dev.azure.com/](https://dev.azure.com/) and sign in with your Microsoft account.
2. Select **New organization** when offered.
3. Enter a unique organization name such as `devops-training-ORG` and choose an available region.
4. Confirm the address `https://dev.azure.com/devops-training-ORG`.

**Create project:** New project → enter these values → Create:

| Parameter | Value |
|---|---|
| Project | `azure-devops-project` |
| Description | Azure DevOps hands-on training |
| Visibility | Private |
| Source control | Git |
| Work-item process | Agile |

**Processes at a glance:**

| Process | Primary backlog item |
|---|---|
| Basic | Issue |
| Agile | User Story |
| Scrum | Product Backlog Item |
| CMMI | Requirement |

**Create first work item:** Boards → Work Items → New Work Item → User Story → Title `Create sample web application` → description `Develop and deploy a sample application` → Save.

```mermaid
flowchart TD
    E["Epic: Student Management System"] --> F["Feature: Student Registration"]
    F --> U["User Story: Register a student"]
    U --> T["Task: Build registration form"]
```

**Instructor checkpoint:** Project and user story visible.

## 4. Azure DevOps vs GitHub (10 min)

| Feature | Azure DevOps | GitHub |
|---|---|---|
| Planning | Azure Boards | GitHub Projects |
| Git repository | Azure Repos | GitHub Repositories |
| CI/CD | Azure Pipelines | GitHub Actions |
| Execution worker | Agent | Runner |
| Packages | Azure Artifacts | GitHub Packages |
| Test management | Azure Test Plans | Third-party integrations |
| Azure deployments | Azure service connections | Azure login and actions |

**Important:** Azure Pipelines can work with GitHub repositories; teams do not have to migrate Git history to use Azure Pipelines.

```mermaid
flowchart TD
    G["GitHub repo or Azure Repos"] --> P["Azure Pipelines"]
    P --> B["Build and test"]
    B --> A["Publish artifact"]
    A --> AZ["Deploy to Azure (later module)"]
```

## 5. Azure DevOps navigation (10 min)

| Left menu | Key navigation |
|---|---|
| Overview | Summary, Dashboards, Wiki |
| Boards | Work Items, Boards, Backlogs, Sprints, Queries |
| Repos | Files, Commits, Branches, Pull Requests |
| Pipelines | Pipelines, Environments, Library, Releases |
| Test Plans | Test Plans, Runs |
| Artifacts | Feeds |
| Project Settings | Teams, repositories, permissions, service connections, agent pools |
| Organization Settings | Users, billing, projects, policies |

**Live practice:** Locate the repository, find the work item you created, inspect the project Settings and return to Pipelines.

## 6. Access and licensing (10 min)

**Access level** controls what features a user can use; **security permission** controls what that user can do with a particular resource.

| Access level | Typical use |
|---|---|
| Stakeholder | Limited planning/work-item collaboration |
| Basic | Standard team and development features |
| Basic + Test Plans | Advanced manual test management |
| Visual Studio subscriber | Entitlement determined by subscription |

| Group | Purpose |
|---|---|
| Project Collection Administrators | Broad organization-level administration |
| Project Administrators | Project administration |
| Contributors | Work on code and project resources |
| Readers | Read-only project access |
| Build Administrators | Build/pipeline management |

**Common licensing examples (verify before purchase):** Stakeholder access is generally free; first five Basic users are generally included; additional Basic users have commonly been priced near USD 6/user/month, and Basic + Test Plans near USD 52/user/month. Hosted parallel job entitlements and artifact storage have separate terms. Prices, grants and eligibility can change: [official Azure DevOps pricing](https://azure.microsoft.com/pricing/details/devops/azure-devops-services/).

**Lab 11 — Add user:** Organization Settings → Users → Add users → student email → Basic access → `azure-devops-project` → Contributors → Add. Requires appropriate admin rights.

## 7. Service connections (20 min)

**Definition:** A service connection stores connection metadata and identity configuration that allow Azure Pipelines jobs to authenticate to external services.

| Connection type | Purpose |
|---|---|
| Azure Resource Manager | Azure resource operations |
| Docker Registry | Container registry |
| GitHub | GitHub repo/integration |
| Kubernetes | Kubernetes API |
| SSH | Remote host |
| Generic | Other endpoints |

**Authentication options:** Workload identity federation (preferred when supported), service principal secret, managed identity (appropriate agent setup), and service-specific tokens.

```mermaid
sequenceDiagram
    participant P as Azure Pipeline
    participant SC as Azure Service Connection
    participant ID as Microsoft Entra ID
    participant ARM as Azure Resource Manager
    P->>SC: Request Azure auth
    SC->>ID: Federated workload token
    ID-->>P: Access token
    P->>ARM: API call with access token
    ARM-->>P: RBAC-authorized result
```

### Lab 12 — Configure an Azure Resource Manager service connection

1. Open Azure DevOps **Project Settings → Service Connections → New service connection**.
2. Choose **Azure Resource Manager**.
3. Select an automatic app registration option using **workload identity federation**, where offered and permitted.
4. Configure:

| Field | Value |
|---|---|
| Connection name | `azure-service-connection` |
| Scope | Subscription or restricted resource group |
| Subscription | The active lab subscription |
| Resource group | `devops-rg` |
| Identity | Automatically created app registration, where supported |
| Authentication | Workload identity federation |

5. **Do not** select “Grant access permission to all pipelines”.
6. Save/verify. You may need Entra app registration or Azure role-assignment privileges.
7. Check Azure Portal → Resource Group → Access control (IAM) and verify the identity receives only the role required. **Reader** is sufficient for the read-only verification in this chapter; deployment requires separate privileges.
8. If Azure DevOps requests pipeline authorization, authorize the **specific training pipeline**.

**Remember:** A service connection alone does not grant permission to every resource. Azure RBAC remains essential.

## 8. Azure Repos + first pipeline (25 min)

### Lab 13 — Initialize Azure Repos

1. Go to **Repos → Files** and initialize with a README if the repository is empty.
2. Copy its HTTPS clone URL.
3. On a development machine, run:

```bash
git clone https://dev.azure.com/ORG/azure-devops-project/_git/azure-devops-project
cd azure-devops-project
```

4. Copy the files from this repository's [labs](../labs/) into the new Azure Repos working tree; for a **root-level app**, copy `app.py` and `test_app.py` to the root and edit the YAML paths accordingly.
5. For a **`labs/` directory layout**, keep the YAML in `labs/azure-pipelines.yml` and select that exact path when creating the pipeline.
6. Commit and push:

```bash
git add .
git commit -m "Add Python application and unit tests"
git push origin main
```

If the default branch is not `main`, use the actual branch and align the pipeline trigger.

### Pipeline terms

| Component | Definition |
|---|---|
| Trigger | Starts pipeline based on an event |
| Stage | Logical delivery phase |
| Job | Group of steps on an agent |
| Step | Script or task |
| Task | Reusable predefined action |
| Variable | Named configuration value |
| Artifact | Published build output |

```mermaid
flowchart TD
    P["Pipeline"] --> S1["Build stage"]
    P --> S2["Verify Azure stage (optional)"]
    S1 --> J1["Build job"]
    J1 --> A["Checkout"]
    J1 --> B["Compile / Test"]
    J1 --> C["Publish artifact"]
    S2 --> J2["AzureCLI@2 job"]
```

### Lab 14 — First YAML CI pipeline

Choose **Pipelines → New Pipeline → Azure Repos Git → select repository → Existing Azure Pipelines YAML file** and point to `/labs/azure-pipelines.yml`. The ready-to-run file is [`labs/azure-pipelines.yml`](../labs/azure-pipelines.yml):

```yaml
trigger:
  - main

pool:
  vmImage: ubuntu-latest

stages:
  - stage: Build
    displayName: Build and Test
    jobs:
      - job: BuildJob
        steps:
          - checkout: self
          - script: |
              python3 --version
              python3 -m py_compile labs/app.py
            displayName: Build Application
          - script: |
              cd labs
              python3 -m unittest -v
            displayName: Run Unit Tests
          - script: |
              mkdir -p "$(Build.ArtifactStagingDirectory)/python-app"
              tar -czf "$(Build.ArtifactStagingDirectory)/python-app/app.tar.gz" -C labs app.py
            displayName: Package Application
          - publish: $(Build.ArtifactStagingDirectory)/python-app
            artifact: python-app
            displayName: Publish Artifact
```

**Expected pipeline:** Checkout → Python syntax validation → unit tests → archive → pipeline artifact `python-app/app.tar.gz`.

**If a Microsoft-hosted agent is unavailable:** Azure DevOps may require a free grant/approval, paid parallelism or a configured self-hosted agent. The pipeline cannot run without available agent capacity.

**Verify CI:** Change a line in `labs/app.py`, commit and push to `main`, and watch the pipeline rerun.

### Lab 15 — Verify the Azure service connection (read-only)

Add this stage *under the existing* `stages:` list in `labs/azure-pipelines.yml` **after** the Build stage:

```yaml
  - stage: VerifyAzure
    displayName: Verify Azure Connection
    dependsOn: Build
    jobs:
      - job: AzureConnection
        steps:
          - task: AzureCLI@2
            displayName: List Azure Resources
            inputs:
              azureSubscription: azure-service-connection
              scriptType: bash
              scriptLocation: inlineScript
              inlineScript: |
                az account show -o table
                az resource list --resource-group devops-rg --output table
```

Commit/push the change and authorize this pipeline to use `azure-service-connection`. The Azure identity must have at least **Reader** at the appropriate Azure scope. This stage lists resources but **does not deploy or delete** anything.

```mermaid
flowchart TD
    Dev["Developer push"] --> Repo["Azure Repos"]
    Repo --> CI["Azure Pipelines: build + tests"]
    CI --> Art["Published artifact: app.tar.gz"]
    CI --> Conn["Service connection: federated identity"]
    Conn --> ARM["Azure Resource Manager"]
    ARM --> RG["devops-rg: read-only listing"]
```

## 9. Optional Azure DevOps CLI reference

```bash
az extension add --name azure-devops
az login
az devops configure --defaults organization=https://dev.azure.com/ORG project=azure-devops-project
az devops project list -o table
az repos list -o table
az pipelines list -o table
az pipelines run --id PIPELINE_ID
az devops service-endpoint list -o table
```

Depending on the Azure DevOps account, sign-in configuration and permissions, additional authentication may be required. Do not store a PAT in a repository.

## 10. Troubleshooting

| Symptom | Common cause | Check |
|---|---|---|
| Git push rejected | Missing permission/invalid credentials | Azure Repos role and Git authentication |
| Pipeline does not trigger | Trigger branch does not match | YAML `trigger` and actual default branch |
| Hosted agent unavailable | No parallel job grant/capacity | Organization parallel-job settings |
| Pipeline cannot use service connection | Not authorized | Pipeline-specific authorization |
| `AuthorizationFailed` to Azure | Azure RBAC missing | Service identity at resource scope |
| YAML parsing error | Indentation or wrong YAML file path | Pipeline definition and schema |
| Tests failed | Incorrect expected value | Job log and unit test |
| Artifact not present | Earlier job/step failed | Publish step and artifact path |

## 11. Best practices and revision (10 min)

| Area | Recommended practice |
|---|---|
| Organization | Meaningful project naming |
| Git | Protect main, use pull requests and reviews |
| CI | Fast automated tests on changes |
| Security | Principle of least privilege |
| Secrets | Protected variables or Key Vault |
| Connection auth | Workload identity federation |
| Permissions | Restrict service-connection authorization to needed pipelines |
| Builds | Version artifacts, avoid storing credentials |
| Releases | Environments and approvals where needed |
| Operations | Logs, alerts, monitoring, budget |

### Points to remember

1. Azure Boards, Repos, Pipelines, Test Plans and Artifacts are five Azure DevOps services.
2. Azure DevOps organization/project access differs from Azure subscription RBAC.
3. Pipelines use agents to run jobs; no agent capacity means no execution.
4. YAML pipelines are stored with the code and can be reviewed.
5. Service connections securely authenticate deployments and verifications.
6. Workload identity federation avoids storing long-lived client secrets.
7. Keep main protected and prefer reviewed pull requests over direct pushes for real projects.
8. Pipeline artifacts are build outputs; Azure Artifacts are package feeds.

### Chapter 03 checklist

- [ ] Organization created
- [ ] Agile project created
- [ ] User Story created
- [ ] Azure DevOps navigation explored
- [ ] User access level and security role understood
- [ ] Azure service connection created with restricted authorization
- [ ] Sample Python code committed to Azure Repos
- [ ] YAML build/test pipeline executed
- [ ] `python-app` artifact inspected
- [ ] Optional AzureCLI@2 read-only verification completed

## 12. Resource cleanup after the whole course

Before deleting, check whether any shared resources depend on the training resource group:

```bash
az resource list -g devops-rg -o table
# Only if ALL listed resources are disposable training resources:
az group delete --name devops-rg --yes
az group exists --name devops-rg
```

Expected final response for `az group exists`: `false` (after deletion completes). **Deleting a resource group is destructive and cannot be undone.** Azure DevOps organization/project and Entra identities are managed separately; resource-group deletion does not remove them.

## References

- [Azure DevOps overview](https://learn.microsoft.com/azure/devops/user-guide/what-is-azure-devops)
- [Azure Pipelines](https://learn.microsoft.com/azure/devops/pipelines/)
- [YAML schema](https://learn.microsoft.com/azure/devops/pipelines/yaml-schema/)
- [Azure Resource Manager service connections](https://learn.microsoft.com/azure/devops/pipelines/library/connect-to-azure)
- [Azure DevOps pricing](https://azure.microsoft.com/pricing/details/devops/azure-devops-services/)
