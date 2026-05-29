# Module 15 — Load Balancer and Application Gateway

> **AZ-104 domain:** Implement and manage virtual networking.

## Why this matters

Spreading traffic across many backends is how cloud apps stay up. Azure has several services that look similar — picking the right one is on the exam.

## Theory

### Azure Load Balancer (Layer 4)

Operates at TCP/UDP level. Knows nothing about HTTP.

- **Public LB** — frontend public IP, backends private. Internet → backend.
- **Internal LB (ILB)** — frontend private IP, backends private. East-west traffic inside VNet.

SKUs: **Standard** (zone-redundant, recommended) vs Basic (legacy).

Components:

- **Frontend IP configuration** — the IP traffic hits.
- **Backend pool** — VMs, NICs, IP addresses, VMSS instances.
- **Health probes** — TCP or HTTP checks to determine "is this backend healthy?".
- **Load balancing rules** — frontend port → backend port, with session persistence options.
- **Inbound NAT rules** — per-instance forwarding (e.g., SSH to a specific VM by port).
- **Outbound rules** — control how backends reach the internet (SNAT).

### Application Gateway (Layer 7)

Speaks HTTP/HTTPS. Smarter than LB — can route by path, host, headers.

Features:

- **Path-based routing** — `/api/*` → API pool, `/images/*` → image pool.
- **Multi-site hosting** — host `app1.com` and `app2.com` on the same Gateway.
- **SSL/TLS termination** — Gateway holds the cert, backends speak HTTP.
- **End-to-end TLS** — re-encrypts to backend.
- **WAF (Web Application Firewall)** — OWASP rules, custom rules.
- **Autoscaling**.

SKU: **WAF_v2** for production.

### Azure Front Door

A global L7 load balancer / CDN / WAF. Sits in front of multiple regions; routes users to the nearest healthy backend.

Use Front Door when you need:
- Global anycast load balancing.
- CDN caching.
- Global WAF.
- Multi-region failover.

### Azure Traffic Manager

DNS-based load balancer. Returns different IPs based on routing method (geographic, priority, weighted, performance, multi-value, subnet).

Best for **non-HTTP** global routing or as a fallback below Front Door.

### Decision table

| Need | Service |
|---|---|
| L4 inside a region | Azure Load Balancer |
| L7 inside a region, with WAF | Application Gateway |
| L7 global with CDN + WAF | Azure Front Door |
| DNS-level global routing | Traffic Manager |
| HTTP scale-to-zero for containers | Container Apps built-in ingress |
| Kubernetes ingress | AGIC or NGINX |

### Health probes — the most-tested detail

- LB and App Gateway both have **health probes**.
- A backend is taken out of rotation when it fails N consecutive probes.
- Probe path/port matters — `/healthz` returning 200 is the convention.

### Analogy

- **Load Balancer** = traffic cop at a tunnel — sends each car to whichever lane has room. Knows nothing about the cargo.
- **Application Gateway** = an airport gate agent who reads your boarding pass and sends you to the right gate.
- **Front Door** = global flight router. Sends you to the regional airport closest to your destination.
- **Traffic Manager** = the phone book — looks up the airport's number; doesn't carry traffic.

## Lab — Public LB in front of two VMs

**Goal:** stand up a Standard public LB across two backend VMs.

1. RG + VNet:
   ```bash
   RG=rg-lb-lab
   az group create -n $RG -l eastus
   az network vnet create -g $RG -n vnet -l eastus --address-prefix 10.0.0.0/16 \
     --subnet-name web --subnet-prefix 10.0.1.0/24
   ```
2. Public IP + LB:
   ```bash
   az network public-ip create -g $RG -n lb-pip --sku Standard --allocation-method Static
   az network lb create -g $RG -n lb-web --sku Standard \
     --public-ip-address lb-pip --frontend-ip-name FE --backend-pool-name BE
   az network lb probe create -g $RG --lb-name lb-web -n http-probe --protocol Http --port 80 --path /
   az network lb rule create -g $RG --lb-name lb-web -n http-rule \
     --protocol Tcp --frontend-ip-name FE --frontend-port 80 \
     --backend-pool-name BE --backend-port 80 --probe-name http-probe
   ```
3. Two backend VMs with nginx:
   ```bash
   for i in 1 2; do
     az vm create -g $RG -n vm-$i --image Ubuntu2204 --size Standard_B1s \
       --vnet-name vnet --subnet web --public-ip-address "" \
       --admin-username azureuser --generate-ssh-keys --nsg-rule NONE
     az vm extension set -g $RG --vm-name vm-$i -n customScript --publisher Microsoft.Azure.Extensions \
       --settings "{\"commandToExecute\":\"apt-get update && apt-get install -y nginx && echo VM-$i > /var/www/html/index.html\"}"
   done
   ```
4. Add NICs to the LB backend pool:
   ```bash
   for i in 1 2; do
     NIC=$(az vm show -g $RG -n vm-$i --query "networkProfile.networkInterfaces[0].id" -o tsv)
     IPCFG=$(az network nic show --ids $NIC --query "ipConfigurations[0].name" -o tsv)
     az network nic ip-config update -g $RG --nic-name $(basename $NIC) -n $IPCFG \
       --lb-name lb-web --lb-address-pools BE
   done
   ```
5. Open NSG rule on subnet (if needed):
   ```bash
   az network nsg create -g $RG -n nsg-web
   az network nsg rule create -g $RG --nsg-name nsg-web -n AllowHttp --priority 100 \
     --access Allow --direction Inbound --protocol Tcp --destination-port-ranges 80
   az network vnet subnet update -g $RG --vnet-name vnet -n web --network-security-group nsg-web
   ```
6. Hit the LB:
   ```bash
   IP=$(az network public-ip show -g $RG -n lb-pip --query ipAddress -o tsv)
   for i in {1..10}; do curl http://$IP/; done   # round-robin between VM-1 and VM-2
   ```
7. **Bonus:** spin up an Application Gateway with WAF in front of one VM. See `terraform/` examples in this repo.
8. Clean up: `az group delete -n $RG --yes`.

## Trainer notes

- Show the LB metrics in Azure Monitor — health probe failures are easy to spot.
- Discussion: "Front Door vs App Gateway?" — App Gateway is regional; Front Door is global. Many architectures use both.
- Common exam trap: Basic LB SKU is being retired. The exam now expects **Standard**.

## Next

➡ [Module 16 — Network Security](16-network-security.md)
⬅ [Module 14 — VNet Peering and DNS](14-vnet-peering-dns.md)
