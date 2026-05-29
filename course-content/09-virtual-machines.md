# Module 9 — Virtual Machines

> **AZ-104 domain:** Deploy and manage Azure compute resources (20-25%).

## Why this matters

VMs are the most-tested compute service in AZ-104. Sizing, disks, networking, images — all show up.

## Theory

### VM components

When you create one VM, Azure creates several resources:

```
VM (azurerm_linux_virtual_machine)
├── OS disk          (managed disk)
├── Data disk(s)     (managed disks)
├── NIC              (network interface)
│   └── Public IP    (optional)
│   └── attached to subnet in VNet
│   └── NSG          (often on the NIC or subnet)
└── Boot diagnostics blob storage (optional)
```

Every one of those is independently billed.

### VM sizes (families)

Sizes are grouped by family — the letter prefix indicates intent:

| Family | Use |
|---|---|
| **B** | Burstable. Cheap. Good for dev. (B1s, B2ms) |
| **Dsv5** | General purpose. Most production. |
| **Esv5** | Memory optimized. Databases. |
| **Fsv2** | Compute optimized. Batch/render. |
| **Lsv3** | Storage optimized. Big local SSD. |
| **NCv4 / NDv5** | GPU. ML, HPC. |
| **Mv2** | Huge memory (up to 12 TB). SAP HANA. |
| **Av2** | Entry-level. Cheap but slow. |

Suffixes you'll see:

- `s` = premium storage capable.
- `ms` = constrained vCPUs (good for licensing).
- `v5` = generation (newer is faster, often cheaper per perf).

### Disks

| Type | Use |
|---|---|
| **Standard HDD** | Dev/test. Cheap. |
| **Standard SSD** | Light prod. |
| **Premium SSD v1/v2** | Most prod. v2 is newer + cheaper/faster. |
| **Ultra Disk** | Highest IOPS/throughput. Specific scenarios. |

Disks are **independent resources**. You can detach and re-attach to another VM. Snapshots and images are first-class.

#### Snapshots vs images

- **Snapshot** — point-in-time copy of one disk.
- **Image** — a generalized OS snapshot (run `sysprep` / `waagent -deprovision` first) used to create many VMs.
- **Custom images** sit in a **Compute Gallery** (formerly Shared Image Gallery) for versioning across regions.

### Networking

A VM's NIC sits inside a subnet. The NIC has:
- Private IP (always).
- Public IP (optional; separate resource).
- NSG (optional; can also be on the subnet).

### Images

- Marketplace images (Windows Server 2022, Ubuntu 22.04, Red Hat, SUSE, etc.).
- Custom images from Compute Gallery.
- BYOI: upload a VHD.

### Authentication

- **Linux** — SSH key (preferred) or password.
- **Windows** — username/password; consider Azure AD login + RBAC instead.

### Boot diagnostics + serial console

Always enable. Lets you see the VM's console when it won't boot.

### Spot VMs

Heavily discounted (often 70-90% off) VMs that can be **evicted** when Azure needs the capacity. Good for batch jobs, dev/test, fault-tolerant workloads. Set a max price; Azure evicts if spot exceeds it.

### Analogy: leasing a car

- **VM size** = engine and trim package.
- **OS disk** = the gas tank that came with the car.
- **Data disks** = extra trunks you bolt on.
- **NIC** = license plate + insurance.
- **Public IP** = "private vs public address" — only some lease cars are roadworthy on the highway.
- **Spot VM** = ride-share's surge: cheap to ride, but you might be kicked out at any stop.

## Lab — Create, resize, snapshot, restore

**Goal:** full VM lifecycle.

1. Resource group:
   ```bash
   RG=rg-vm-lab
   az group create -n $RG -l eastus
   ```
2. Create a tiny Linux VM:
   ```bash
   az vm create -g $RG -n vm-demo \
     --image Ubuntu2204 --size Standard_B1s \
     --admin-username azureuser --generate-ssh-keys \
     --public-ip-sku Standard --nsg-rule SSH
   ```
3. Get public IP and SSH in:
   ```bash
   IP=$(az vm show -g $RG -n vm-demo -d --query publicIps -o tsv)
   ssh azureuser@$IP "echo hello; uptime"
   ```
4. Add a data disk:
   ```bash
   az vm disk attach -g $RG --vm-name vm-demo --name data-1 --size-gb 10 --new
   ```
5. Resize the VM:
   ```bash
   az vm deallocate -g $RG -n vm-demo
   az vm resize -g $RG -n vm-demo --size Standard_B2s
   az vm start -g $RG -n vm-demo
   ```
6. Snapshot the OS disk:
   ```bash
   OS_DISK=$(az vm show -g $RG -n vm-demo --query "storageProfile.osDisk.name" -o tsv)
   az snapshot create -g $RG -n snap-osdisk --source $OS_DISK
   ```
7. Restore from snapshot (create a new VM from the snapshot):
   ```bash
   az disk create -g $RG -n restored-osdisk --source snap-osdisk
   az vm create -g $RG -n vm-restored --attach-os-disk restored-osdisk --os-type linux --public-ip-sku Standard
   ```
8. Try a **Spot VM**:
   ```bash
   az vm create -g $RG -n vm-spot --image Ubuntu2204 --size Standard_B1s \
     --admin-username azureuser --generate-ssh-keys \
     --priority Spot --max-price -1 --eviction-policy Deallocate
   ```
9. Inspect the **boot diagnostics** in the portal — confirm serial console works.
10. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the Azure Compute Optimizer recommendations in Azure Advisor — often "you're overpaying."
- Discussion: "Should we use VMs or App Service for a Node.js API?" — App Service if no special OS needs.
- Common exam trap: changing VM size requires deallocate; OS disk swap requires stop.

## Next

➡ [Module 10 — VM Scale Sets and Availability](10-vm-scale-sets-availability.md)
⬅ [Module 8 — Blob, File, Queue, Table](08-blob-file-queue-table.md)
