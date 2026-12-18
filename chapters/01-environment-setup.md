# Chapter 01 — Environment Setup & DevOps Basics

**Duration:** 2 hours (120 minutes) · **Level:** Beginner · **Outcome:** Azure VM + Git + Linux + networking + local Git workflow.

[Back to syllabus](../README.md) · [Chapter 02 →](02-devops-foundations.md)

## 1. Session agenda

| No. | Topic | Minutes |
|---:|---|---:|
| 1 | Azure Free Trial & Subscription Setup | 10 |
| 2 | Azure Portal, Resource Groups & IAM | 10 |
| 3 | Create Linux VM and SSH Access | 20 |
| 4 | Install Git, VS Code and Azure CLI | 15 |
| 5 | Linux fundamentals | 20 |
| 6 | Networking: NSG, ports and public IP | 15 |
| 7 | Git fundamentals and lab | 20 |
| 8 | DevOps lifecycle and revision | 10 |
| | **Total** | **120** |

## 2. Cloud computing definitions and service models

**Microsoft Azure:** Microsoft's cloud computing platform for infrastructure, networking, databases, applications, storage, security and developer services.

| Service model | Meaning | Azure example | Customer's key responsibility |
|---|---|---|---|
| IaaS | Infrastructure as a Service | Azure Virtual Machines | Guest OS, applications, identities and data |
| PaaS | Platform as a Service | Azure App Service | Application code, configuration, identities and data |
| SaaS | Software as a Service | Microsoft 365 | Users, data, settings and access controls |

**Remember:** Shared responsibility applies to all three models; responsibility for identity, data and configuration never disappears.

### Resource hierarchy

```mermaid
flowchart TD
    A["Microsoft Entra tenant"] --> B["Management group (optional)"]
    B --> C["Azure subscription"]
    C --> D["Resource group: devops-rg"]
    D --> E["Virtual Machine"]
    D --> F["Virtual Network / NSG"]
    D --> G["Public IP / Disk"]
```

| Term | Definition |
|---|---|
| Tenant | Identity boundary managed by Microsoft Entra ID |
| Management group | Governance grouping of Azure subscriptions |
| Subscription | Resource, billing and management boundary |
| Resource group | Logical container for resources |
| Region | Geographic Azure location |
| Availability Zone | Physically separate datacenter grouping within a supported region |

## 3. Lab 01 — Azure Free Trial and subscription (10 min)

