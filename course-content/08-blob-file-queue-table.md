# Module 8 — Blob, File, Queue, Table

> **AZ-104 domain:** Implement and manage storage.

## Why this matters

These are the four services *inside* a storage account. Each has its own quirks, and the exam tests when to pick which.

## Theory

### Azure Blob Storage

Object storage for unstructured data. Three blob types:

| Type | Use |
|---|---|
| **Block blobs** | Files (default). Up to ~190 TiB. |
| **Append blobs** | Logs (append-only). |
| **Page blobs** | VM disks (random read/write). |

Organization: storage account → containers → blobs. Containers are like top-level folders; blob names can include `/` for virtual folder hierarchies.

Lifecycle management policies move blobs between tiers (Hot → Cool → Archive → Delete) based on age or last access.

Versioning, soft delete, and immutable storage protect against accidents and ransomware.

#### Static website hosting

Blob can host a static site at `https://<account>.z<n>.web.core.windows.net/` — no web server needed. Pair with Azure Front Door for a custom domain + CDN.

### Azure Files

Managed SMB / NFS file shares. Mount on Windows, Linux, macOS, AKS.

- **Standard tier** — HDD, transaction-priced.
- **Premium tier** — SSD, in a `FileStorage` account.

Use cases:
- Lift-and-shift apps that need a network drive
- Shared config across VMs
- AKS persistent volumes (Azure Files CSI driver)

**Azure File Sync** lets you cache cloud file shares on Windows Servers — turning Azure Files into a multi-site share with central tiering.

### Azure Queue Storage

Simple FIFO-ish messaging. Up to 64 KB per message, no order guarantee under load.

Use cases:
- Decoupling producers from consumers
- Worker job queues

For modern apps: prefer **Service Bus** (queues + topics + sessions + dead-lettering) or **Event Grid** / **Event Hubs** — Queue Storage is the simple, cheap option.

### Azure Table Storage

NoSQL key-value store. Schemaless rows with `PartitionKey` + `RowKey`. Cheap, fast, primitive.

For new work, Microsoft recommends **Cosmos DB Table API** — same model, multi-region replication, much better SLA.

### Analogy

| Service | Real-world equivalent |
|---|---|
| Blob | A giant warehouse of boxes, each with a unique label |
| File | A shared network drive on the office wall |
| Queue | A to-do tray on someone's desk |
| Table | A spreadsheet you can query by row key |

### Comparison cheat sheet

| Need | Service |
|---|---|
| Static website | Blob (or App Service / Static Web Apps) |
| Daily DB backups | Blob, Cool/Archive tier |
| Lift-and-shift file share | Files |
| Cache cloud files on-prem | Files + File Sync |
| Async job queue | Queue (simple) or Service Bus (advanced) |
| Massive event stream | Event Hubs |
| Pub/sub with filters | Service Bus topics or Event Grid |
| K/V data, < 5 TB | Table (or Cosmos DB Table API) |
| K/V data, multi-region | Cosmos DB |

### Data protection features (blob)

- **Soft delete** — recover blobs/containers/accounts deleted within retention window (1-365 days).
- **Versioning** — every write creates a new version of the blob.
- **Point-in-time restore** — go back to a state from N days ago.
- **Immutable storage** (WORM) — Legal Hold or Time-based Retention. Required for compliance (SEC 17a-4, FINRA).
- **Object replication** — async cross-account copy.

## Lab — Tour all four services

**Goal:** create one of each and use it.

1. Setup:
   ```bash
   RG=rg-services-lab
   SA=stsvc$RANDOM
   az group create -n $RG -l eastus
   az storage account create -n $SA -g $RG -l eastus --sku Standard_LRS --kind StorageV2
   ```
2. **Blob**:
   ```bash
   az storage container create -n images --account-name $SA --auth-mode login
   echo "fake-image" > photo.png
   az storage blob upload -f photo.png --container-name images --name vacation/photo.png \
     --account-name $SA --auth-mode login
   az storage blob list --container-name images --account-name $SA --auth-mode login -o table
   ```
3. **File**:
   ```bash
   az storage share-rm create --storage-account $SA -g $RG --name shared --quota 5
   az storage file upload --share-name shared --source photo.png --account-name $SA --auth-mode login
   ```
   In Linux, mount it (requires SMB 3.1.1):
   ```bash
   # See portal "Connect" blade on the share for the platform-specific command
   ```
4. **Queue**:
   ```bash
   az storage queue create --name jobs --account-name $SA --auth-mode login
   az storage message put --queue-name jobs --content "Hello queue" --account-name $SA --auth-mode login
   az storage message peek --queue-name jobs --account-name $SA --auth-mode login
   ```
5. **Table**:
   ```bash
   az storage table create --name customers --account-name $SA --auth-mode login
   az storage entity insert --table-name customers --account-name $SA --auth-mode login \
     --entity PartitionKey=US RowKey=001 Name=Alice
   az storage entity query --table-name customers --account-name $SA --auth-mode login
   ```
6. Enable **blob versioning + soft delete** on the storage account:
   ```bash
   az storage account blob-service-properties update -n $SA -g $RG \
     --enable-versioning true --enable-delete-retention true --delete-retention-days 7
   ```
7. Test soft delete: overwrite `photo.png` then list versions in the portal.
8. **Static website**:
   ```bash
   az storage blob service-properties update --account-name $SA --auth-mode login \
     --static-website --index-document index.html --404-document 404.html
   echo "<h1>Hello from Azure</h1>" > index.html
   az storage blob upload -f index.html -c \$web -n index.html --account-name $SA --auth-mode login
   # Visit https://$SA.z13.web.core.windows.net/ (URL depends on region)
   ```
9. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the cost difference between hot blob vs Azure Files vs Cosmos DB for the same workload.
- Discussion: "When is Queue Storage acceptable vs needing Service Bus?" — Queue is fine for fire-and-forget; Service Bus for ordering, dead-lettering, transactions.
- Common confusion: blob `containers` are flat — folder structure is just naming convention. There's no `mkdir`.

## Next

➡ [Module 9 — Virtual Machines](09-virtual-machines.md)
⬅ [Module 7 — Storage Accounts](07-storage-accounts.md)
