# Module 12 — Azure Kubernetes Service (AKS)

> **AZ-104 domain:** Deploy and manage Azure compute resources.

## Why this matters

AKS is the heavyweight compute service. The exam asks about cluster lifecycle and the AKS-specific parts; you don't need to be a Kubernetes guru, but you must know the basics.

## Theory

### What AKS is

A **managed Kubernetes control plane**. Azure runs the master nodes (etcd, API server, scheduler) for free; you pay for the worker **node pools**.

### Components

```
Cluster
├── Control plane (Microsoft-managed, free)
└── Node pools
    ├── System node pool (CoreDNS, metrics-server, etc.)
    └── User node pool(s) (your workloads)
```

Each node pool is essentially a VMSS under the hood.

### Cluster networking

| Mode | Behavior |
|---|---|
| **Kubenet** (legacy) | Pods get private addresses NAT'd via the node |
| **Azure CNI** | Pods get IPs directly from the VNet — best for VNet integration |
| **Azure CNI Overlay** | Pods on an overlay network; saves IP space |
| **Azure CNI Powered by Cilium** | eBPF dataplane, better perf + policies |

For new clusters, prefer **Azure CNI Overlay** or **Cilium**.

### Authentication

- Cluster auth via **Entra ID + Kubernetes RBAC**.
- Workload auth to Azure services via **Workload Identity** (federated; no secrets).

### Storage in AKS

- **Azure Disks** — ReadWriteOnce volumes, attached to one node.
- **Azure Files** — ReadWriteMany volumes.
- **Azure NetApp Files** — high-performance shared storage.

### Ingress

- **Application Gateway Ingress Controller (AGIC)** — uses App Gateway as the cluster's load balancer + WAF.
- **NGINX Ingress** — community-standard.
- **Web Application Routing** add-on — managed NGINX.

### Cluster upgrade

You don't update Kubernetes versions by yourself for control plane — Azure does. But:

- Upgrade the cluster (control plane).
- Then upgrade each node pool (node image upgrade vs Kubernetes version upgrade).
- Use **auto-upgrade channels** (`patch`, `stable`, `rapid`) for hands-off updates.

### Scaling

- **Manual** — set node count.
- **Cluster Autoscaler** — node count scales with pending pods.
- **Horizontal Pod Autoscaler (HPA)** — pod count scales with CPU/mem/custom metrics.
- **KEDA** — pod scaling on external events (queue depth, Kafka lag) including scale-to-zero.

### Cost optimization

- Use **Spot node pools** for fault-tolerant workloads.
- Use **B-series** for dev clusters.
- Use **Karpenter** (preview in AKS) for just-in-time node provisioning.
- Set **resource requests/limits** on pods — otherwise the cluster autoscaler over-provisions.

### Analogy

- **AKS control plane** = a hotel's front desk (free, Microsoft-staffed).
- **Node pool** = the rooms (you pay for these).
- **Pod** = a guest in a room.
- **Deployment** = a hotel chain's policy ("always have 3 rooms occupied").
- **Service** = the room phone number that always rings the right room.
- **Ingress** = the lobby's main door + signs.

## Lab — Stand up a small cluster, deploy an app

**Goal:** create AKS, deploy a sample, expose with LoadBalancer.

1. Create cluster (small, cheap):
   ```bash
   RG=rg-aks-lab
   az group create -n $RG -l eastus
   az aks create -g $RG -n aks-lab \
     --node-count 1 --node-vm-size Standard_B2s \
     --enable-managed-identity --generate-ssh-keys \
     --network-plugin azure --network-plugin-mode overlay
   ```
2. Get credentials:
   ```bash
   az aks get-credentials -g $RG -n aks-lab
   kubectl get nodes
   ```
3. Deploy a sample:
   ```bash
   kubectl create deployment hello --image=mcr.microsoft.com/azuredocs/aks-helloworld:v1
   kubectl expose deployment hello --type=LoadBalancer --port=80 --target-port=80
   kubectl get svc hello -w   # wait for EXTERNAL-IP
   ```
4. Hit the IP in your browser.
5. Scale up the deployment:
   ```bash
   kubectl scale deployment hello --replicas=3
   ```
6. Enable HPA (if metrics-server is on, which it is by default):
   ```bash
   kubectl autoscale deployment hello --min=1 --max=10 --cpu-percent=50
   ```
7. Try upgrading the cluster (this can take 10+ min — only do if time):
   ```bash
   az aks get-upgrades -g $RG -n aks-lab -o table
   ```
8. Clean up:
   ```bash
   az group delete -n $RG --yes
   ```

> Costs ~$1-2/day while running — don't leave it running overnight.

## Trainer notes

- Show **Workloads / Services** blades in the portal — they mirror `kubectl get pods/svc`.
- Discussion: "AKS or Container Apps?" — if you're going to write YAML and care about CRDs, AKS. If you just want HTTP scale-to-zero, Container Apps.
- Common exam trap: **node pool** vs **VMSS** — node pools *are* VMSS under the hood, but you manage them through `az aks nodepool ...`, not `az vmss ...`.

## Next

➡ [Module 13 — Virtual Networking](13-virtual-networking.md)
⬅ [Module 11 — App Service and Containers](11-app-service-containers.md)
