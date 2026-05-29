# Module 19 — ARM, Bicep, and IaC

> **AZ-104 domain:** Deploy and manage resources via templates.

## Why this matters

Manual portal clicks don't scale. Azure offers three native ways to do IaC: **ARM templates** (JSON), **Bicep** (a friendlier DSL on top of ARM), and **Terraform** (cross-cloud). The exam asks about ARM/Bicep; this course also uses Terraform because it's the wider industry standard.

## Theory

### Azure Resource Manager (ARM)

ARM is the API. Every Azure write you make — portal, CLI, PowerShell, Bicep, Terraform — calls ARM. Understanding it makes everything else click.

### ARM templates (JSON)

The "original" IaC for Azure. Declarative JSON describing resources:

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "location": { "type": "string", "defaultValue": "eastus" }
  },
  "resources": [
    {
      "type": "Microsoft.Resources/resourceGroups",
      "apiVersion": "2021-04-01",
      "name": "rg-arm-demo",
      "location": "[parameters('location')]"
    }
  ]
}
```

ARM templates are verbose and JSON is awkward. Microsoft built **Bicep** as a transpiler that produces ARM but is friendlier to write.

### Bicep

Same model, cleaner syntax:

```bicep
param location string = 'eastus'

resource rg 'Microsoft.Resources/resourceGroups@2021-04-01' = {
  name: 'rg-bicep-demo'
  location: location
}
```

What `az bicep build` does: compile `.bicep` → ARM `.json` → submit to ARM. You never have to read the JSON.

Bicep features:
- **Type-safe** parameters and outputs.
- **Modules** — reusable sub-templates.
- **Loops** with `for`.
- **Conditionals** with `if`.
- **Decorators** like `@allowed([...])` and `@description(...)`.

### Deployment scopes

When you deploy a template, you target a scope:

| Scope | What you can deploy |
|---|---|
| `resourceGroup` | Resources in an RG |
| `subscription` | RGs, policy assignments, etc. |
| `managementGroup` | Subscriptions, MG-level policies |
| `tenant` | MGs, root-level resources |

CLI flags: `az deployment group create` (RG scope), `az deployment sub create`, `az deployment mg create`, `az deployment tenant create`.

### Deployment modes

- **Incremental** (default) — adds resources to RG; doesn't delete things not in the template.
- **Complete** — deletes resources in the RG that aren't in the template. Destructive; use carefully.

### What-if

`az deployment group what-if -f main.bicep` shows what would happen without applying. Like `terraform plan`.

### Bicep modules

```bicep
module network 'modules/vnet.bicep' = {
  name: 'vnet-deploy'
  params: {
    name: 'vnet-prod'
    addressSpace: '10.0.0.0/16'
  }
}
```

Modules can be sourced from:
- Local file paths.
- Azure Container Registry (`br:`).
- Public Bicep registry.

### Bicep vs Terraform vs ARM

| | ARM JSON | Bicep | Terraform |
|---|---|---|---|
| Vendor | Microsoft | Microsoft | HashiCorp |
| Syntax | JSON | Bicep DSL | HCL |
| Scope | Azure | Azure | Multi-cloud |
| State | Azure-managed (deployment history) | Azure-managed | Your responsibility (or HCP) |
| Drift detection | No | No | Yes |
| Multi-cloud | No | No | Yes |
| Day-1 Azure feature support | Yes | Yes | Often a few days behind |

**Use Bicep** for pure-Azure shops who want speed of getting new Azure features.

**Use Terraform** for multi-cloud, or when you already use it elsewhere.

### Analogy

- **ARM JSON** = legal contract — accurate but unreadable.
- **Bicep** = a plain-English summary of the contract that compiles back to the original.
- **Terraform** = a multi-vendor contract template that works across countries' legal systems.

## Lab — Deploy with Bicep, then with Terraform

**Goal:** create the same RG + storage account with both, see the difference.

### Bicep half

1. Install Bicep CLI:
   ```bash
   az bicep install
   ```
2. Create `main.bicep`:
   ```bicep
   param location string = 'eastus'
   param storageAccountName string = 'stbicep${uniqueString(resourceGroup().id)}'

   resource sa 'Microsoft.Storage/storageAccounts@2023-05-01' = {
     name: storageAccountName
     location: location
     sku: {
       name: 'Standard_LRS'
     }
     kind: 'StorageV2'
     properties: {
       supportsHttpsTrafficOnly: true
       minimumTlsVersion: 'TLS1_2'
     }
   }

   output storageAccountId string = sa.id
   ```
3. Deploy:
   ```bash
   az group create -n rg-bicep-lab -l eastus
   az deployment group what-if -g rg-bicep-lab -f main.bicep
   az deployment group create -g rg-bicep-lab -f main.bicep
   ```
4. Inspect with `az resource list -g rg-bicep-lab -o table`.

### Terraform half (multi-cloud preview)

5. Create `main.tf`:
   ```hcl
   terraform {
     required_providers {
       azurerm = { source = "hashicorp/azurerm", version = "~> 4.0" }
     }
   }
   provider "azurerm" { features {} }

   resource "azurerm_resource_group" "demo" {
     name     = "rg-tf-lab"
     location = "eastus"
   }

   resource "azurerm_storage_account" "demo" {
     name                     = "sttf${substr(md5(azurerm_resource_group.demo.id), 0, 8)}"
     resource_group_name      = azurerm_resource_group.demo.name
     location                 = azurerm_resource_group.demo.location
     account_tier             = "Standard"
     account_replication_type = "LRS"
     https_traffic_only_enabled = true
     min_tls_version          = "TLS1_2"
   }
   ```
6. `terraform init && terraform apply -auto-approve`.
7. Compare developer ergonomics. Both produce the same end-state.
8. Clean up:
   ```bash
   az group delete -n rg-bicep-lab --yes
   terraform destroy -auto-approve
   ```

## Trainer notes

- Show the **deployment history** under an RG — Bicep deployments are visible there with parameters.
- Discussion: "If we're Azure-only, why not Bicep?" — many teams do exactly that.
- Common exam trap: Complete mode **deletes** undeclared resources. Read carefully before answering.

## Next

➡ [Exam preparation](exam-prep.md)
⬅ [Module 18 — Backup and Recovery](18-backup-recovery.md)
