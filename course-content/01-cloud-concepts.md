# Module 1 — Cloud Concepts

> **AZ-900 domain:** Describe cloud concepts (25-30%).

## Why this matters

You can't reason about Azure-specific services until you understand the underlying cloud model. This module gives you the vocabulary the exam uses constantly.

## Theory

### What "the cloud" is

The cloud is **someone else's data center** that you rent by the second. Instead of buying servers, you rent compute, storage, and networking from a provider (Azure, AWS, GCP, OCI, IBM) over the internet.

### Cloud benefits (memorize these — AZ-900 loves them)

| Benefit | What it means | Real example |
|---|---|---|
| **High availability** | Service stays up even when components fail | A storage account with LRS keeps your blobs safe through a disk failure |
| **Scalability** | Add/remove capacity as load changes | Scale a Web App from 1 to 10 instances during a sale |
| **Elasticity** | Auto-scale up *and* down | VMSS adds VMs on CPU spike, removes them when idle |
| **Reliability** | Fault tolerance + DR | Azure Site Recovery replicates VMs across regions |
| **Predictability** | Performance + cost are forecastable | Reserved Instances lock in a price |
| **Security** | Provider patches infra; you patch your code | Microsoft secures the hypervisor; you secure your app |
| **Governance** | Policies + RBAC + tags enforced | Azure Policy blocks unencrypted storage |
| **Manageability** | Automation, monitoring, alerting | Azure Monitor pages you when CPU > 80% |

### CapEx vs OpEx

- **CapEx** (Capital Expenditure) — buy servers up-front, depreciate over years. Traditional IT.
- **OpEx** (Operational Expenditure) — pay as you use it. The cloud model.

### Consumption-based pricing

You pay for resources by the second or by usage (requests, GB stored, GB transferred). No usage = (mostly) no charge.

### Cloud service models — IaaS / PaaS / SaaS

| Model | What you manage | What the cloud manages | Azure example |
|---|---|---|---|
| **IaaS** (Infrastructure as a Service) | OS, runtime, app | VM, hypervisor, hardware | Azure VMs |
| **PaaS** (Platform as a Service) | App, data | OS, runtime, infra | Azure App Service, Azure SQL |
| **SaaS** (Software as a Service) | Data, users | Everything else | Microsoft 365, Outlook |

#### Analogy: pizza

- **On-prem** = make pizza from scratch. Buy oven, ingredients, plates.
- **IaaS** = buy frozen pizza, bake at home. You bring oven and plates.
- **PaaS** = pizza delivery. You eat at your own table.
- **SaaS** = dine at a pizza restaurant. Just show up and eat.

### Cloud deployment models

| Model | What | When |
|---|---|---|
| **Public** | Provider-owned, shared physical infra | Most workloads |
| **Private** | Org-owned, dedicated infra (could be on-prem or hosted) | Regulated workloads |
| **Hybrid** | Mix of both, connected | Migration scenarios; data-resident workloads |
| **Multi-cloud** | Multiple public clouds | Risk diversification; specific service strengths |

### Shared responsibility model

Critical for the exam. Some things are **always** the customer's:

- Your data, identities, accounts
- Endpoint security (devices)
- Account access management

Some are **always** the cloud's:

- Physical security
- Hypervisor / host OS

The split in between depends on IaaS/PaaS/SaaS:

```
            IaaS  PaaS  SaaS
OS          you   cloud cloud
Network     ½     cloud cloud
App         you   you   cloud
Identity    you   you   you
Data        you   you   you
```

## Lab — Provision your first Azure resource

**Goal:** click through Azure to feel the cloud model; then do it via CLI.

1. Sign up at https://azure.microsoft.com/free if you haven't.
2. In the portal, **Create a resource → Storage account**. Use:
   - Resource group: `rg-az900-lab1` (create new)
   - Storage account name: `stlab1<your initials>` (must be globally unique, lowercase, 3-24 chars)
   - Region: closest to you
   - Redundancy: LRS (cheapest)
3. Click **Review + create → Create**. Wait ~30 seconds.
4. Once created, open **Cost Management** in the portal. Note: this resource costs ~$0/month at rest.
5. Now repeat **via CLI**:
   ```bash
   az login
   az group create -n rg-az900-cli -l eastus
   az storage account create -n stcli$RANDOM -g rg-az900-cli -l eastus --sku Standard_LRS
   ```
6. List both: `az group list --output table`.
7. Clean up: `az group delete -n rg-az900-lab1 --yes && az group delete -n rg-az900-cli --yes`.

## Trainer notes

- Spend ~5 min on the pizza analogy. Students remember it.
- Discussion: "Which model is GitHub? Slack? Microsoft 365?" (All SaaS.)
- Common confusion: PaaS vs SaaS — PaaS gives you a platform to *build on*; SaaS is finished software.

## Next

➡ [Module 2 — Azure Architecture and Services](02-azure-architecture-services.md)
⬅ [Course index](README.md)
