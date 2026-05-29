# Exam Preparation — AZ-900 + AZ-104

Two exams, one prep guide. Most students take AZ-900 first (fundamentals), then AZ-104 (admin).

## Exam comparison

| | AZ-900 | AZ-104 |
|---|---|---|
| Level | Fundamentals | Associate |
| Format | MCQ + case studies | MCQ + case + (sometimes) labs |
| Time | 60 min | 100 min |
| Questions | 40-60 | 40-60 |
| Pass | 700/1000 | 700/1000 |
| Validity | Forever | 1 year + free renewal |
| Price | $99 | $165 |

## AZ-900 domain coverage map

| Domain | Weight | Modules |
|---|---|---|
| Cloud concepts | 25-30% | [01](01-cloud-concepts.md) |
| Azure architecture and services | 35-40% | [02](02-azure-architecture-services.md) |
| Azure management and governance | 30-35% | [03](03-azure-management-governance.md) |

## AZ-104 domain coverage map

| Domain | Weight | Modules |
|---|---|---|
| Identities and governance | 20-25% | [04](04-azure-identity-entra.md), [05](05-rbac-policies-governance.md), [06](06-subscriptions-resource-groups.md) |
| Storage | 15-20% | [07](07-storage-accounts.md), [08](08-blob-file-queue-table.md) |
| Compute | 20-25% | [09](09-virtual-machines.md), [10](10-vm-scale-sets-availability.md), [11](11-app-service-containers.md), [12](12-azure-kubernetes-service.md) |
| Networking | 15-20% | [13](13-virtual-networking.md), [14](14-vnet-peering-dns.md), [15](15-load-balancer-app-gateway.md), [16](16-network-security.md) |
| Monitor and maintain | 10-15% | [17](17-monitoring-log-analytics.md), [18](18-backup-recovery.md), [19](19-arm-bicep.md) |

## 4-week study plan

### Week 1 — AZ-900
- Day 1-2: Module 1 (cloud concepts)
- Day 3-4: Module 2 (architecture, services, AI additions)
- Day 5-6: Module 3 (governance, cost)
- Day 7: Practice tests; sit AZ-900.

### Week 2 — AZ-104 identity + storage
- Day 8: Module 4 (Entra ID)
- Day 9: Module 5 (RBAC, Policy)
- Day 10: Module 6 (subscriptions, RGs)
- Day 11: Module 7 (storage accounts)
- Day 12: Module 8 (blob/file/queue/table)
- Day 13-14: Hands-on labs again

### Week 3 — AZ-104 compute + networking
- Day 15: Module 9 (VMs)
- Day 16: Module 10 (VMSS, availability)
- Day 17: Module 11 (App Service, containers)
- Day 18: Module 12 (AKS)
- Day 19: Module 13 (VNets)
- Day 20: Module 14 (peering, DNS)
- Day 21: Modules 15, 16 (LB, App Gateway, NSGs)

### Week 4 — AZ-104 monitor + final
- Day 22: Module 17 (monitoring)
- Day 23: Module 18 (backup/recovery)
- Day 24: Module 19 (ARM/Bicep)
- Day 25-26: [Capstone project](../project/README.md)
- Day 27-28: Practice tests
- Day 29: Final review of weak topics
- Day 30: Sit AZ-104

## Topics the AZ-900 *definitely* tests

- IaaS vs PaaS vs SaaS — shared responsibility chart.
- Public/private/hybrid/multi-cloud.
- Regions, region pairs, availability zones.
- Subscription, management group, resource group, resource hierarchy.
- CapEx vs OpEx, consumption-based pricing.
- The six Responsible AI principles (Jan 2026 add).
- Microsoft Copilot family.

## Topics the AZ-104 *definitely* tests

- RBAC: which role for which scenario.
- Storage redundancy options (LRS/ZRS/GRS/GZRS) and access tiers.
- VM sizing decisions, disk types, scale sets.
- Availability sets vs zones.
- NSG default rules and rule evaluation order.
- Service tags and ASGs.
- Peering rules (no transit by default).
- Bastion subnet name + size.
- Backup vs ASR differences.
- ARM templates and deployment modes (incremental vs complete).

## Common trap questions

| Trap | Reality |
|---|---|
| "An RG location determines where resources can be deployed." | No — RG location is metadata; resources can be in any region. |
| "Removing the last role assignment removes a resource." | No — RBAC and resource lifecycle are orthogonal. |
| "VNet peering automatically forwards traffic between spokes." | No — needs UDR + NVA/firewall. |
| "Soft delete recovers data after retention expires." | No — only within the window. |
| "Standard LB and Basic LB are interchangeable." | No — different feature sets; Basic is being retired. |
| "AKS cluster autoscaler scales pods." | No — it scales nodes. HPA scales pods. |
| "App Service slots have separate compute." | No — same plan. Swap is metadata-only. |
| "Static IPs cost the same as dynamic." | No — static public IPs have a small monthly fee. |

## Practice resources

- 🎯 **This repo's sample exams**: [AZ-900 (30 Q)](../sample_exam/az-900-exam.md) and [AZ-104 (55 Q)](../sample_exam/az-104-exam.md)
- Official Microsoft Learn paths: https://learn.microsoft.com/training/courses/
- Microsoft Practice Assessment AZ-900 (free): https://learn.microsoft.com/credentials/certifications/azure-fundamentals/practice/assessment
- Microsoft Practice Assessment AZ-104 (free): https://learn.microsoft.com/credentials/certifications/azure-administrator/practice/assessment
- Tutorials Dojo / Whizlabs / MeasureUp practice tests
- AZ-104 official labs: https://microsoftlearning.github.io/AZ-104-MicrosoftAzureAdministrator/

## Day-of-exam tips

- Use a clean room (Pearson Vue / online proctored will scan).
- Read every option fully — distractors often look right at a glance.
- Use the "review later" flag for tough ones.
- Manage time: 100 min / 50 questions = 2 min each. Case studies eat 5-10 min.
- For "select all that apply", be precise — partial credit usually does not exist.

## After passing

- Microsoft AZ-104 → renew yearly for free via Microsoft Learn assessment.
- Next certifications:
  - **AZ-305** (Solutions Architect Expert) — designs.
  - **AZ-400** (DevOps Engineer Expert) — see the [training-ado](../../training-ado/) repo.
  - **AZ-500** (Security Engineer).
  - **AI-102 / AI-900** (AI Engineer / Fundamentals).

## Navigation

- ⬅ [Module 19 — ARM, Bicep, and IaC](19-arm-bicep.md)
- ⬅ [Course index](README.md)
- 🎯 [Capstone project](../project/README.md)
- 🤖 [GenAI for Azure engineers](../genai/README.md)
