# Module 2 — Azure Architecture and Services

> **AZ-900 domain:** Describe Azure architecture and services (35-40%). **Updated Jan 2026 to include Azure OpenAI, AI Foundry, Copilot, and Responsible AI.**

## Why this matters

Azure has 200+ services. The exam doesn't expect you to know all of them, but you must know the **shape of the platform**: regions, availability, the major service categories, and the headline services in each.

## Theory

### Physical layout

| Concept | Definition |
|---|---|
| **Region** | A set of data centers in one geographic area (e.g., `eastus`, `westeurope`) |
| **Availability Zone (AZ)** | Physically separate data center within a region, with independent power/network |
| **Region Pair** | Two regions in the same geography, used for paired DR (e.g., East US ↔ West US) |
| **Sovereign region** | Regions for special compliance (Azure Government, Azure China, Azure Germany) |
| **Edge zone** | Smaller datacenter at the edge, for low-latency use cases |
| **Datacenter** | Physical building containing servers |

### Availability options

Best to worst availability:

1. **Availability Zones** — VMs across separate physical zones. Survives one DC failure. SLA up to 99.99%.
2. **Availability Sets** — VMs across fault and update domains in the same DC. SLA 99.95%.
3. **Single VM with premium SSDs** — SLA 99.9%.
4. **Single VM with standard disks** — no SLA.

### Analogy: pizza chain

- **Region** = a city with multiple stores.
- **Availability Zone** = each store building.
- **Availability Set** = two ovens in the same kitchen — survives one oven failure, not a kitchen fire.
- **Region pair** = the city next door where you can still get pizza if your home city's chain goes down.

### Resource hierarchy

```
Tenant (Entra ID)
└── Management Group(s)
    └── Subscription(s)
        └── Resource Group(s)
            └── Resource(s)
```

- **Tenant** — one per organization in Entra ID (formerly AAD).
- **Management Group** — hierarchical containers for governance/policy across many subscriptions.
- **Subscription** — a billing boundary. Resources are billed to one subscription.
- **Resource Group** — a logical container for resources that share lifecycle.
- **Resource** — anything you create (VM, storage account, etc.).

### Core service categories

| Category | Headline services |
|---|---|
| **Compute** | Virtual Machines, VM Scale Sets, App Service, Container Apps, AKS, Functions |
| **Networking** | Virtual Network, Load Balancer, Application Gateway, Azure Front Door, VPN Gateway, ExpressRoute |
| **Storage** | Storage Accounts (Blob/File/Queue/Table), Azure Disks |
| **Databases** | Azure SQL, Cosmos DB, Database for PostgreSQL/MySQL, Cache for Redis |
| **Identity** | Microsoft Entra ID, Entra External ID, B2C |
| **Security** | Microsoft Defender for Cloud, Key Vault, DDoS Protection |
| **Devops / Mgmt** | Azure Monitor, Log Analytics, Application Insights, Azure Automation |
| **AI / GenAI (new!)** | Azure OpenAI Service, Azure AI Foundry, Copilot family, Cognitive Services |
| **Integration** | Service Bus, Event Grid, Event Hubs, Logic Apps |

### Azure AI / GenAI (Jan 2026 addition)

Microsoft heavily added AI content to AZ-900. You should know:

- **Azure OpenAI Service** — managed access to OpenAI's GPT/DALL-E/Whisper models, with Azure's network/identity/compliance.
- **Azure AI Foundry** — the unified platform for building, testing, and deploying generative AI applications. Replaces "Azure AI Studio".
- **Microsoft Copilot family** — Copilot in Microsoft 365, Copilot in Bing, Copilot for Security, Copilot in Power Platform, GitHub Copilot.
- **Cognitive Services / Azure AI Services** — pre-built APIs for vision, speech, language, decision.
- **Responsible AI principles** (6 of them — exam definitely asks):
  1. **Fairness** — model treats users equitably
  2. **Reliability & safety** — model fails gracefully
  3. **Privacy & security** — data is protected
  4. **Inclusiveness** — works for diverse users
  5. **Transparency** — users understand the model's behavior
  6. **Accountability** — humans are answerable for AI outcomes

### Compute service quick comparison

| Service | When |
|---|---|
| **Virtual Machine** | You need full OS control (legacy app, custom kernel, GPUs). |
| **App Service** | Web app, you want managed runtime, slots, simple scaling. |
| **Container Apps** | Containers without managing a cluster. Good for microservices. |
| **AKS** | You need full Kubernetes. |
| **Functions** | Event-driven, short-lived code. Pay per execution. |
| **Container Instances** | One-off containers, no orchestration. |

## Lab — Tour the portal and create a multi-region setup

1. Sign into the Azure portal.
2. Navigate to: **All services → General → Subscriptions**. Note your subscription ID.
3. Open **Resource Groups → Create**. Make `rg-tour-eus` in **East US**.
4. Make another: `rg-tour-weu` in **West Europe**.
5. Visit https://azure.microsoft.com/global-infrastructure/geographies/ to see the region map.
6. **Create a Virtual Machine** in `rg-tour-eus`:
   - Name: `vm-tour-1`
   - Image: Ubuntu 22.04
   - Size: Standard_B1s (cheapest)
   - Availability options: **Availability Zone 1**
   - Auth: SSH key (paste your public key)
7. Once created, in the VM blade observe:
   - **Properties → Location**
   - **Disks → OS disk** (managed disk)
   - **Networking → NIC**
   - **Connect → SSH** instructions
8. SSH in. Run `cat /etc/os-release` to confirm it's Ubuntu.
9. (Optional) Visit **Cost Analysis** to see the per-hour cost.
10. Clean up: delete both resource groups (`az group delete -n rg-tour-eus --yes --no-wait && az group delete -n rg-tour-weu --yes --no-wait`).

## Trainer notes

- Show the **Azure global map** during the regions discussion — students retain it visually.
- Discuss "which region is closest to where users live?" — latency matters more than students expect.
- Use a polling question: "Where would you deploy a German banking app?" — Germany sovereign region or West Europe (with data residency policies).
- 2026 update: spend ~15 min on the AI services because they're newly tested.

## Next

➡ [Module 3 — Azure Management and Governance](03-azure-management-governance.md)
⬅ [Module 1 — Cloud Concepts](01-cloud-concepts.md)
