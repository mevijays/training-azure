# Module 3 — Azure Management and Governance

> **AZ-900 domain:** Describe Azure management and governance (30-35%).

## Why this matters

This is where AZ-900 tests "operations" — cost, SLA, lifecycle, monitoring. Half the AZ-900 questions live here.

## Theory

### Total Cost of Ownership (TCO)

The cloud isn't always cheaper — but TCO includes things people forget on-prem:

- Power, cooling, real estate
- Hardware refresh every 3-5 years
- Network gear, redundant ISPs
- Sysadmin staff
- Disaster recovery site
- Backup infrastructure

The **TCO Calculator** (https://azure.microsoft.com/pricing/tco/calculator) lets you compare.

### Pricing factors

Cost depends on:

- **Region** — East US is cheap; Australia East is pricier.
- **Service tier** — Basic / Standard / Premium.
- **Resource size** — VM size, disk size, network throughput.
- **Reservations** — pre-pay 1 or 3 years for 30-60% discount.
- **Spot pricing** — bid for unused capacity at huge discounts (can be evicted).
- **Hybrid Benefit** — bring your own Windows/SQL licenses, save.
- **Egress traffic** — outbound to internet costs money. Inbound is free.

### Total cost-management tools

| Tool | Use |
|---|---|
| **Pricing Calculator** | Estimate cost before buying |
| **TCO Calculator** | Compare on-prem to cloud |
| **Cost Management + Billing** | Track actual spending, set budgets, alerts |
| **Cost Analysis** | Visual breakdowns by RG, tag, service |
| **Azure Advisor (Cost)** | Recommendations: idle resources, right-sizing |
| **Reservations / Savings Plans** | Discounts for commitment |

### Service Level Agreements (SLAs)

Microsoft commits to uptime per service. Composite SLAs are *multiplied*:

> If your app uses VM (99.9%) + SQL (99.99%) + Storage (99.9%), composite ≈ 99.79%.

Improving SLA:

- **Multi-zone VMs** → 99.99%
- **Multi-region deployment** → can exceed individual service SLAs
- **Designing for failure** (retry, circuit breaker) → makes your *app's* SLA exceed dependencies'

### Service lifecycle

| Stage | Meaning |
|---|---|
| **Private Preview** | Invite-only, no SLA |
| **Public Preview** | Anyone can try, no SLA, may change |
| **General Availability (GA)** | Production-ready, with SLA |
| **Deprecated** | Marked for retirement, replacement available |
| **Retired** | No longer available |

Don't put critical workloads on Preview services.

### Service Trust Portal + Compliance

The **Service Trust Portal** (https://servicetrust.microsoft.com) hosts compliance docs: ISO 27001, SOC 2, HIPAA, GDPR, FedRAMP, etc.

Azure has the broadest compliance certification list of any major cloud, by service-region pair.

### Monitoring & alerting (intro — deep dive in Module 17)

- **Azure Monitor** — central monitoring umbrella.
- **Metrics** — numeric, time-series data (CPU %, latency, request count).
- **Logs** — text data, queried with KQL in Log Analytics.
- **Alerts** — fire when a metric or log condition is met. Action groups send emails, SMS, webhooks, Logic Apps.
- **Application Insights** — APM for code (latency, exceptions, dependencies).
- **Azure Service Health** — informs you about Microsoft-side issues.

### Tags

Tags = key/value pairs you apply to resources for cost/ownership tracking:

```
environment = prod
owner       = team-platform
cost_center = 12345
```

Tags don't enforce anything; **Azure Policy** does. But tags drive Cost Analysis grouping.

### Azure Resource Manager (ARM)

ARM is the API layer behind every action in Azure. Whether you click in the portal, run `az`, run PowerShell, deploy a Bicep template, or run Terraform — they all call ARM.

### Analogy: running a global café chain

- **Regions/AZs** = cafés in different cities and neighborhoods.
- **SLAs** = "we promise to be open 99.9% of the time."
- **Cost mgmt** = your weekly P&L.
- **Reservations** = signing a multi-year lease for a discount.
- **Spot VMs** = letting customers use empty tables for free, but kicking them out if a paying table needs it.
- **Tags** = labels on every receipt to assign it to a team or budget.
- **Azure Policy** = the rulebook: "no café opens without a fire exit."

## Lab — Set a budget, tag resources, see costs

**Goal:** experience the governance/cost stack hands-on.

1. Create a resource group: `az group create -n rg-mgmt-lab -l eastus --tags owner=you cost_center=demo`.
2. In the portal, navigate to that RG → **Cost analysis**. Initially empty — Azure takes 24h+ to populate.
3. Go to **Subscriptions → (your subscription) → Budgets → Add**:
   - Name: `lab-budget`
   - Amount: $10
   - Reset period: Monthly
   - Alert condition: 50%, 80%, 100%
   - Email recipients: your email
4. Apply a **resource lock** to prevent accidental deletion:
   ```bash
   az lock create --name no-delete --lock-type CanNotDelete --resource-group rg-mgmt-lab
   ```
   Try to delete the RG in the portal — it should fail.
5. Remove the lock: `az lock delete --name no-delete --resource-group rg-mgmt-lab`.
6. Visit **Service Health** in the portal — shows current incidents.
7. Visit **Azure Advisor** — recommendations for cost / reliability / security.
8. Clean up: `az group delete -n rg-mgmt-lab --yes`.

## Trainer notes

- Show the Pricing Calculator with a realistic 3-tier app example. Students gasp at the egress costs.
- Discussion: "What's the difference between an SLA and an SLO?" — SLA is contractual; SLO is internal target.
- Demo a budget alert by creating one for $0.01 — they fire fast.

## Next

➡ [Module 4 — Azure Identity (Entra ID)](04-azure-identity-entra.md)
⬅ [Module 2 — Azure Architecture and Services](02-azure-architecture-services.md)
