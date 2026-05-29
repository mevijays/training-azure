# Azure Course Content — AZ-900 + AZ-104

Full module index. Modules 1-3 cover the AZ-900 exam in their entirety; modules 4-19 build on them for AZ-104. The whole list is also useful for AZ-305 review.

Each module follows: *Why this matters* → *Theory + analogies* → *Hands-on lab* → *Trainer notes* → *Next module*.

---

## Module index

### Foundations (AZ-900)

| # | Module | Exam | Topic area |
|---|---|---|---|
| 1 | [Cloud Concepts](01-cloud-concepts.md) | AZ-900 | Cloud models, services, shared responsibility |
| 2 | [Azure Architecture and Services](02-azure-architecture-services.md) | AZ-900 | Regions, AZs, core service categories, Azure OpenAI |
| 3 | [Azure Management and Governance](03-azure-management-governance.md) | AZ-900 | Cost mgmt, SLA, lifecycle, monitoring intro |

### Identity, Governance, Cost (AZ-104)

| # | Module | Topic |
|---|---|---|
| 4 | [Azure Identity (Entra ID)](04-azure-identity-entra.md) | Tenants, users, groups, guest, SSO |
| 5 | [RBAC, Policies, Governance](05-rbac-policies-governance.md) | Roles, scopes, Azure Policy, locks |
| 6 | [Subscriptions and Resource Groups](06-subscriptions-resource-groups.md) | Hierarchy, tags, cost views |

### Storage (AZ-104)

| # | Module | Topic |
|---|---|---|
| 7 | [Storage Accounts](07-storage-accounts.md) | Account types, redundancy, access keys |
| 8 | [Blob, File, Queue, Table](08-blob-file-queue-table.md) | Services in a storage account |

### Compute (AZ-104)

| # | Module | Topic |
|---|---|---|
| 9 | [Virtual Machines](09-virtual-machines.md) | VM sizing, disks, NICs, images |
| 10 | [VM Scale Sets and Availability](10-vm-scale-sets-availability.md) | VMSS, availability sets/zones |
| 11 | [App Service and Containers](11-app-service-containers.md) | Web Apps, slots, Azure Container Apps |
| 12 | [Azure Kubernetes Service](12-azure-kubernetes-service.md) | AKS basics, deployments, ingress |

### Networking (AZ-104)

| # | Module | Topic |
|---|---|---|
| 13 | [Virtual Networking](13-virtual-networking.md) | VNets, subnets, CIDR, public IPs |
| 14 | [VNet Peering and DNS](14-vnet-peering-dns.md) | Peering, private DNS zones, hub-spoke |
| 15 | [Load Balancer and Application Gateway](15-load-balancer-app-gateway.md) | LB types, App GW WAF, routing |
| 16 | [Network Security](16-network-security.md) | NSG, Azure Firewall, service/private endpoints |

### Monitor and Maintain (AZ-104)

| # | Module | Topic |
|---|---|---|
| 17 | [Monitoring and Log Analytics](17-monitoring-log-analytics.md) | Metrics, alerts, Log Analytics workspace, KQL |
| 18 | [Backup and Recovery](18-backup-recovery.md) | Recovery Services Vault, Azure Site Recovery |
| 19 | [ARM, Bicep, and IaC](19-arm-bicep.md) | ARM templates, Bicep, deploy with CLI |

### Wrap-up

| # | Module | Topic |
|---|---|---|
| - | [Exam Preparation](exam-prep.md) | AZ-900 and AZ-104 strategy and resources |

---

## Lab prerequisites checklist

Before module 1:

- [ ] Free Azure account active
- [ ] Azure CLI installed and `az login` works
- [ ] PowerShell 7 + Az module (optional but useful)
- [ ] VS Code with Azure Tools extension
- [ ] Terraform 1.12+ (for multi-cloud labs)
- [ ] (Optional) AWS account for multi-cloud Terraform labs

---

## Navigation

- ⬅ [Repo README](../README.md)
- ➡ [Start: Module 1 — Cloud Concepts](01-cloud-concepts.md)
- 🎯 [Capstone project](../project/README.md)
- 🤖 [GenAI for Azure engineers](../genai/README.md)
