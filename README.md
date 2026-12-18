# Azure DevOps & AZ-400 — Six-Hour Training Handbook

A practical, beginner-to-intermediate training course organized into **three chapters of exactly two instructional hours each**. Includes definitions, theory to remember, Azure portal steps, commands, comparison tables, Mermaid architecture diagrams, working Python/Bash examples, Azure Pipelines YAML, troubleshooting and instructor checklists.

| Chapter | Focus | Duration | Guide |
|---|---|---:|---|
| 01 — Prerequisites | Environment Setup & DevOps Basics | 120 min | [Chapter 01](chapters/01-environment-setup.md) |
| 02 — Foundations | DevOps Principles, CI/CD, DORA, Platform Engineering | 120 min | [Chapter 02](chapters/02-devops-foundations.md) |
| 03 — Azure DevOps | Boards, Repos, Pipelines, Service Connections | 120 min | [Chapter 03](chapters/03-azure-devops-platform.md) |
| **Total** | | **360 min / 6 hours** | |

## Learning pathway

```mermaid
flowchart LR
    A["01 · Azure & Linux environment"] --> B["02 · DevOps and CI/CD"]
    B --> C["03 · Azure DevOps project and YAML pipeline"]
    C --> D["Build + Test + Artifact"]
    C --> E["Azure connection verification"]
```

## Repository layout

```text
AzureDevOps/
├── README.md
├── LICENSE
├── chapters/
│   ├── 01-environment-setup.md
│   ├── 02-devops-foundations.md
│   └── 03-azure-devops-platform.md
└── labs/
    ├── app.py
    ├── test_app.py
    ├── build.sh
    └── azure-pipelines.yml
```

## Fast-start lab

The reusable code under `labs/` contains a minimal Python program, a `unittest` suite, a local CI simulation and a sample Azure Pipelines definition. On an Ubuntu machine:

```bash
git clone https://github.com/atulkamble/AzureDevOps.git
cd AzureDevOps/labs
sudo apt update && sudo apt install -y python3
chmod +x build.sh
./build.sh
```

**Expected outcome:** Python syntax check succeeds, unit tests pass, and `artifacts/app.tar.gz` is created.

> **Azure Pipelines note:** The provided `labs/azure-pipelines.yml` is a reusable starting point. It runs against `labs/app.py` and `labs/test_app.py`. You must set up your own Azure DevOps project and hosted or self-hosted agent capacity; the service connection stage is documented separately in Chapter 03 rather than enabled by default.

## Demonstration resources

| Type | Example name or value |
|---|---|
| Azure resource group | `devops-rg` |
| Region | Central India (subject to availability) |
| VM | `devops-vm`, Ubuntu Server 24.04 LTS |
| Virtual network | `devops-vnet`, `10.0.0.0/16` |
| Subnet | `devops-subnet`, `10.0.1.0/24` |
| NSG | `devops-nsg` |
| Public IP | `devops-pip` |
| Azure DevOps organization | `devops-training-ORG` (choose unique suffix) |
| Azure DevOps project | `azure-devops-project` |
| Azure service connection | `azure-service-connection` |

### Important safety and cost notes

- Azure trial eligibility, subscription quotas, VM types, price and Microsoft-hosted pipeline capacity vary. Check the portal before training.
- Create a budget and spend alerts; Azure DevOps and Azure consumption are billed independently where applicable.
- Restrict SSH (TCP/22) to the instructor's own public IP; do not commit keys, credentials, tokens or secrets.
- Prefer **workload identity federation** and narrowly scoped RBAC for Azure service connections.
- Azure resources may incur charges even when a VM is shut down. See Chapter 01 for deallocation and Chapter 03 for cleanup.
- Pipeline YAML, CLI output and portal screens are **examples**; they are not claims of a live Azure execution.

## Official references

- [Azure documentation](https://learn.microsoft.com/azure/)
- [Azure DevOps documentation](https://learn.microsoft.com/azure/devops/)
- [Azure Pipelines YAML schema](https://learn.microsoft.com/azure/devops/pipelines/yaml-schema/)
- [Azure CLI documentation](https://learn.microsoft.com/cli/azure/)
- [AZ-400 study guide](https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-400)
- [DORA metrics](https://dora.dev/)
- [Git manual](https://git-scm.com/doc)

**Teaching schedule:** Each chapter's minute-by-minute allocations sum to 120 minutes. Pre-register learners and create accounts before live instruction where possible; cloud provisioning and hosted pipeline capacity approval can exceed the allocated live-demonstration window.
