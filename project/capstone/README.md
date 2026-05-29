# BlueLeaf Bookstore Capstone — Reference Solution

A **working reference solution** for the [BlueLeaf Bookstore capstone](../README.md). Use it to compare against your own attempt, or as a starting point.

> ⚠️ Teaching solution — simplified for free-tier friendliness. Production would add: private endpoints everywhere, customer-managed keys, full RBAC, Front Door Premium, AVS, Defender for Cloud at Premium tier, etc.

## Structure

```
capstone/
├── infra/
│   ├── main.bicep                ← orchestrator
│   ├── modules/
│   │   ├── network.bicep
│   │   ├── data.bicep
│   │   ├── app.bicep
│   │   ├── frontdoor.bicep
│   │   └── observability.bicep
│   ├── dev.parameters.json
│   └── prod.parameters.json
├── apps/
│   ├── web/                      ← sample Node frontend
│   └── api/                      ← sample Node REST API
├── k8s/                          ← manifests if you go AKS instead of App Service
└── .github/workflows/
    └── deploy.yml                ← GitHub Actions CI/CD with OIDC
```

## What it provisions per env

| Resource | Service |
|---|---|
| Resource group | Azure |
| VNet + subnets + NSGs | Azure |
| Storage Account (images) with private endpoint | Azure |
| PostgreSQL Flexible Server with private DNS | Azure |
| Key Vault (DB password, app secrets) | Azure |
| App Service Plan + Web App + API + slots | Azure |
| Azure Front Door + WAF | Azure |
| Log Analytics + Application Insights | Azure |
| Recovery Services Vault | Azure |

## Prerequisites

1. Azure subscription, `az login` works.
2. Azure CLI 2.60+ and the Bicep CLI (`az bicep install`).
3. Free tier OK for dev; expect ~$5-10 for a few hours of testing if you destroy after.

## Quick start (dev env)

```bash
cd infra
az group create -n rg-bluleaf-dev -l eastus
az deployment group what-if \
  -g rg-bluleaf-dev \
  -f main.bicep \
  -p @dev.parameters.json

az deployment group create \
  -g rg-bluleaf-dev \
  -f main.bicep \
  -p @dev.parameters.json

# Inspect
az deployment group show -g rg-bluleaf-dev -n main --query properties.outputs

# Tear down
az group delete -n rg-bluleaf-dev --yes --no-wait
```

## CI/CD

The `.github/workflows/deploy.yml` wires this whole thing into GitHub Actions with OIDC auth (no secrets). See its top-of-file comments for one-time setup.

## Mapping to the capstone phases

| Phase | Where it lives |
|---|---|
| 1. Foundations | `infra/main.bicep` (RGs, tags) |
| 2. Networking | `infra/modules/network.bicep` |
| 3. Data tier | `infra/modules/data.bicep` |
| 4. App tier | `infra/modules/app.bicep` + `apps/{web,api}` |
| 5. Front Door | `infra/modules/frontdoor.bicep` |
| 6. Observability | `infra/modules/observability.bicep` |
| 7. Backup | included in `data.bicep` (PostgreSQL backups) |
| 8. IaC | all Bicep above |
| 9. Validate | `.github/workflows/deploy.yml` runs what-if on PR |

## Cost note

The full prod-ish stack with Front Door + Premium services runs ~$200/month. The defaults here use lower SKUs (~$20-40/day if left running). **Destroy after testing.**

## Where to extend (homework)

- Add AKS as alternative compute (in `k8s/`).
- Add Cosmos DB Mongo API for recommendations.
- Add ASR to a secondary region.
- Add Azure OpenAI for "book recommendation" feature.

## Navigation

- ⬅ [Project description](../README.md)
- ⬅ [Course content](../../course-content/README.md)
- ⬅ [Repo README](../../README.md)
