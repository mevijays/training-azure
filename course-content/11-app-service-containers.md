# Module 11 — App Service and Containers

> **AZ-104 domain:** Deploy and manage Azure compute resources.

## Why this matters

When you don't need a VM, you shouldn't pay for one. App Service and Container Apps run your code without you babysitting an OS.

## Theory

### App Service Plan

An **App Service Plan** is the underlying compute (size + tier). Multiple apps can share one plan.

Tiers:

| Tier | Use |
|---|---|
| **Free / Shared** | Demos, learning. Shared host. |
| **Basic (B-series)** | Dev/test. Dedicated VM. |
| **Standard (S-series)** | Prod. Slots, autoscale, custom domains. |
| **Premium v3 (Pv3)** | High perf, more memory, isolated VMs. |
| **Isolated v2 (Iv2)** | Run inside a VNet (App Service Environment). |

You pay for the plan, not per app.

### Azure Web Apps (App Service)

Managed runtime for web apps and APIs in .NET, Node, Java, Python, PHP, Ruby, or custom Docker containers. You upload code; Azure runs it.

Features:

- **Deployment slots** (Standard+) — separate environments (`staging`, `prod`) with the same app. Swap them atomically. Zero-downtime deploys.
- **Custom domains + free certs** — bring your domain, get a free SSL cert.
- **VNet integration** — outbound traffic via your VNet (private DB access).
- **Auth / Easy Auth** — pre-baked auth with Entra ID / Google / Facebook / etc.
- **Continuous deployment** — from GitHub, Azure DevOps, etc.

### Deployment slots

Analogy: blue/green deployment built in.

```
slot:prod  ← live traffic
slot:staging  ← deploy new version here, smoke test, then SWAP
```

Swap is metadata-only — same VMs serve traffic, slot routing changes. Instant rollback by swapping again.

### Azure Functions

Event-driven, serverless. Pay per execution (Consumption plan) or pre-allocated (Premium).

Triggers: HTTP, Timer, Blob, Queue, Service Bus, Event Grid, Cosmos DB change, etc.

Use Functions when:
- Work fires from events.
- Each invocation is short (~minutes).
- You want zero servers to manage.

### Container Apps

Managed Kubernetes-on-rails. You bring a container image, Azure runs it with:
- KEDA-based autoscaling (including scale-to-zero).
- Ingress.
- Revisions for blue/green.
- Dapr (microservice toolkit) optional.

Use Container Apps when:
- You like containers but don't want raw Kubernetes.
- You want HTTP scale-to-zero.

### Azure Container Instances (ACI)

Single containers, by the second. No orchestration. Good for one-off tasks (run a script in a container; CI build agents).

### Azure Container Registry (ACR)

Private Docker registry. Tiers: Basic, Standard, Premium. Premium adds geo-replication, content trust, private endpoints.

### When to pick what (decision tree)

```
Need full OS / install packages?           → VM
Just web/API code, managed runtime?        → App Service
Event-driven, scale-to-zero?               → Functions
Custom containers but no K8s pain?         → Container Apps
Full Kubernetes API?                       → AKS (Module 12)
Single container, no orchestration?        → Container Instances
```

### Analogy

- **App Service** = renting a furnished apartment. Move your stuff in; landlord (Azure) fixes the plumbing.
- **Functions** = pay-per-use hotel room. Show up, sleep, leave; only billed when you're there.
- **Container Apps** = a co-living building that takes any tenant (container) and handles utilities.
- **AKS** = you own the building. Tenants, plumbing, security — all yours.
- **VM** = your own house. Total control, total responsibility.

## Lab — Deploy a Web App with a slot, then a container

**Goal:** experience App Service slots and a custom container.

1. Create an App Service Plan and Web App:
   ```bash
   RG=rg-app-lab
   az group create -n $RG -l eastus
   az appservice plan create -g $RG -n plan-lab --sku B1 --is-linux
   az webapp create -g $RG -p plan-lab -n weblab$RANDOM --runtime "NODE:20-lts"
   ```
2. Deploy a simple Node.js sample:
   ```bash
   az webapp deployment source config-zip -g $RG -n weblab$RANDOM \
     --src <(curl -L https://github.com/Azure-Samples/nodejs-docs-hello-world/archive/main.zip -o app.zip; echo app.zip)
   ```
   (Easier: from the portal use **Deployment Center → GitHub** for the live sample.)
3. Get the URL and confirm it works.
4. **Create a staging slot** (requires Standard+; upgrade plan first if needed):
   ```bash
   az appservice plan update -g $RG -n plan-lab --sku S1
   az webapp deployment slot create -g $RG -n <your-app> --slot staging
   ```
5. Deploy a different version to `staging`. Visit `https://<your-app>-staging.azurewebsites.net`.
6. **Swap**:
   ```bash
   az webapp deployment slot swap -g $RG -n <your-app> --slot staging --target-slot production
   ```
7. **Try a container Web App** instead:
   ```bash
   az webapp create -g $RG -p plan-lab -n weblabctr$RANDOM \
     --deployment-container-image-name nginxdemos/hello:latest
   ```
8. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the **Deployment Center** + GitHub Actions integration — most students will use this in real jobs.
- Discussion: "When is App Service NOT the right choice?" — strict licensing requirements, custom OS-level processes, very long-running connections, on-prem-only dependencies.
- Common confusion: App Service Plan vs Web App — plan is the rental car, web app is your trip.

## Next

➡ [Module 12 — Azure Kubernetes Service](12-azure-kubernetes-service.md)
⬅ [Module 10 — VM Scale Sets and Availability](10-vm-scale-sets-availability.md)
