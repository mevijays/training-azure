# Module 13 — Virtual Networking

> **AZ-104 domain:** Implement and manage virtual networking (15-20%).

## Why this matters

VNets are the foundation. Subnets, IPs, routes, NSGs — everything that touches the network sits on top.

## Theory

### Virtual Network (VNet)

A VNet is a private IP address space within Azure. It's analogous to a VPC in AWS or a network in GCP.

Properties:
- Lives in **one region**.
- Has an **address space** — one or more CIDR blocks (e.g., `10.0.0.0/16`).
- Contains **subnets**.
- Resources in different VNets can communicate via **peering** (next module).

### Subnets

A subnet is a CIDR slice of the VNet:

```
VNet 10.0.0.0/16
├── subnet-web   10.0.1.0/24   (256 addresses)
├── subnet-app   10.0.2.0/24
└── subnet-db    10.0.3.0/24
```

Azure reserves the first 4 and last 1 IP of every subnet (so `/24` gives 251 usable).

### CIDR refresher

| Prefix | Hosts |
|---|---|
| /8 | 16M |
| /16 | 65k |
| /24 | 251 (Azure) |
| /27 | 27 |
| /29 | 3 |

Standard private ranges (RFC 1918): `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`.

### Public vs private IPs

| Type | Behavior |
|---|---|
| **Private IP** | Internal to VNet. Always assigned to NIC. |
| **Public IP** | Internet-reachable. Separate resource. SKUs: Basic (legacy, free if associated, deprecated soon), Standard (zone-redundant). |
| **Static** | IP doesn't change on restart. |
| **Dynamic** | IP can change (private dynamic IPs persist while NIC exists). |

For prod: Standard Public IP, Static.

### Network Interface (NIC)

A NIC has:
- One or more **IP configurations** (each with a private IP, optionally a public IP).
- A reference to a **subnet**.
- Optional **NSG** attached (also can be on the subnet).

### Routes

Azure auto-creates **system routes** for VNet-to-VNet, internet, etc. You can override with **User-Defined Routes (UDRs)** on a route table attached to a subnet.

Common UDR uses:
- Force traffic through a network virtual appliance (NVA) / Azure Firewall.
- Route specific CIDRs to ExpressRoute.

### Service endpoints vs Private endpoints

These let your VNet talk to Azure PaaS (Storage, SQL, Key Vault) without going over the public internet.

| | Service endpoint | Private endpoint |
|---|---|---|
| What it does | VNet → PaaS via Microsoft backbone, identified by source subnet | PaaS gets a private IP **inside** your subnet |
| DNS | Public DNS, public-style hostname | Private DNS zone, hostname resolves to private IP |
| Cost | Free | Charged per endpoint per hour |
| Use | "I want my VMs to reach storage privately" | "I want my storage to be unreachable on public internet" |

**Private endpoints** are the modern best practice.

### DNS basics

- Each VNet has Azure-provided DNS that resolves Azure resources.
- You can use **custom DNS servers** at the VNet level.
- **Azure Private DNS zones** are managed private zones — pair with private endpoints.
- **Azure DNS** (public) hosts public zones.

### Analogy

- **VNet** = a private office floor's network — only employees can use it.
- **Subnet** = a department's row of desks, with its own network switch.
- **NSG** = the receptionist who checks who can knock on which door.
- **Public IP** = the building's mailing address.
- **Private endpoint** = an internal phone extension to a service that's also externally available — you call it without going through the public switchboard.

## Lab — Build a 3-tier VNet

**Goal:** create a VNet with web/app/db subnets and a VM in each.

1. RG + VNet + subnets:
   ```bash
   RG=rg-vnet-lab
   az group create -n $RG -l eastus
   az network vnet create -g $RG -n vnet-3tier --address-prefix 10.10.0.0/16
   az network vnet subnet create -g $RG --vnet-name vnet-3tier -n subnet-web --address-prefix 10.10.1.0/24
   az network vnet subnet create -g $RG --vnet-name vnet-3tier -n subnet-app --address-prefix 10.10.2.0/24
   az network vnet subnet create -g $RG --vnet-name vnet-3tier -n subnet-db  --address-prefix 10.10.3.0/24
   ```
2. Create a VM in each subnet:
   ```bash
   for t in web app db; do
     az vm create -g $RG -n vm-$t --image Ubuntu2204 --size Standard_B1s \
       --vnet-name vnet-3tier --subnet subnet-$t \
       --public-ip-address "" --admin-username azureuser --generate-ssh-keys \
       --nsg-rule NONE
   done
   ```
3. Inspect the topology in the portal: **vnet-3tier → Connected devices**.
4. Test connectivity between VMs (no public IPs — use Bastion or jumpbox):
   ```bash
   # SSH from your jumpbox into vm-web, then:
   ping 10.10.2.4   # vm-app
   ```
5. Try a **Private endpoint** for storage:
   ```bash
   SA=stpe$RANDOM
   az storage account create -n $SA -g $RG -l eastus --sku Standard_LRS \
     --default-action Deny --public-network-access Disabled
   az network private-endpoint create -g $RG -n pe-storage \
     --vnet-name vnet-3tier --subnet subnet-app \
     --private-connection-resource-id $(az storage account show -n $SA -g $RG --query id -o tsv) \
     --group-id blob --connection-name conn-blob
   ```
6. From `vm-app`, `nslookup $SA.blob.core.windows.net` — resolves to the private endpoint's IP.
7. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the **VNet diagram** in the portal — visual reinforcement.
- Discussion: "Why reserve first/last IPs of a subnet?" — broadcast/network address conventions.
- Common exam trap: a subnet *cannot* be smaller than `/29`; the gateway subnet must be `/27` or larger.

## Next

➡ [Module 14 — VNet Peering and DNS](14-vnet-peering-dns.md)
⬅ [Module 12 — Azure Kubernetes Service](12-azure-kubernetes-service.md)
