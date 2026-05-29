# Capstone Project — Three-Tier Enterprise App on Azure

## Goal

Build a production-shaped 3-tier web app on Azure using everything you've learned in the course. By the end, you'll have a live application, monitored, backed up, and deployed via IaC.

## Scenario

You're the cloud admin for **"BlueLeaf Bookstore"**, a small online bookstore moving from a single on-prem server to Azure. The CEO wants:

- A web frontend that scales with demand.
- A REST API that talks to a database.
- A PostgreSQL database, backed up.
- Customer images on Blob storage with CDN.
- A monitoring dashboard.
- Cost under $200/month for staging.

## Architecture target

```
                      ┌────── Azure Front Door ──────┐
                      │  (global, WAF, CDN)          │
                      └─────┬──────────────┬─────────┘
                            │              │
                  ┌─────────▼──────┐   ┌──▼────────────┐
                  │  App Service   │   │  Blob Storage │
                  │  Web (Node)    │   │  + Static Web │
                  │  + Deploy slots│   │  + Versioning │
                  └─────────┬──────┘   └───────────────┘
                            │
                  ┌─────────▼──────────┐
                  │  App Service       │
                  │  API (Node/Python) │
                  │  VNet integrated   │
                  └─────────┬──────────┘
                            │ Private Endpoint
                  ┌─────────▼──────────────┐
                  │  Azure Database for     │
                  │  PostgreSQL Flexible    │
                  │  (zone-redundant HA)    │
                  └─────────────────────────┘

         Cross-cutting:
         - Key Vault for secrets
         - Log Analytics for logs
         - Azure Backup for the DB and VM (if any)
         - RBAC + Entra ID auth
         - Deployed via Bicep (or Terraform — your choice)
```

## What you'll build, phase by phase

### Phase 1 — Foundations (modules 4, 5, 6)

- Create resource groups: `rg-blueleaf-net`, `rg-blueleaf-app`, `rg-blueleaf-data`, `rg-blueleaf-shared`.
- Apply tagging policy (require `env`, `owner`, `cost_center`).
- Create a custom RBAC role `BookstoreOperator` with permissions to read/restart App Services but not delete them.
- Assign yourself this role at the `rg-blueleaf-app` scope.

### Phase 2 — Networking (modules 13, 14, 16)

- Hub VNet (`10.0.0.0/16`) with subnets: `AzureBastionSubnet`, `firewall`, `shared`.
- Spoke VNet (`10.1.0.0/16`) with subnets: `web`, `api`, `db`.
- Peer hub ↔ spoke.
- NSGs per subnet, ASGs for `web` and `api`.
- Bastion in the hub.

### Phase 3 — Data tier (modules 7, 8, 13)

- Storage account in `rg-blueleaf-data` with private endpoint into the `db` subnet of the spoke.
- Container `book-images` with versioning + lifecycle rule (Hot → Cool after 30 days).
- PostgreSQL Flexible Server with zone-redundant HA, in the `db` subnet via private DNS.
- Key Vault in `rg-blueleaf-shared` with the DB password.

### Phase 4 — App tier (modules 11, 4)

- App Service Plan (P1v3) hosting:
  - `web-blueleaf` — Node/React frontend.
  - `api-blueleaf` — Node/Python REST API. VNet integrated into `api` subnet.
- Deployment slots: `staging` for both apps.
- Managed identity on the API → role on Key Vault (Secrets Reader) and Storage (Blob Data Reader).
- Auto-scale rules on the plan: 1-5 instances based on CPU > 70%.

### Phase 5 — Edge (modules 15)

- Azure Front Door Premium with WAF.
- Routes:
  - `/api/*` → `api-blueleaf` App Service.
  - everything else → `web-blueleaf`.
- Custom domain (or use the `azurefd.net` default).

### Phase 6 — Observability (module 17)

- Log Analytics workspace in `rg-blueleaf-shared`.
- Diagnostic settings on every resource → workspace.
- Application Insights on both App Services.
- Dashboard with: total requests, p95 latency, failure rate, DB CPU, storage egress.
- Alerts on failure rate > 1% and on Front Door WAF blocks > N/min.

### Phase 7 — Backup (module 18)

- Recovery Services Vault for any VM resources.
- PostgreSQL long-term backups.
- Storage account: soft delete + immutable storage on the `book-images` container.

### Phase 8 — IaC (module 19)

- Express **all of the above** in Bicep modules:
  - `modules/network/main.bicep`
  - `modules/app/main.bicep`
  - `modules/data/main.bicep`
  - `modules/observability/main.bicep`
- Root `main.bicep` orchestrates them.
- Optional: provide a Terraform variant in `terraform/` for cross-cloud students.
- CI: a GitHub Actions workflow that runs `az bicep build` + `az deployment what-if` on PR.

### Phase 9 — Validate

- Use **Azure Advisor** to find recommendations; address security ones.
- Run **Microsoft Defender for Cloud** scoring — get the workload to 80+%.
- Stress-test the API with `hey` or `k6`; watch autoscale.
- Force a region failure (turn off the App Service plan) and verify alerts fire.

## Acceptance criteria

- [ ] All resources deployed via Bicep/Terraform; no portal-only changes.
- [ ] No public IPs on the database or storage account.
- [ ] No secrets in Bicep parameter files (all in Key Vault).
- [ ] Backup configured for the database.
- [ ] All resources tagged consistently.
- [ ] Front Door WAF is in Prevention mode for production.
- [ ] Dashboard shows traffic and health at a glance.
- [ ] Monthly cost estimate < $200 for the staging env.

## Stretch goals

- Add an AKS cluster as an alternative compute tier.
- Add a Cosmos DB Mongo API for a recommendation service.
- Set up ASR replication to a second region.
- Add Azure OpenAI for a "book recommendation" feature, with the API calling it via managed identity.
- Implement zero-trust networking with Azure Firewall Premium + TLS inspection.

## Navigation

- ⬅ [Course content](../course-content/README.md)
- ⬅ [Repo README](../README.md)
- 🤖 [GenAI for Azure engineers](../genai/README.md)
