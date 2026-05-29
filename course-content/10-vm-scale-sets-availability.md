# Module 10 — VM Scale Sets and Availability

> **AZ-104 domain:** Deploy and manage Azure compute resources.

## Why this matters

One VM is a single point of failure. **Scale sets** turn a fleet of identical VMs into one resource you can scale up/down on metrics, and across zones for HA.

## Theory

### Availability building blocks

| Construct | Protects against | SLA |
|---|---|---|
| **Single VM with premium SSD** | Disk failure (not host) | 99.9% |
| **Availability Set** | Single rack/PDU failure within a DC | 99.95% |
| **Availability Zone (zonal VMs)** | Whole-DC failure within a region | 99.99% |
| **Multi-region (paired)** | Regional disaster | Composite higher |

### Availability Sets — fault and update domains

- **Fault Domain (FD)** — VMs in different FDs are on different racks (power + network). Default = 3.
- **Update Domain (UD)** — VMs in different UDs are patched at different times. Default = 5.

Putting 5 VMs in one Avail Set: Azure distributes them so an FD failure or an UD reboot doesn't take more than ~20% offline.

### Availability Zones

Zones are independent **physical buildings** in a region. Zonal VMs (`--zone 1` or 2 or 3) protect against entire-DC failures.

Zone-redundant services (some PaaS) replicate across zones automatically.

### VM Scale Sets (VMSS)

A fleet of identical VMs you scale as a unit. Two **orchestration modes**:

| Mode | Use |
|---|---|
| **Uniform** | Identical VMs, very high scale (1000+). Classic VMSS. |
| **Flexible** | Mixed VM sizes/types possible; better integration with single VM features. **Default for new VMSS.** |

### Scaling

| Type | How |
|---|---|
| **Manual** | Set instance count |
| **Scheduled** | Up at 9am, down at 5pm |
| **Metric-based (autoscale)** | CPU > 70% for 5 min → +1; CPU < 30% for 10 min → -1 |
| **Predictive** | Uses ML to scale before the spike |

Always set **min** and **max** instance counts and a **cooldown** to avoid thrashing.

### VMSS networking

The scale set is attached to a subnet. New instances get NICs automatically. Use:

- **Load balancer** in front (Module 15) — distributes traffic.
- **Application Gateway** for HTTP/HTTPS with WAF.

### VMSS upgrade policies

| Policy | Behavior |
|---|---|
| **Manual** | You start the upgrade for each instance |
| **Automatic** | All at once (downtime!) |
| **Rolling** | Batches with health checks between |

### Analogy: a music venue's bouncer count

- **Single VM** = one bouncer at the door. They get sick, the door is unstaffed.
- **Availability Set** = three bouncers in one club, scheduled so they're never all on break.
- **Availability Zones** = three bouncers, each at a different venue location.
- **VM Scale Set with autoscale** = a staffing agency that adds bouncers when the crowd gets big, sends them home when it's quiet.

### Health and self-healing

VMSS can have a **health extension** or **app health probe**. If an instance reports unhealthy, VMSS replaces it automatically.

### Spot VMs in VMSS

You can build cost-optimized fleets using spot instances + a sprinkle of regular instances as a safety net.

## Lab — Build an autoscaling fleet behind a load balancer

**Goal:** create a small VMSS with autoscale rules.

1. Resource group + VNet:
   ```bash
   RG=rg-vmss-lab
   az group create -n $RG -l eastus
   az network vnet create -g $RG -n vnet -l eastus \
     --address-prefix 10.0.0.0/16 --subnet-name web --subnet-prefix 10.0.1.0/24
   ```
2. Create VMSS with Flexible mode, behind a load balancer:
   ```bash
   az vmss create -g $RG -n vmss-web \
     --image Ubuntu2204 --vm-sku Standard_B1s \
     --instance-count 2 --orchestration-mode Flexible \
     --vnet-name vnet --subnet web \
     --upgrade-policy-mode Rolling \
     --admin-username azureuser --generate-ssh-keys \
     --load-balancer lb-web --public-ip-per-vm false
   ```
3. Add a basic web installer via cloud-init (recreate the VMSS with `--custom-data`) or use `az vmss extension set` to install nginx on every instance.
4. Configure autoscale:
   ```bash
   az monitor autoscale create -g $RG --resource vmss-web \
     --resource-type Microsoft.Compute/virtualMachineScaleSets \
     --name vmss-web-autoscale --min-count 2 --max-count 5 --count 2
   az monitor autoscale rule create -g $RG --autoscale-name vmss-web-autoscale \
     --condition "Percentage CPU > 70 avg 5m" --scale out 1
   az monitor autoscale rule create -g $RG --autoscale-name vmss-web-autoscale \
     --condition "Percentage CPU < 30 avg 10m" --scale in 1
   ```
5. Simulate load on an instance:
   ```bash
   # SSH into one instance, run: stress --cpu 1 --timeout 600
   ```
6. Watch the instance count grow in the portal (**vmss-web → Instances**).
7. Stop the stress, watch instances shrink.
8. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the autoscale **history** tab — students learn the cooldown matters.
- Discussion: "When use AVS over zones?" — almost never for new work. Zones are strictly better when available.
- Common exam trap: an Availability Set is at-creation-only — can't add a running VM to one.

## Next

➡ [Module 11 — App Service and Containers](11-app-service-containers.md)
⬅ [Module 9 — Virtual Machines](09-virtual-machines.md)
