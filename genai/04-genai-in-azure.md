# 4 — GenAI in Azure Workflows

How to use GenAI day-to-day as an Azure admin or engineer, with concrete examples.

## Use case 1 — Drafting Bicep / ARM / Terraform

**Prompt to your agent:**

> Read `modules/network/main.bicep`. Notice the conventions: parameter naming, `@allowed` decorators, `@description` on every param, the use of `uniqueString(resourceGroup().id)` for derived names. Create `modules/storage/main.bicep` for a Storage Account v2 with the same conventions. Take params `name`, `location`, `sku`, `tags`. Output `id`, `name`, `primaryEndpoints`.

What you do next: review for SKU validity, default values, and whether private endpoint integration is needed.

## Use case 2 — Writing KQL

KQL is notoriously fiddly. Agents are great at it.

**Prompt:**

> Write a KQL query against the `AzureActivity` table that returns the top 10 callers (by count) who performed `Microsoft.Compute/virtualMachines/delete` operations in the last 30 days, grouped by subscription. Include the timestamp of their most recent delete.

You get:

```kusto
AzureActivity
| where TimeGenerated > ago(30d)
| where OperationNameValue == "Microsoft.Compute/virtualMachines/delete"
| summarize DeleteCount = count(), LastDelete = max(TimeGenerated) by Caller, SubscriptionId
| top 10 by DeleteCount
```

Run it, refine the prompt, iterate.

## Use case 3 — Diagnosing a sick resource

**Prompt to Microsoft Copilot in Azure (in the portal):**

> The VM `vm-web-prod-eus-001` shows as unhealthy in the dashboard. Look at activity logs, metrics, recent changes, and tell me what's likely wrong.

Copilot in Azure correlates across services and gives you a plain-English summary like "CPU spiked to 100% 20 min ago, coincides with deploy from pipeline run #237, suggest checking application logs."

## Use case 4 — Cost optimization

**Prompt:**

> Pull this month's cost data via the Cost Management API. Identify the top 10 most expensive resources. For each, suggest one specific right-sizing action (e.g., "downsize from D8s_v5 to D4s_v5", "delete unattached disk", "move to Cool tier"). Don't recommend deletion of anything in `prod`.

The agent can call the API (via your CLI or its tools) and produce an actionable list.

## Use case 5 — Migrating ARM JSON to Bicep

```bash
az bicep decompile --file old-template.json
```

The output is rough. Hand it to the agent:

> Clean up `old-template.bicep`. Replace `[concat(...)]` style with string interpolation. Move repeated values to params with defaults. Add `@description` decorators. Add `@allowed` where appropriate.

Far less tedious than doing it by hand.

## Use case 6 — Writing PowerShell / Az CLI scripts

**Prompt:**

> Write an Az CLI script that:
> 1. Lists all storage accounts in subscription X.
> 2. For each, checks if HTTPS-only is enabled.
> 3. For any that isn't, prints a warning and (with a `--fix` flag) enables it.
> Include proper error handling and a confirmation prompt before changes.

You'll get a usable script. Always read it before running.

## Use case 7 — Onboarding a new team member

Put a `CLAUDE.md` or `AGENTS.md` at your repo root:

```
# Repo conventions
- Naming: <type>-<workload>-<env>-<region>, e.g. vm-web-prod-eus.
- Tags required: env, owner, cost_center, managed_by.
- Secrets always in Key Vault; never in tfvars / Bicep param files.
- All resources via Bicep modules in `modules/`; no portal-only changes.
- Pipelines in `.github/workflows/`. Each env has its own workflow.
- State for Terraform lives in HCP Terraform org `our-org`.

# Common runbooks
- Adding a new App Service: see modules/app/README.md.
- Onboarding a region: see docs/runbooks/new-region.md.
```

Then any agent (Claude Code, Cursor, Copilot in agent mode) picks up these conventions automatically. A new engineer can ask "How do I add a new resource group?" and get an answer that matches the team's actual standards.

## Use case 8 — Building with Azure OpenAI

If you're going beyond *using* AI tools to *building* AI features:

- **Deploy a model** in Azure OpenAI (e.g., GPT-4o).
- **Test in the Chat Playground** in Azure AI Foundry.
- Call from your app via the OpenAI SDK pointed at your Azure endpoint.
- Pair with **Azure AI Search** for RAG over internal documents.
- Use **Managed Identity** + RBAC so your app never holds an API key.

Recommended starting flow:
1. Get access (Azure OpenAI requires application approval).
2. Pick a region with model availability (East US, Sweden Central, etc.).
3. Create an Azure OpenAI resource.
4. Deploy a model.
5. Try the Playground.
6. Add a system prompt + RAG.
7. Apply content filters and a privacy review.
8. Ship.

## Setting up agents for success in Azure repos

A short checklist:

1. **`CLAUDE.md`** or equivalent at repo root with org-specific conventions.
2. **README.md** in every Bicep module with input/output tables.
3. **Pre-commit hooks** running `az bicep build`, `bicep lint`, `tflint`, `tfsec`.
4. **`docs/`** with architecture diagrams (Mermaid is great — agents read it).
5. **ADRs** (`docs/decisions/`) — agents reference your past decisions when proposing new ones.

## What NOT to do

- **Don't blindly run** an agent-suggested `az resource delete`. Always read first.
- **Don't paste secrets** into a chat agent — even Azure Copilot. Use Key Vault references.
- **Don't let the agent edit prod state** without a human in the loop. Reviews matter.
- **Don't trust an agent's claim about quotas / SKU availability** in your region — verify.

## A worked example

```
You: Our prod App Service is throwing 500s. Look at the App Insights data,
     the activity log, and the recent deploys.

Agent: Queries App Insights — exceptions spiked 4x at 14:32 UTC. Activity log
       shows the App Service was restarted at 14:30 via a deployment from
       slot swap (pipeline run #481, commit abc1234). Reading the commit:
       it added a new dependency `pg-promise@11` but the package-lock.json
       wasn't updated. App is crashing on require().
       Recommendation: roll back the swap, fix the lock file, re-deploy.

You: Do the rollback.

Agent: Confirms it'll execute `az webapp deployment slot swap -g ... 
       --slot production --target-slot staging`. Waits for your confirmation.

You: Yes.

Agent: Runs the swap. Verifies 500s drop in App Insights over the next 2 min.
       Reports done.
```

That's the agent loop in action.

## Navigation

- ⬅ [Module 3 — Coding Agents Overview](03-coding-agents-overview.md)
- ⬅ [GenAI index](README.md)
- 🎯 [Capstone project](../project/README.md)
- 📚 [Course content](../course-content/README.md)
