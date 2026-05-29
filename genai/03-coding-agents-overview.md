# 3 — Coding Agents Overview

A landscape tour of AI coding and admin tools most relevant to Azure engineers in 2026.

## What's an agent?

A **coding/admin agent** is an LLM-driven assistant that can read, write, and run code on your behalf. Compared to a plain chat box, an agent has:

- File-system access (read/write your codebase).
- A shell or tool API (run commands, query Azure, run tests).
- A loop that lets it work for many steps without each step needing input.

That last point — the loop — is what separates **agents** from **autocomplete**.

## The main tools, side by side

### GitHub Copilot

**Vendor:** GitHub (Microsoft) — multiple model backends, including GPT and Claude families.

**Form factor:** IDE plugin (VS Code, JetBrains, Vim), chat panel, code review on GitHub PRs, Copilot Workspace for multi-file planning.

**Strengths for Azure work:**
- Excellent at completing Bicep, ARM JSON, Terraform.
- Suggests `az` CLI commands in your terminal (Copilot for CLI).
- Reviews Azure PRs natively in GitHub.
- Enterprise edition keeps your code out of training.

### Microsoft Copilot in Azure (Azure-specific)

**Vendor:** Microsoft.

**Form factor:** Built into the Azure portal as a chat panel.

**Strengths:**
- "Why is my VM unhealthy?" — reads activity log, metrics, recent changes; gives plain-English diagnosis.
- "Draft a KQL query for failed sign-ins from the last week" — produces working KQL.
- "Create a storage account in the same RG as my prod database" — drafts the CLI + Bicep + portal steps.
- "Explain this resource's cost trend."

Especially good for ops/SRE tasks that span many Azure services.

### Claude Code

**Vendor:** Anthropic.

**Form factor:** CLI in your terminal, plus VS Code/JetBrains integrations and a web version.

**Strengths:**
- Strongest model family for long-context, multi-file edits.
- First-class skills, MCP servers, hooks, and sub-agents for complex workflows.
- Designed agent-first — plans, edits, runs commands, iterates.
- Available where your repo lives.

**For Azure work:** great at multi-resource Bicep refactors, complex KQL, scripting Azure PowerShell.

### Cursor

**Vendor:** Anysphere.

**Form factor:** Fork of VS Code with deep AI integration.

**Strengths:**
- Inline chat (Cmd-K) for fast targeted edits.
- Multi-file "Composer" workflow.
- Cursor Rules let you encode team conventions.

### Google Antigravity

**Vendor:** Google.

**Form factor:** Development environment built around Gemini.

**Strengths:**
- Massive context window (good for big monorepos).
- Tight integration with Google Cloud tools (less Azure-specific).

### Windsurf, Aider, Continue.dev

Other entries in the space — same agent loop, different UX, different ecosystem trade-offs.

## Quick chooser

| If you want… | Pick |
|---|---|
| Inline IDE completion for IaC and scripts | GitHub Copilot |
| Azure portal Q&A and ops automation | Microsoft Copilot in Azure |
| Most capable agent in your terminal | Claude Code |
| Most capable agent in your IDE | Cursor |
| Massive-codebase cross-cutting work | Google Antigravity |
| Open-source / self-hosted | Aider + your own model |

Most Azure-focused teams end up using two: Copilot in Azure for portal work, plus Copilot or Cursor or Claude Code for IaC.

## How an agent helps an Azure admin specifically

1. **"Look at the diagnostic settings across all resources in this subscription. Where are we missing log forwarding to LA?"** — Agent queries Resource Graph + diagnostic settings, returns a punch list.
2. **"Why is this VM's apply failing in our pipeline?"** — Agent reads CI logs, identifies the auth/RBAC error, drafts the role assignment fix.
3. **"Write KQL: top 10 users by failed sign-ins in last 7 days, with risk score."** — Agent produces working KQL against SigninLogs.
4. **"Migrate this ARM JSON to Bicep."** — Agent runs `az bicep decompile` then tidies the output.
5. **"Cost analysis says we're over budget. Look at our top spenders and recommend cuts."** — Agent reads Cost Management, finds underutilized resources, drafts right-sizing suggestions.

## What agents are bad at (still)

- Knowing what's secret. Always review what's pasted into context.
- Knowing your team's preferences without being told. Use rules files.
- Knowing whether an operation is destructive. Always confirm before delete/rotate.
- Strict resource quotas / region availability — they'll suggest things that may not be allowed in your environment.

## Setting up an agent for Azure success

A few files that make agents far more useful in an Azure repo:

1. **`CLAUDE.md` / `.cursorrules` / `AGENTS.md`** at repo root with:
   - Your Azure subscription/management group layout.
   - Naming conventions (CAF).
   - Where state/secrets live.
   - "Don't run destructive `az` commands without explicit confirmation."
2. **README.md** in every module/template with input/output tables.
3. **Pre-commit hooks** running `az bicep build`, `tflint`, `tfsec`, `bicep lint`.
4. **`docs/` folder** with architecture diagrams and ADRs (decisions) — RAG fodder.

## Where this goes next (2026-2027)

- Cloud-resident agents that can `az deployment` in a sandbox and report back.
- Voice/chatops integrations ("Hey Copilot, what changed in prod yesterday?").
- Agents that file Azure support tickets on your behalf and chase them.

## Navigation

- ⬅ [Module 2 — LLMs Explained](02-llms-explained.md)
- ➡ [Module 4 — GenAI in Azure Workflows](04-genai-in-azure.md)
