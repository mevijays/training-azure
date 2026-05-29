# Module 6 — Subscriptions and Resource Groups

> **AZ-104 domain:** Manage Azure identities and governance.

## Why this matters

Subscriptions and RGs are how you organize, bill, and secure everything in Azure. Bad choices here ripple through every other decision.

## Theory

### The hierarchy (recap)

```
Tenant (Entra ID)
└── Management Group (optional, nestable)
    └── Subscription            ← billing boundary
        └── Resource Group      ← lifecycle/scope boundary
            └── Resource        ← the actual thing
```

### Subscription

- **Billing boundary** — one invoice per subscription.
- **Limits boundary** — many resource quotas are per-subscription.
- **Trust boundary** — sometimes used to isolate environments or business units.

Common subscription patterns:

- **One per environment** (`dev`, `stage`, `prod`).
- **One per business unit** (Finance, Engineering, Marketing).
- **One per workload** (each major app/product).
- **One per regulatory boundary** (PCI, HIPAA).

Most companies use a mix.

### Management groups

If you have 5+ subscriptions, management groups help:

- Apply policies/RBAC to many subscriptions at once.
- Mirror your org chart.
- Up to 6 levels deep; one root MG per tenant.

A typical layout:

```
Root MG
├── Platform (shared services: networking hub, central logging)
├── Landing Zones
│   ├── Corp (internal apps)
│   ├── Online (internet-facing apps)
│   └── Sandbox
└── Decommissioned
```

This is the **Cloud Adoption Framework (CAF) landing zone** pattern.

### Resource group

- **Lifecycle boundary** — typically resources that are deployed/destroyed together.
- **Scope boundary** — assign RBAC, Policy, locks at RG level for blast radius control.
- **Location attribute** — the RG itself has a location (metadata only); resources inside it can be in any region. The RG location matters only if every resource inside it goes away.

### Naming conventions

Microsoft publishes recommendations (CAF):

```
<resource-type>-<workload>-<env>-<region>[-<instance>]
```

Examples:

- `rg-novapay-prod-eus`
- `vm-web-prod-eus-001`
- `sa-data-prod-eus` (storage accounts can't have hyphens — `sadataprodeus`)

### Tags

(Covered in Module 5 — but worth repeating here.)

Apply common tags via Azure Policy so you never have an untagged resource. A common set:

- `env` — dev | stage | prod
- `owner` — team or person
- `cost_center` — accounting code
- `data_classification` — public | internal | confidential
- `managed_by` — terraform | bicep | manual

### Moving resources

You can move resources between RGs and even subscriptions — but **not all resource types support move**. Check before redesigning. Some require recreate (e.g., Front Door classic).

### Resource locks (recap)

`CanNotDelete` / `ReadOnly`. Locks inherit downward like RBAC.

### Quotas and limits

Each subscription has quotas (e.g., 20 vCPUs per region by default). Request increases via **Help + Support → New support request → Service and subscription limits**.

Common quotas to watch:

- vCPUs per VM family per region
- Public IP addresses
- Storage accounts (250/region default)

### Analogy: filing cabinets in an office

- **Tenant** = the company.
- **Management Group** = the department's filing cabinets, sorted by team.
- **Subscription** = one filing cabinet — has a budget.
- **Resource Group** = a drawer — lock it, label it, organize related folders inside.
- **Resource** = a folder.
- **Tag** = sticky notes on folders, for cross-cutting search.

## Lab — Plan and build a resource group structure

**Goal:** apply CAF naming to a small org.

1. List your subscriptions and management groups:
   ```bash
   az account list -o table
   az account management-group list -o table
   ```
2. Imagine company NovaPay with two apps (`api`, `web`) and three envs. Create six RGs:
   ```bash
   for app in api web; do
     for env in dev stage prod; do
       az group create -n "rg-${app}-${env}-eus" -l eastus \
         --tags env=$env app=$app owner=platform managed_by=cli
     done
   done
   ```
3. List with `--output table`:
   ```bash
   az group list --output table
   ```
4. Use **Resource Graph**:
   ```bash
   az graph query -q "ResourceContainers | where type =~ 'microsoft.resources/subscriptions/resourcegroups' | where tags['app'] == 'api' | project name, location, tags"
   ```
5. Apply a tag inheritance policy via Azure Policy: assign the built-in **"Require a tag and its value on resource groups"** policy with required tag `owner`.
6. Verify by creating a tagless RG (should fail).
7. Clean up:
   ```bash
   for app in api web; do
     for env in dev stage prod; do
       az group delete -n "rg-${app}-${env}-eus" --yes --no-wait
     done
   done
   ```

## Trainer notes

- Show the **Tag Visualizer** or **Cost Analysis** grouped by tag to motivate good tagging.
- Discussion: "Should each microservice have its own RG?" — usually no; group by lifecycle, not by team boundary.
- Pop quiz: "Can a resource in RG A in subscription X reference one in RG B in subscription Y?" (Yes, with permissions — RGs are mostly organizational, not isolation.)

## Next

➡ [Module 7 — Storage Accounts](07-storage-accounts.md)
⬅ [Module 5 — RBAC, Policies, Governance](05-rbac-policies-governance.md)
