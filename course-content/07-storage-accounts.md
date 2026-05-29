# Module 7 — Storage Accounts

> **AZ-104 domain:** Implement and manage storage (15-20%).

## Why this matters

The storage account is Azure's foundational data primitive — blobs, files, queues, tables all live inside one. Picking the right type/redundancy is a money + reliability decision you can't easily reverse.

## Theory

### What's inside a storage account

Four services share one storage account:

| Service | Use |
|---|---|
| **Blob** | Unstructured objects (files, videos, backups) |
| **File** | SMB/NFS file shares |
| **Queue** | Async messaging |
| **Table** | NoSQL key-value (legacy — prefer Cosmos DB Table API for new work) |

Plus **Disk** storage — not inside the storage account; managed disks are separate.

### Account types

| Type | Use |
|---|---|
| **General-purpose v2 (GPv2)** | Default. Blob/File/Queue/Table. Latest features. |
| **General-purpose v1** | Legacy. Use v2 instead. |
| **BlobStorage** | Legacy blob-only. Use v2. |
| **BlockBlobStorage** | Premium blobs, high IOPS. |
| **FileStorage** | Premium files. |

For 99% of cases: **GPv2**.

### Performance tiers

- **Standard** — HDD-backed, cheap, fine for most workloads.
- **Premium** — SSD-backed, low latency. Required for some specific scenarios (premium files, high-IOPS blobs).

### Access tiers (blob)

| Tier | Read cost | Storage cost | Use |
|---|---|---|---|
| **Hot** | low | high | actively accessed |
| **Cool** | medium | medium | infrequent, ≥30 days |
| **Cold** (newer) | higher | lower | rare, ≥90 days |
| **Archive** | very high (rehydrate first) | very low | backups, compliance, ≥180 days |

You can move blobs between tiers manually or via **lifecycle management policies**.

### Redundancy options

These are about *where* your data is copied.

| Code | Meaning | Failure tolerance |
|---|---|---|
| **LRS** (Locally Redundant) | 3 copies in one DC | Hardware fail |
| **ZRS** (Zone Redundant) | 3 copies across AZs in one region | Whole-DC failure |
| **GRS** (Geo Redundant) | LRS + async copy to paired region | Regional disaster |
| **GZRS** (Geo Zone Redundant) | ZRS + async copy to paired region | Zone fail + regional disaster |
| **RA-GRS / RA-GZRS** | GRS or GZRS + read access to the secondary | Same as above + read after disaster |

Cost goes up as you add redundancy. Pick by data criticality.

### Analogy: storing photos

- **LRS** = three copies on one external drive at home.
- **ZRS** = three drives in three rooms of your house.
- **GRS** = one of those drives is at your sister's house in another city.
- **GZRS** = three drives at home + one at your sister's.
- **RA-GRS** = your sister can read her drive — useful if your house burns down.

### Access keys vs SAS vs Entra ID

How clients authenticate:

| Method | Description |
|---|---|
| **Access keys** | Two keys per account (rotate via Key Vault). Full power; share with caution. |
| **SAS** (Shared Access Signature) | A URL with embedded permissions and expiry. Three types: service SAS, account SAS, user delegation SAS. |
| **Entra ID** | Recommended. RBAC roles like *Storage Blob Data Reader* / *Contributor*. |

For new workloads: **Entra ID + RBAC** beats access keys.

### Networking

By default, storage accounts are reachable on the public internet. Lock down with:

- **Firewall rules** — allow specific IPs or VNet subnets.
- **Service endpoints** — VNet routes to storage stay on the Microsoft backbone.
- **Private endpoints** — storage account gets a private IP inside your VNet (preferred).

### Encryption

All data is encrypted at rest with Microsoft-managed keys by default. You can switch to **customer-managed keys** (CMK) stored in Key Vault for additional control.

In transit: enforce **Secure transfer required (HTTPS only)**.

## Lab — Create a storage account, switch redundancy, test access

**Goal:** experience tiers and access methods.

1. Create an RG and storage account:
   ```bash
   RG=rg-storage-lab
   SA=stlab$RANDOM
   az group create -n $RG -l eastus
   az storage account create -n $SA -g $RG -l eastus \
     --sku Standard_LRS --kind StorageV2 --https-only true \
     --min-tls-version TLS1_2 --allow-blob-public-access false
   ```
2. Create a container and upload a file:
   ```bash
   echo "Hello Azure" > hello.txt
   az storage container create -n samples --account-name $SA --auth-mode login
   az storage blob upload --file hello.txt --container-name samples \
     --name hello.txt --account-name $SA --auth-mode login
   ```
3. Change the blob's access tier:
   ```bash
   az storage blob set-tier --container-name samples --name hello.txt \
     --tier Cool --account-name $SA --auth-mode login
   ```
4. Change redundancy LRS → ZRS:
   ```bash
   az storage account update -n $SA -g $RG --sku Standard_ZRS
   ```
5. Generate a read-only SAS valid for 1 hour:
   ```bash
   END=$(date -u -d "1 hour" '+%Y-%m-%dT%H:%MZ' 2>/dev/null || date -u -v+1H '+%Y-%m-%dT%H:%MZ')
   SAS=$(az storage blob generate-sas --container-name samples --name hello.txt \
     --account-name $SA --permissions r --expiry $END --auth-mode login --as-user -o tsv)
   curl "https://$SA.blob.core.windows.net/samples/hello.txt?$SAS"
   ```
6. Try without SAS — should fail (public access disabled).
7. Grant your user *Storage Blob Data Reader* role:
   ```bash
   USER_ID=$(az ad signed-in-user show --query id -o tsv)
   az role assignment create --assignee $USER_ID --role "Storage Blob Data Reader" \
     --scope $(az storage account show -n $SA -g $RG --query id -o tsv)
   az storage blob download --container-name samples --name hello.txt \
     --account-name $SA --auth-mode login --file out.txt
   ```
8. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the **cost graph** as you change tier/redundancy in the portal.
- Discussion: "Why is Archive cheaper but slow?" — physical tape-like storage; rehydrate is hours.
- Common confusion: SAS is for granting *clients* (browsers, scripts) access without giving them keys; Entra ID + RBAC is for *services* and *users*.

## Next

➡ [Module 8 — Blob, File, Queue, Table](08-blob-file-queue-table.md)
⬅ [Module 6 — Subscriptions and Resource Groups](06-subscriptions-resource-groups.md)