1. Open [Azure free account](https://azure.microsoft.com/free/), choose the appropriate free/trial option and sign in.
2. Complete identification, phone and payment verification **only as required**. Eligibility and offers change.
3. Open [Azure Portal](https://portal.azure.com).
4. Search **Subscriptions** and verify that a usable subscription is active; record its ID in private notes.
5. Open **Cost Management + Billing → Budgets** (location may vary), create a modest budget and alerts.
6. Confirm that the chosen subscription can create VMs in **Central India**, or select an available nearby region consistently.

**Instructor checkpoint:** Every student can see their subscription and understands that free trials have limits and billing is possible.

## 4. Lab 02 — Azure Portal, resource group and RBAC (10 min)

**IAM (Identity and Access Management)** controls which identities can access resources. **Azure RBAC** controls permitted operations by associating *principal + role + scope*.

| Built-in role | Typical capabilities |
|---|---|
| Reader | View Azure resources |
| Contributor | Create/update/delete resources, generally not assign Azure RBAC roles |
| Owner | Manage resources and access, subject to conditions/policies |
| User Access Administrator | Manage Azure resource access |

**Portal steps:** Resource Groups → Create → subscription → name `devops-rg` → region **Central India** → Review + create → Create.

**RBAC demonstration:** Open `devops-rg` → Access control (IAM) → Role assignments → Add role assignment → Reader → select a test principal → Review + assign. You need sufficient role-assignment privileges. Do not grant Owner for demonstrations.

```mermaid
flowchart LR
    A["Principal: user/group/app"] --> D["Role assignment"]
    B["Role: Reader/Contributor"] --> D
    C["Scope: resource group"] --> D
    D --> E["Allowed Azure operations"]
```

**Remember:** Azure subscription IAM and Azure DevOps organization permissions are distinct.

## 5. Lab 03 — Ubuntu VM and SSH (20 min)

**VM (Virtual Machine):** An isolated software-defined computer running an operating system on cloud-hosted compute capacity.

**Portal:** Virtual machines → Create → Azure virtual machine.

| Setting | Training value |
|---|---|
| Resource group | `devops-rg` |
| Virtual machine name | `devops-vm` |
| Region | Central India, if available |
| Image | Ubuntu Server 24.04 LTS (x64) |
| Size | Standard_B1s, if available and supported |
| Username | `azureuser` |
| Authentication | SSH public key |
| Key pair name | `devops-key` |
| Virtual network | `devops-vnet`, `10.0.0.0/16` |
| Subnet | `devops-subnet`, `10.0.1.0/24` |
| NSG | `devops-nsg` |
| Public IP | `devops-pip` |
| Inbound SSH | TCP/22 **from your own public IP /32** |
| OS disk | Standard SSD (available option) |

Download the generated private key securely. **Never upload it to GitHub or share it.**

```mermaid
flowchart TD
    L["Laptop: SSH client"] -->|"TCP 22"| P["Azure Public IP"]
    subgraph RG["Resource group: devops-rg"]
      subgraph V["VNet: 10.0.0.0/16"]
        subgraph S["Subnet: 10.0.1.0/24"]
          N["NSG: allow SSH only from your /32"]
          VM["Ubuntu VM: devops-vm"]
          N --> VM
        end
      end
      P --> N
    end
```

**Connect from macOS/Linux:**

```bash
cd ~/Downloads
chmod 400 devops-key.pem
ssh -i devops-key.pem azureuser@PUBLIC_IP
```

Replace `PUBLIC_IP` with the actual address from the VM overview. On Windows, use PowerShell or Windows Terminal with `ssh -i PATH_TO_KEY azureuser@PUBLIC_IP`.

**Verify the login:**

```bash
whoami
hostname
hostname -I
cat /etc/os-release
uptime
```

**Troubleshooting:** A timeout usually indicates an NSG, route or network problem; `Permission denied (publickey)` points to an SSH key/username mismatch; a missing public IP prevents direct Internet SSH.

## 6. Lab 04 — Install tools (15 min)

| Tool | What it does | Installation location |
|---|---|---|
| Git | Tracks code revisions | VM and laptop |
| VS Code | Source code editor | Laptop |
| Azure CLI (`az`) | Scriptable Azure management | Laptop or VM |
| SSH | Secure remote login | Laptop |
| Azure Cloud Shell | Browser terminal with Azure tooling | Azure Portal |

**Ubuntu VM:**

```bash
sudo apt update
sudo apt install -y git curl unzip tree
git --version
curl --version
# Install Azure CLI from the Microsoft-maintained installer:
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
az version
```

**macOS (Homebrew):**

```bash
brew install git azure-cli
brew install --cask visual-studio-code
```

**Windows (PowerShell):**

```powershell
winget install --id Git.Git -e
winget install --id Microsoft.VisualStudioCode -e
winget install --id Microsoft.AzureCLI -e
```

**Azure CLI authentication and inspection:**

```bash
az login --use-device-code
az account list -o table
az account show -o table
az account set --subscription "SUBSCRIPTION_ID"
az group list -o table
az vm list -o table
az vm list-ip-addresses -o table
az resource list -g devops-rg -o table
```

Do not put subscription IDs, passwords or tokens into public source files.

## 7. Linux fundamentals (20 min)

**Linux:** Open-source operating-system family widely used for servers, containers and automation.

| Location | Purpose |
|---|---|
| `/` | Root directory |
| `/home` | User home directories |
| `/etc` | Configuration |
| `/var/log` | System/service logs |
| `/tmp` | Temporary files |
| `/usr/bin` | Common executable programs |
| `/opt` | Optional software |

**Files and directories:**

```bash
pwd
ls -la
mkdir devops-lab
cd devops-lab
touch notes.txt
echo "Azure DevOps Training" > notes.txt
cat notes.txt
cp notes.txt backup.txt
mv backup.txt old-notes.txt
tree
rm old-notes.txt
```

**Permissions:** `r=4`, `w=2`, `x=1`. `chmod 754` means owner `rwx` (7), group `r-x` (5), others `r--` (4). Use `644` for ordinary text files; scripts need execute permission.

```bash
chmod 644 notes.txt
chmod 754 notes.txt
ls -l notes.txt
```

| Command | Purpose |
|---|---|
| `ps aux` | List processes |
| `top` | View live processes (q to exit) |
| `kill PID` | Request process termination |
| `free -h` | Memory usage |
| `df -h` | Filesystem capacity |
| `systemctl` | Manage services |
| `journalctl` | Inspect system logs |

```bash
ps aux
free -h
df -h
sudo systemctl status ssh
sudo journalctl -u ssh -n 20
```

## 8. Networking, NSGs and Nginx (15 min)

| Term | Definition |
|---|---|
| IP | Logical address for a network endpoint |
| CIDR | Compact notation for an IP network prefix |
| VNet | Isolated Azure virtual network |
| Subnet | IP range inside a VNet |
| Public IP | Internet-routable address |
| Private IP | Address used internally |
| NSG | Stateful security rules for traffic |
| NIC | Network interface |
| DNS | Resolves domain names |

| Port | Common service |
|---:|---|
| 22 | SSH |
| 53 | DNS |
| 80 | HTTP |
| 443 | HTTPS |
| 3306 | MySQL |
| 5432 | PostgreSQL |
| 8080 | Jenkins |
| 9000 | SonarQube |
| 6443 | Kubernetes API |

**Illustrative inbound NSG rules; enable only what you demonstrate:**

| Priority | Source | Port | Action |
|---:|---|---:|---|
| 100 | Instructor public IP /32 | 22/TCP | Allow |
| 110 | Internet (temporary HTTP demo) | 80/TCP | Allow |
| 120 | Internet (optional HTTPS) | 443/TCP | Allow |
| Default | Any | Any | Deny inbound, subject to other rules |

**Networking checks:**

```bash
ip addr
ip route
ss -tuln
ping -c 4 google.com
curl -I https://www.microsoft.com
```

**Web-server demo:**

```bash
sudo apt install -y nginx
sudo systemctl enable --now nginx
curl http://localhost
sudo systemctl status nginx
```

After permitting port 80 in the NSG, browse to `http://PUBLIC_IP`.

```mermaid
flowchart TD
    B["Browser: http://PUBLIC_IP"] --> P["Public IP"]
    P --> N{"NSG: TCP 80 allowed?"}
    N -->|Yes| W["Ubuntu VM: Nginx"]
    N -->|No| X["Request blocked / timeout"]
```

Delete the temporary HTTP rule when no longer needed.

## 9. Git basics and first repository (20 min)

**Git:** Distributed version control system. **GitHub:** Git repository hosting and collaboration service.

| Term | Definition |
|---|---|
| Repository | Code and history |
| Clone | Download local copy |
| Add / staging | Select changes for commit |
| Commit | Record versioned snapshot |
| Branch | Separate development line |
| Merge | Integrate branch changes |
| Push | Send commits to remote |
| Pull | Fetch and integrate remote changes |
| Pull request | Review/merge request |

```mermaid
flowchart LR
    A["Working directory"] -->|"git add"| B["Staging"]
    B -->|"git commit"| C["Local repository"]
    C -->|"git push"| D["Remote repository"]
    D -->|"git pull"| A
```

**Create repo and commit:**

```bash
git config --global user.name "Student Name"
git config --global user.email "student@example.com"
mkdir azure-devops-demo
cd azure-devops-demo
git init -b main
echo "# Azure DevOps Demo" > README.md
git status
git add .
git commit -m "Initial commit"
git log --oneline
```

**Create, merge and inspect a feature branch:**

```bash
git switch -c feature/homepage
echo "<h1>Welcome to Azure DevOps</h1>" > index.html
git add .
git commit -m "Add homepage"
git switch main
git merge feature/homepage
git branch
```

**Remote repository (create an empty remote first):**

```bash
git remote add origin REMOTE_REPOSITORY_URL
git push -u origin main
git clone REMOTE_REPOSITORY_URL
# Run in an existing cloned repository:
git pull
```

Authenticate with GitHub/Azure DevOps using the supported authentication method; do not enter an account password in a script.

## 10. DevOps lifecycle and recap (10 min)

**DevOps:** Culture, practices and automation connecting software development and operations to improve speed and reliability.

```mermaid
flowchart LR
  P["Plan"] --> C["Code"] --> B["Build"] --> T["Test"] --> R["Release"] --> D["Deploy"] --> O["Operate"] --> M["Monitor"]
  M -.->|"Feedback"| P
```

| Stage | Typical task |
|---|---|
| Plan | Backlog / work item |
| Code | Git commit |
| Build | Compile/package |
| Test | Automated tests |
| Release | Approve a version |
| Deploy | Deliver to environment |
| Operate | Support live application |
| Monitor | Logs, metrics, alerts |

### Points to remember

1. Azure RBAC scope and role determine allowed operations; assign least privilege.
2. VM network access requires a route, proper NSG rules and a listening service.
3. SSH usually uses TCP/22; never expose the private key.
4. Git is version control; GitHub and Azure Repos host repositories.
5. Never commit passwords, PATs, SSH keys or service principal secrets.
6. Cloud resources can cost money even while a VM is stopped in its operating system.
7. DevOps is not just tooling: culture and feedback matter.

### Chapter 01 instructor checklist

- [ ] Subscription and budget verified
- [ ] `devops-rg` created
- [ ] Ubuntu VM deployed and reachable by SSH
- [ ] Git, Azure CLI and VS Code ready
- [ ] Linux file/process/permission commands demonstrated
- [ ] NSG/port 80 demo and Nginx verified
- [ ] Git initial commit, branch and merge completed
- [ ] DevOps lifecycle reviewed

**End-of-class cost control:** `az vm deallocate -g devops-rg -n devops-vm` deallocates VM compute, but disk and IP resources can still be billable. Retain resources needed for Chapter 03; remove them only when the course is complete.
