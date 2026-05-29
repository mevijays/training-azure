# Azure Training Curriculum — AZ-900 + AZ-104

A combined, self-paced training curriculum that prepares students for both the **AZ-900: Microsoft Azure Fundamentals** and **AZ-104: Microsoft Azure Administrator** certifications, aligned to the latest 2026 skills outlines (AZ-900 updated **January 14, 2026** with Azure OpenAI / Copilot content; AZ-104 updated **April 17, 2026**).

Useful for both **students** (learning Azure from scratch) and **trainers** (running structured sessions). Every topic has theory, analogies, and a hands-on lab.

---

## Quick links

| Resource | Link |
|---|---|
| Official Study Guide — AZ-900 | https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-900 |
| Official Study Guide — AZ-104 | https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104 |
| Microsoft Learn AZ-900 Path | https://learn.microsoft.com/en-us/training/courses/az-900t00 |
| Microsoft Learn AZ-104 Path | https://learn.microsoft.com/en-us/training/courses/az-104t00 |
| AZ-104 official labs (GitHub) | https://microsoftlearning.github.io/AZ-104-MicrosoftAzureAdministrator/ |
| Exam sandbox | https://go.microsoft.com/fwlink/?linkid=2226877 |
| Course content (start here) | [course-content/README.md](course-content/README.md) |
| Capstone project | [project/README.md](project/README.md) |
| **Sample exams (AZ-900 + AZ-104, 85 MCQs)** | **[docs/README.md](docs/README.md)** |
| GenAI for Azure engineers | [genai/README.md](genai/README.md) |

---

## Exams at a glance

| | AZ-900 | AZ-104 |
|---|---|---|
| Level | Fundamentals | Associate |
| Format | Multiple choice + case studies | Multiple choice + case studies + labs (sometimes) |
| Duration | ~85 min seat / 60 min exam | 100 min |
| Question count | 40-60 | 40-60 |
| Passing score | 700/1000 | 700/1000 |
| Validity | Forever | 1 year (free renewal on Microsoft Learn) |
| Cost | $99 USD | $165 USD |

---

## AZ-900 (latest Jan 2026) — 3 domains

| Domain | Weight | Course modules |
|---|---|---|
| Describe cloud concepts | 25-30% | [01-cloud-concepts](course-content/01-cloud-concepts.md) |
| Describe Azure architecture and services (now includes Azure OpenAI / AI Foundry / Copilot) | 35-40% | [02-azure-architecture-services](course-content/02-azure-architecture-services.md), [07-storage-accounts](course-content/07-storage-accounts.md), [09-virtual-machines](course-content/09-virtual-machines.md), [13-virtual-networking](course-content/13-virtual-networking.md) |
| Describe Azure management and governance | 30-35% | [03-azure-management-governance](course-content/03-azure-management-governance.md), [05-rbac-policies-governance](course-content/05-rbac-policies-governance.md) |

---

## AZ-104 (latest Apr 2026) — 5 domains

| Domain | Weight | Course modules |
|---|---|---|
| Manage Azure identities and governance | 20-25% | [04-azure-identity-entra](course-content/04-azure-identity-entra.md), [05-rbac-policies-governance](course-content/05-rbac-policies-governance.md), [06-subscriptions-resource-groups](course-content/06-subscriptions-resource-groups.md) |
| Implement and manage storage | 15-20% | [07-storage-accounts](course-content/07-storage-accounts.md), [08-blob-file-queue-table](course-content/08-blob-file-queue-table.md) |
| Deploy and manage Azure compute resources | 20-25% | [09-virtual-machines](course-content/09-virtual-machines.md), [10-vm-scale-sets-availability](course-content/10-vm-scale-sets-availability.md), [11-app-service-containers](course-content/11-app-service-containers.md), [12-azure-kubernetes-service](course-content/12-azure-kubernetes-service.md) |
| Implement and manage virtual networking | 15-20% | [13-virtual-networking](course-content/13-virtual-networking.md), [14-vnet-peering-dns](course-content/14-vnet-peering-dns.md), [15-load-balancer-app-gateway](course-content/15-load-balancer-app-gateway.md), [16-network-security](course-content/16-network-security.md) |
| Monitor and maintain Azure resources | 10-15% | [17-monitoring-log-analytics](course-content/17-monitoring-log-analytics.md), [18-backup-recovery](course-content/18-backup-recovery.md), [19-arm-bicep](course-content/19-arm-bicep.md) |

---

## How to use this repo

- **Brand new to cloud?** Go through modules **01-03** to clear AZ-900, then continue through 04-19 for AZ-104.
- **Already an admin elsewhere?** Skim 01-03; deep-dive 04+.
- **Trainer?** Each module is one ~60-90 min session.

Each module follows: *Why this matters* → *Theory + analogies* → *Lab* → *Trainer notes* → *Next module*.

---

## Prerequisites

- Free Azure account: https://azure.microsoft.com/en-us/free/ (~$200 credit, 12 months free services).
- Azure CLI: https://learn.microsoft.com/cli/azure/install-azure-cli
- PowerShell 7+ with Az module: `Install-Module -Name Az`
- VS Code with the **Azure Tools** extension pack.
- Optional but recommended: Terraform CLI 1.12+ (we provide multi-cloud Terraform examples).
- Optional: an AWS free-tier account for the multi-cloud labs.

---

## Repository structure

```
training-azure/
├── README.md                 ← you are here
├── course-content/           ← 19 modules + exam prep
├── project/                  ← capstone (end-to-end 3-tier app on Azure, with reference solution)
├── docs/                     ← interactive exam simulator (GitHub Pages source) — AZ-900 + AZ-104
├── documentation/            ← official MS study guide PDFs (renamed from docs/ to free that name for GH Pages)
└── genai/                    ← GenAI concepts and Azure-specific AI tooling
```

Working IaC examples are referenced from labs and live in:
- `terraform/` — Terraform configs for VMs, AKS, networking
- `scripts/` — Azure CLI + Bicep helpers
- `project-ARM/` — ARM template examples

---

## License & contributions

MIT license. PRs welcome.
