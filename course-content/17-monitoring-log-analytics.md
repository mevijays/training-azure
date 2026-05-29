# Module 17 — Monitoring and Log Analytics

> **AZ-104 domain:** Monitor and maintain Azure resources (10-15%).

## Why this matters

"Is it working?" needs an answer. Azure Monitor is the umbrella. Log Analytics is where the logs live. KQL is the query language.

## Theory

### Azure Monitor

The unified monitoring service. Two data types:

| Type | Description | Stored in |
|---|---|---|
| **Metrics** | Numeric, time-series, low-latency | Metric DB |
| **Logs** | Text events, dimensional data | Log Analytics workspace |

### Metrics

- Auto-collected from most resources (no setup).
- Examples: CPU %, network in/out, queue length, request rate.
- Stored ~93 days.
- Query in **Metrics Explorer**.
- Cheap, fast to alert on.

### Logs / Log Analytics

A workspace is a database of structured logs. Log sources include:

- **Activity logs** (subscription-level operations).
- **Diagnostic settings** (resource-level logs and metrics streamed to LA).
- **VM agents** (Linux/Windows logs, perf counters).
- **Application Insights** (app telemetry).
- **Azure Sentinel** (security data — sits on top of LA).

You query logs with **KQL** (Kusto Query Language):

```kusto
AzureActivity
| where TimeGenerated > ago(24h)
| where OperationNameValue contains "delete"
| project TimeGenerated, Caller, ResourceGroup, OperationNameValue
| order by TimeGenerated desc
```

### Diagnostic settings

The bridge from a resource to a log destination. For each resource, you pick:

- **Log categories** (varies per resource type).
- **Destinations**: Log Analytics workspace, Event Hub, Storage Account, partner solutions.

Without diagnostic settings, you get only metrics — not detailed logs.

### Alerts

Components:

- **Scope** — which resources are watched.
- **Condition** — when to fire (metric > threshold, log query result, etc.).
- **Action group** — who/what is notified (email, SMS, webhook, Logic App, ITSM).

Alert types:

- **Metric alerts** — fast, cheap.
- **Log alerts** — based on KQL query results, slower (5+ min query cadence).
- **Activity log alerts** — when something is created/deleted/modified.
- **Smart detection** (App Insights) — ML-based.

### Application Insights

APM for code. Auto-instruments .NET, Java, Node, Python. Tracks:
- Request rate, latency, failure rate.
- Dependencies (calls to DB, other APIs).
- Exceptions with stack traces.
- Custom events and metrics.

### Workbooks, dashboards, and Grafana

- **Workbooks** — parameterized reports backed by KQL.
- **Azure dashboards** — pinned tiles, shareable.
- **Azure Managed Grafana** — Grafana as a service, pulls from Azure Monitor + others.

### Cost

LA is billed by **ingestion volume** (GB/day) and **retention** (>31 days default). Two pricing tiers: Pay-as-you-go and Commitment Tiers. Watch noisy diagnostic settings — they can spike bills fast.

### Analogy

- **Metrics** = your car's dashboard (speed, fuel, RPM). Always there.
- **Logs** = the on-board diagnostic computer — only useful if you plug in and query.
- **Diagnostic settings** = the OBD-II port wiring — without it, the diagnostic tool sees nothing.
- **Alerts** = the dashboard warning lights.
- **App Insights** = an extra dashcam recording everything inside the cabin (your app's internals).

### Common KQL patterns

```kusto
// Top 10 callers in last hour
AzureActivity | where TimeGenerated > ago(1h) | summarize count() by Caller | top 10 by count_

// VMs with low memory
Perf | where TimeGenerated > ago(15m) | where CounterName == "Available MBytes Memory" 
      | summarize avg(CounterValue) by Computer | where avg_CounterValue < 500

// Failed sign-ins
SigninLogs | where TimeGenerated > ago(24h) | where ResultType != 0 | summarize count() by UserPrincipalName, ResultDescription
```

## Lab — Send VM logs to LA, alert on CPU

**Goal:** wire up the full monitoring stack.

1. RG + workspace + VM:
   ```bash
   RG=rg-mon-lab
   az group create -n $RG -l eastus
   az monitor log-analytics workspace create -g $RG -n law-lab -l eastus
   az vm create -g $RG -n vm-mon --image Ubuntu2204 --size Standard_B1s \
     --admin-username azureuser --generate-ssh-keys --nsg-rule SSH
   ```
2. Install Azure Monitor Agent (AMA) — modern way:
   ```bash
   az vm extension set -g $RG --vm-name vm-mon \
     --publisher Microsoft.Azure.Monitor --name AzureMonitorLinuxAgent
   ```
3. Create a Data Collection Rule (DCR) sending syslog + perf to the workspace. Use the portal: **Monitor → Data Collection Rules → Create**.
4. SSH in, generate some load:
   ```bash
   sudo apt-get install -y stress && stress --cpu 1 --timeout 600 &
   ```
5. After 5 min, query the workspace:
   ```kusto
   InsightsMetrics
   | where Origin == "vm.azm.ms"
   | where Name == "UtilizationPercentage"
   | where TimeGenerated > ago(15m)
   | summarize avg(Val) by bin(TimeGenerated, 1m)
   | render timechart
   ```
6. Create an alert on the VM's CPU > 80% for 5 min, notifying your email.
7. Pin a chart to a dashboard.
8. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Spend time on **KQL** — students learning Azure for the first time often have no SQL/KQL exposure.
- Discussion: "Why send everything to LA vs. just metrics?" — metrics are aggregates; logs let you investigate one specific user/request.
- Common exam trap: an LA workspace lives in one region but can ingest from anywhere; export rules can mirror to another region.

## Next

➡ [Module 18 — Backup and Recovery](18-backup-recovery.md)
⬅ [Module 16 — Network Security](16-network-security.md)
