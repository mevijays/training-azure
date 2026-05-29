# Module 16 — Network Security

> **AZ-104 domain:** Implement and manage virtual networking.

## Why this matters

Networking is also a security boundary. NSGs, firewalls, Bastion, DDoS — knowing when to use which is on the exam.

## Theory

### Network Security Group (NSG)

A stateful firewall on a subnet or NIC. Rules have:

- **Priority** (100-4096; lower = evaluated first).
- **Source** and **Source port range**.
- **Destination** and **Destination port range**.
- **Protocol** (TCP, UDP, ICMP, Any).
- **Action** (Allow / Deny).
- **Direction** (Inbound / Outbound).

Default rules (can't delete, can be overridden):

| Priority | Rule |
|---|---|
| 65000 | Allow VNet ↔ VNet |
| 65001 | Allow Azure LB → backend |
| 65500 | Deny all inbound |
| (similar set for outbound) |

NSGs can be applied at:
- **Subnet level** (one NSG covers all NICs in the subnet).
- **NIC level** (per-VM).

Both apply — traffic must pass both subnet NSG and NIC NSG.

### Service tags

Symbolic representations of IP ranges Microsoft manages: `AzureCloud`, `Storage`, `Sql`, `Internet`, `VirtualNetwork`. Use these in NSG rules instead of hard-coded IPs.

### Application Security Groups (ASG)

Tag-like grouping of NICs. Reference ASGs in NSG rules so you don't have to maintain IP lists:

```
Rule: Allow from ASG-Web to ASG-App on tcp/8080
```

### Azure Firewall

Managed stateful firewall service. Sits in a hub VNet, processes all VNet egress/ingress traffic, and provides:

- **Application rules** (FQDN, URL filtering).
- **Network rules** (5-tuple).
- **NAT rules** (DNAT for inbound).
- **Threat intel** integration.

SKUs: **Basic**, **Standard**, **Premium** (TLS inspection, IDPS).

### Azure Firewall vs NSG

| | NSG | Azure Firewall |
|---|---|---|
| Level | L3/L4 | L3-L7 |
| Scope | Subnet/NIC | VNet (centralized) |
| FQDN filtering | No | Yes |
| TLS inspection | No | Premium only |
| Cost | Free | Hourly |
| Use | Per-tier rules | Hub egress/ingress control |

You typically use **both** — NSGs for fine-grained per-tier rules + Firewall for centralized egress filtering.

### Azure Bastion

Browser-based SSH/RDP into VMs without public IPs. Sits in `AzureBastionSubnet` (must be `/26` or larger, named exactly).

### Azure DDoS Protection

Two tiers:

- **Basic** — automatic, free. Always on for public IPs.
- **Standard** (Network Protection / IP Protection plans) — advanced, telemetry, mitigation reports, SLA.

### Just-in-Time (JIT) VM Access

Part of Defender for Cloud. NSGs default-deny VM management ports; users request access for a window; ports open temporarily.

### Private Link / Private Endpoint (recap)

Brings PaaS into your VNet at a private IP. Eliminates public exposure for storage/SQL/Key Vault/etc.

### Analogy

- **NSG** = the door lock + receptionist of each office (per-floor or per-room).
- **Azure Firewall** = the building's main security checkpoint that everyone passes through.
- **Bastion** = secure visitor entrance — no street access, must go through reception.
- **Service tags** = labeled key categories ("all Microsoft buildings", "all employee buildings") so you don't list them by address.
- **ASGs** = staff colored badges; you make rules per badge color rather than per person.

## Lab — NSGs, ASGs, and Bastion

**Goal:** lock down a VM, then access it via Bastion.

1. Setup:
   ```bash
   RG=rg-netsec-lab
   az group create -n $RG -l eastus
   az network vnet create -g $RG -n vnet --address-prefix 10.0.0.0/16 \
     --subnet-name workload --subnet-prefix 10.0.1.0/24
   ```
2. Bastion subnet (must be exactly named):
   ```bash
   az network vnet subnet create -g $RG --vnet-name vnet -n AzureBastionSubnet --address-prefix 10.0.2.0/26
   az network public-ip create -g $RG -n bastion-pip --sku Standard
   az network bastion create -g $RG -n bastion-lab --public-ip-address bastion-pip --vnet-name vnet --sku Basic
   ```
3. NSG + ASG:
   ```bash
   az network asg create -g $RG -n asg-web
   az network nsg create -g $RG -n nsg-workload

   # Allow SSH from Bastion only (service tag)
   az network nsg rule create -g $RG --nsg-name nsg-workload -n AllowBastionSSH --priority 100 \
     --access Allow --direction Inbound --protocol Tcp --destination-port-ranges 22 \
     --source-address-prefixes VirtualNetwork

   # Allow HTTP from internet to ASG-web
   az network nsg rule create -g $RG --nsg-name nsg-workload -n AllowHttpToWeb --priority 110 \
     --access Allow --direction Inbound --protocol Tcp --destination-port-ranges 80 \
     --destination-asgs asg-web --source-address-prefixes Internet

   az network vnet subnet update -g $RG --vnet-name vnet -n workload --network-security-group nsg-workload
   ```
4. Create a VM in the workload subnet, assign to ASG:
   ```bash
   az vm create -g $RG -n vm-web --image Ubuntu2204 --size Standard_B1s \
     --vnet-name vnet --subnet workload --public-ip-address "" \
     --admin-username azureuser --generate-ssh-keys --nsg-rule NONE
   NIC=$(az vm show -g $RG -n vm-web --query "networkProfile.networkInterfaces[0].id" -o tsv | xargs basename)
   IPCFG=$(az network nic show -g $RG -n $NIC --query "ipConfigurations[0].name" -o tsv)
   az network nic ip-config update -g $RG --nic-name $NIC -n $IPCFG --application-security-groups asg-web
   ```
5. Try **Connect → Bastion → SSH** from the portal. Should work without any public IP on the VM.
6. Test the NSG by trying to SSH from the internet → fails.
7. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show **Network Watcher → NSG Flow Logs** to see traffic patterns.
- Discussion: "Why use ASGs over IP-based rules?" — IPs change; ASG membership is stable as you scale.
- Common exam trap: Bastion subnet **must** be named `AzureBastionSubnet`, exact case, `/26` or larger.

## Next

➡ [Module 17 — Monitoring and Log Analytics](17-monitoring-log-analytics.md)
⬅ [Module 15 — Load Balancer and Application Gateway](15-load-balancer-app-gateway.md)
