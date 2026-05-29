# Module 14 — VNet Peering and DNS

> **AZ-104 domain:** Implement and manage virtual networking.

## Why this matters

One VNet rarely holds everything. Peering connects VNets together; private DNS keeps service discovery clean. The **hub-spoke** topology is on every AZ-104 exam.

## Theory

### VNet Peering

Two VNets connect via a peering. Once peered:
- Traffic stays on the Microsoft backbone (private).
- Resources can talk by **private IP** directly.
- No bandwidth bottleneck (no gateway in the middle).
- Bidirectional — both VNets must accept the peering.

Address spaces **must not overlap** to peer.

Two flavors:

| Type | When |
|---|---|
| **VNet peering** | Same region |
| **Global VNet peering** | Different regions |

### Hub-and-spoke topology

A common pattern: one **hub** VNet for shared services (firewall, DNS, VPN gateway), and many **spoke** VNets for workloads, each peered to the hub.

```
                ┌───────── Hub VNet ─────────┐
                │  Firewall, VPN GW, DNS     │
                └───┬──────┬──────┬──────┬───┘
                    │      │      │      │
                  peer    peer   peer   peer
                    │      │      │      │
              ┌─────▼─┐ ┌──▼───┐ ┌▼────┐ ┌─▼───┐
              │spoke1 │ │spoke2│ │ ...  │ │ ...  │
              └───────┘ └──────┘ └──────┘ └──────┘
```

By default, peering doesn't allow **transit**: spoke1 ↔ hub yes, spoke1 → spoke2 no. To enable spoke-to-spoke through the hub, set **"Use remote gateways"** and **"Allow gateway transit"** on the peering, plus user-defined routes.

### Azure Virtual WAN

For very large topologies (many hubs across regions), Virtual WAN is the managed networking-as-a-service that owns the hubs for you.

### DNS in Azure

#### Azure DNS (public)

Host public zones. You can manage `example.com` records inside Azure DNS instead of GoDaddy / Route 53.

#### Azure Private DNS Zones

A private zone, resolvable only inside linked VNets:

- Zone like `corp.local`.
- Link to one or more VNets.
- Auto-registration optional — VMs in the VNet self-register their hostname.

#### Private DNS + Private Endpoints

When you create a private endpoint, Azure can create matching private DNS zone records automatically (e.g., `privatelink.blob.core.windows.net` → private IP). This is what makes `mystorage.blob.core.windows.net` "just work" privately.

### Hybrid name resolution

Three options to resolve on-prem ↔ Azure DNS:

1. **DNS conditional forwarders** on on-prem DNS server pointing to Azure.
2. **Azure DNS Private Resolver** — managed, sits in your VNet, handles forwarding.
3. **Custom VM-hosted DNS** (e.g., BIND) on a hub VNet VM.

DNS Private Resolver is the modern choice.

### Analogy

- **Peering** = a sidewalk between two office buildings.
- **Global peering** = a flight route between offices in two cities.
- **Hub-and-spoke** = corporate headquarters (hub) with regional offices (spokes); shared services (mailroom, security) live at HQ.
- **Private DNS zone** = the corporate phone directory — only employees see it.

## Lab — Hub-and-spoke with peering and private DNS

**Goal:** build a hub VNet, two spokes, peer them, and demonstrate private DNS.

1. Setup:
   ```bash
   RG=rg-peer-lab
   az group create -n $RG -l eastus
   ```
2. Create hub + two spokes:
   ```bash
   az network vnet create -g $RG -n vnet-hub    --address-prefix 10.0.0.0/16   --subnet-name shared    --subnet-prefix 10.0.0.0/24
   az network vnet create -g $RG -n vnet-spoke1 --address-prefix 10.1.0.0/16   --subnet-name workload  --subnet-prefix 10.1.0.0/24
   az network vnet create -g $RG -n vnet-spoke2 --address-prefix 10.2.0.0/16   --subnet-name workload  --subnet-prefix 10.2.0.0/24
   ```
3. Peer hub ↔ spoke1 and hub ↔ spoke2:
   ```bash
   for s in spoke1 spoke2; do
     az network vnet peering create -g $RG -n hub-to-$s \
       --vnet-name vnet-hub --remote-vnet vnet-$s --allow-vnet-access
     az network vnet peering create -g $RG -n $s-to-hub \
       --vnet-name vnet-$s --remote-vnet vnet-hub --allow-vnet-access
   done
   ```
4. Create a private DNS zone and link to all three:
   ```bash
   az network private-dns zone create -g $RG -n internal.lab
   for v in vnet-hub vnet-spoke1 vnet-spoke2; do
     az network private-dns link vnet create -g $RG -z internal.lab \
       -n link-$v --virtual-network $v --registration-enabled true
   done
   ```
5. Drop a tiny VM in each spoke (private IPs only):
   ```bash
   for v in spoke1 spoke2; do
     az vm create -g $RG -n vm-$v --image Ubuntu2204 --size Standard_B1s \
       --vnet-name vnet-$v --subnet workload --public-ip-address "" \
       --admin-username azureuser --generate-ssh-keys --nsg-rule NONE
   done
   ```
6. Inspect private DNS zone — VMs should have auto-registered (e.g., `vm-spoke1.internal.lab` → `10.1.0.4`).
7. From `vm-spoke1` (via Bastion or jumpbox), `ping vm-spoke2.internal.lab`. Will fail by default — no transit between spokes. Confirms hub-and-spoke default behavior.
8. (Optional) Set up a hub firewall / NVA and UDRs to enable spoke-to-spoke. (Beyond the scope of one lab.)
9. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the **Network Watcher → Topology** view of the peered VNets.
- Discussion: "When to mesh-peer vs hub-and-spoke?" — small N: mesh; large N: hub-and-spoke (saves N² peerings).
- Common exam trap: peering does **not** allow transit by default. Spoke ↔ spoke needs UDR + a forwarder in the hub.

## Next

➡ [Module 15 — Load Balancer and Application Gateway](15-load-balancer-app-gateway.md)
⬅ [Module 13 — Virtual Networking](13-virtual-networking.md)
