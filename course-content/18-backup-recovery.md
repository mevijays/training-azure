# Module 18 — Backup and Recovery

> **AZ-104 domain:** Monitor and maintain Azure resources.

## Why this matters

"Did we have a backup?" should never be a question. Azure Backup and Site Recovery are the answers — and both come up on the exam.

## Theory

### Azure Backup

Managed backup-as-a-service for:

| Workload | Source |
|---|---|
| **Azure VMs** | Snapshot-based |
| **SQL in Azure VM** | Log/full backups |
| **SAP HANA in Azure VM** | Log/full backups |
| **Azure Files** | Snapshots |
| **Azure Blob** | Operational (snapshots) and vaulted (immutable) |
| **PostgreSQL flexible server** | Long-term backups |
| **On-prem files / SQL** | via MARS agent or MABS |

Everything backs up into a **Recovery Services Vault** (RSV) or a **Backup Vault** (newer, for blob/PostgreSQL).

### Vault key concepts

- **Backup policy** — schedule + retention (e.g., daily at 2am, keep 30 days; first of each month for 12 months).
- **Recovery point** — an actual backup version, identified by timestamp.
- **Soft delete** — deleted backups retained 14 days by default — protects against rogue deletes.
- **Immutable vault** — prevents anyone (including admins) from shortening retention or deleting.
- **Multi-user authorization (MUA)** — second admin must approve destructive vault operations.

### VM backup specifics

- First backup is full; subsequent are incremental.
- Restore options:
  - Replace the VM.
  - Create a new VM from the recovery point.
  - Restore individual disks.
  - File-level recovery (mounts an iSCSI target on a recovery host).

### Geo-redundancy

The vault can be GRS (default for RSV) — backups replicated to the paired region. Useful for regional disaster.

### Azure Site Recovery (ASR)

Different from backup — ASR is **disaster recovery via continuous replication**.

| | Backup | ASR |
|---|---|---|
| Frequency | Daily (typical) | Continuous |
| RPO | Hours | Minutes |
| RTO | Hours | Minutes |
| Use | Data loss recovery | Whole-app failover |
| Cost | Storage of recovery points | Replicated storage + compute on failover |

ASR replicates whole VMs (Azure-to-Azure cross region, or on-prem-to-Azure for migrations). Failover = boot the replica in the target region.

### Backup vs ASR — when to use

| Scenario | Use |
|---|---|
| File got corrupted | Backup |
| Region failure, need app up in 10 min | ASR |
| Ransomware encrypted disk | Backup (vaulted, immutable) |
| Migrating on-prem to Azure | ASR (lift-and-shift) |
| Compliance requires immutable backups | Backup + immutable vault |

### Analogy

- **Backup** = photocopies of important documents, filed by date.
- **ASR** = a continuously updated second filing cabinet in another building — open it, walk in, business resumes.

### Recovery hierarchy (cheapest → most expensive)

1. **Soft delete** — retention on accidental deletes.
2. **Snapshots** — point-in-time disk/storage copies.
3. **Azure Backup** — vaulted, policy-driven.
4. **ASR** — continuous replication.
5. **Multi-region active-active** — geo-load balancer + replicated data tier.

## Lab — Back up a VM, restore it

**Goal:** create a recovery services vault, back up a VM, restore.

1. RG + VM + vault:
   ```bash
   RG=rg-backup-lab
   az group create -n $RG -l eastus
   az vm create -g $RG -n vm-bkp --image Ubuntu2204 --size Standard_B1s \
     --admin-username azureuser --generate-ssh-keys --nsg-rule SSH
   az backup vault create -g $RG -n rsv-lab -l eastus
   ```
2. Enable backup with the default policy:
   ```bash
   az backup protection enable-for-vm -g $RG --vault-name rsv-lab \
     --vm vm-bkp --policy-name DefaultPolicy
   ```
3. Trigger an immediate backup:
   ```bash
   az backup protection backup-now -g $RG --vault-name rsv-lab \
     --container-name vm-bkp --item-name vm-bkp \
     --retain-until $(date -u -d "+30 days" +%d-%m-%Y 2>/dev/null || date -u -v+30d +%d-%m-%Y)
   ```
4. Wait for completion (~30-60 min). Watch in the portal under the vault → Backup jobs.
5. List recovery points:
   ```bash
   az backup recoverypoint list -g $RG --vault-name rsv-lab \
     --container-name vm-bkp --item-name vm-bkp --backup-management-type AzureIaasVM -o table
   ```
6. Restore as a new VM (file-level restore is also possible from the portal).
7. Try **Soft Delete recovery**: delete the protected backup via portal, then "Undo Delete".
8. Clean up: `az group delete -n $RG --yes` (will warn about vault — undo backup first, or use `--force` after disabling protection with `az backup protection disable`).

## Trainer notes

- Spend time on **RPO vs RTO** — students confuse these.
  - RPO = how much data you can lose (= backup frequency).
  - RTO = how long until you're back up (= recovery time).
- Discussion: "We have nightly backups; is that enough?" — depends on RPO. If you lose 23 hours of orders nightly, no.
- Common exam trap: deleting a vault with active protected items fails by design (data safety).

## Next

➡ [Module 19 — ARM, Bicep, and IaC](19-arm-bicep.md)
⬅ [Module 17 — Monitoring and Log Analytics](17-monitoring-log-analytics.md)
