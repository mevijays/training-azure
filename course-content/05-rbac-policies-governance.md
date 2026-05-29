# Module 5 — RBAC, Policies, Governance

> **AZ-104 domain:** Manage Azure identities and governance.

## Why this matters

Identity tells Azure *who* you are. **RBAC** tells Azure *what you're allowed to do*. **Policy** tells Azure *what's even allowed to exist*. These three together are how you keep large environments safe.

## Theory

### RBAC (Role-Based Access Control)

A role assignment is **(security principal) + (role definition) + (scope)**.

- **Security principal** — user, group, SP, or managed identity.
- **Role definition** — set of permissions (e.g., `Reader`, `Contributor`, `Owner`).
- **Scope** — where the role applies: management group → subscription → RG → resource.

### Common built-in roles

| Role | Permissions |
|---|---|
| **Owner** | Everything, including granting access |
| **Contributor** | Everything except granting access |
| **Reader** | View only |
| **User Access Administrator** | Manage user access to resources, but not the resources themselves |
| **Storage Blob Data Contributor** | Read/write to blob data (data plane) |
| **Network Contributor** | Manage networking resources |
| **Virtual Machine Contributor** | Manage VMs but not the VNet they sit on |

### Built-in vs custom roles

Azure has ~200 built-in roles. If none fits, create a **custom role** (JSON definition with `actions`, `notActions`, `dataActions`, `notDataActions`, `assignableScopes`).

### Scope inheritance

A role assigned at the subscription scope **inherits down** to all RGs and resources. Assignments at narrower scopes can't take away — only add.

```
Management Group           ← assigning Owner here = scary
└── Subscription
    └── Resource Group
        └── Resource       ← assign minimal scope here
```

### Deny assignments

Deny rules (used by Azure Blueprints/Managed Apps) **prevent** specific actions even if a role allows them. You don't create them manually — they're created by managed Azure systems.

### Azure Policy

Where RBAC asks "who can do this?", Policy asks **"is this even allowed to exist?"**.

Examples:

- "All storage accounts must have HTTPS only enabled."
- "All resources must have an `owner` tag."
- "VMs can only be created in approved regions."
- "All disks must be encrypted with CMK."

Policy components:

1. **Policy definition** — the rule, written in JSON.
2. **Initiative** — a group of policy definitions.
3. **Assignment** — applying a policy/initiative to a scope (MG, subscription, RG).

### Policy effects

| Effect | Behavior |
|---|---|
| **Audit** | Logs non-compliance, doesn't block |
| **Deny** | Blocks creation/update |
| **Append** | Adds fields (e.g., add a tag) |
| **Modify** | Changes existing fields |
| **DeployIfNotExists** | Deploys a remediation if missing |
| **AuditIfNotExists** | Audits if a related resource is missing |
| **Disabled** | Off |

### Locks

Locks prevent accidental delete/modify:

- **CanNotDelete** — can read/modify, can't delete.
- **ReadOnly** — can read, can't modify or delete.

Locks override RBAC — even an Owner can't delete a locked resource without removing the lock first.

### Tags

Tags are key/value metadata. They:

- Don't enforce anything themselves.
- Are queryable in Resource Graph.
- Drive Cost Analysis groupings.
- Can be required/applied automatically via Policy.

Common tags: `env`, `owner`, `cost_center`, `data_classification`, `managed_by`.

### Resource Graph

Azure Resource Graph lets you query *all* resources across subscriptions in seconds:

```kusto
Resources
| where type =~ "microsoft.compute/virtualmachines"
| where tags["env"] == "prod"
| project name, resourceGroup, location, tags
```

Great for inventory and audit.

### Analogy: a building's rules

- **RBAC** = who has keys to which floor.
- **Policy** = "no smoking, no pets, fire extinguisher on every floor."
- **Locks** = "this door is welded shut; no one opens it, even the owner, without paperwork."
- **Tags** = labels on every desk for accounting.

## Lab — Apply RBAC, Policy, and a lock

**Goal:** secure a resource group end-to-end.

1. Create an RG:
   ```bash
   az group create -n rg-rbac-lab -l eastus --tags env=dev owner=you
   ```
2. Create an empty storage account inside:
   ```bash
   az storage account create -n strblab$RANDOM -g rg-rbac-lab -l eastus --sku Standard_LRS --https-only false
   ```
   Note: `--https-only false` is deliberately bad for the policy test.
3. Assign a user (or yourself) **Reader** at the RG scope:
   ```bash
   USER_ID=$(az ad signed-in-user show --query id -o tsv)
   az role assignment create --assignee $USER_ID --role Reader \
     --scope $(az group show -n rg-rbac-lab --query id -o tsv)
   ```
4. **Apply a built-in policy** — require HTTPS on storage accounts:
   ```bash
   POLICY_ID="/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"
   az policy assignment create --name require-https \
     --scope $(az group show -n rg-rbac-lab --query id -o tsv) \
     --policy $POLICY_ID --enforcement-mode Default
   ```
5. Wait ~10 min. Check compliance:
   ```bash
   az policy state list --resource-group rg-rbac-lab --filter "complianceState eq 'NonCompliant'"
   ```
6. Try to **create** another non-compliant storage account — policy denies (with `Deny` effect; the assigned definition above uses Audit by default — switch to Deny via parameters for full effect).
7. Apply a **CanNotDelete lock** to the storage account:
   ```bash
   SA=$(az storage account list -g rg-rbac-lab --query "[0].name" -o tsv)
   az lock create --name no-delete-sa --lock-type CanNotDelete \
     --resource-group rg-rbac-lab --resource-name $SA \
     --resource-type Microsoft.Storage/storageAccounts
   ```
8. Try to delete the storage account — fails.
9. Use Resource Graph in the portal:
   ```kusto
   Resources
   | where resourceGroup == "rg-rbac-lab"
   ```
10. Clean up:
    ```bash
    az lock delete --name no-delete-sa --resource-group rg-rbac-lab \
      --resource-name $SA --resource-type Microsoft.Storage/storageAccounts
    az group delete -n rg-rbac-lab --yes
    ```

## Trainer notes

- Show the **Effective access** panel on a resource — surprising for new students.
- Discussion: "Why give Reader at the subscription, not the RG?" — speed of audit, fewer assignments, but bigger blast radius if revoked incorrectly.
- Common exam trap: **Owner** at subscription scope can do everything inside; **User Access Administrator** can grant access without modifying resources.

## Next

➡ [Module 6 — Subscriptions and Resource Groups](06-subscriptions-resource-groups.md)
⬅ [Module 4 — Azure Identity (Entra ID)](04-azure-identity-entra.md)
