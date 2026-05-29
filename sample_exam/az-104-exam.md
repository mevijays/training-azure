# AZ-104 — Sample Exam (55 Questions)

Read each question, pick your answer, then click **Answer** to reveal the explanation.

Target: **≥ 39 / 55 (70%)** before attempting the real exam.

---

## Identity + Governance (12 questions)

### Q1. Which Entra ID object represents an application's identity for accessing Azure resources?

A. User
B. Group
C. Service Principal
D. Tenant

<details><summary>Answer</summary>

**Correct: C**

Service Principals are app identities. Users are humans, Groups are collections, Tenant is the directory itself.
</details>

---

### Q2. (Multi-select) Which are advantages of a Managed Identity over a Service Principal with secret? (Choose two.)

A. No client secret to rotate or leak
B. Faster authentication
C. Lifecycle tied to the resource (system-assigned)
D. Works with non-Azure clouds

<details><summary>Answer</summary>

**Correct: A and C**

MIs eliminate secret management; system-assigned MIs are automatically deleted when their resource is deleted. Speed is comparable; MIs are Azure-specific.
</details>

---

### Q3. Which built-in role grants full control of resources INCLUDING the ability to grant access to others?

A. Reader
B. Contributor
C. Owner
D. User Access Administrator

<details><summary>Answer</summary>

**Correct: C**

Owner = Contributor + ability to assign roles. Contributor alone cannot grant access. User Access Administrator can grant access but not modify resources themselves.
</details>

---

### Q4. RBAC scopes are evaluated from broadest to narrowest. If you grant Owner at the subscription and Reader at one RG, what is the effective access at that RG?

A. Reader (most restrictive wins)
B. Owner (broader scope wins / additive)
C. Neither
D. Contributor

<details><summary>Answer</summary>

**Correct: B**

RBAC is additive — permissions accumulate. The Owner grant at the subscription gives Owner everywhere; you cannot remove via narrower assignments. (Use Deny assignments if you need to subtract.)
</details>

---

### Q5. You need to require an `owner` tag on every newly created resource. What feature enforces this?

A. RBAC role assignment
B. Resource lock
C. Azure Policy
D. Microsoft Defender for Cloud

<details><summary>Answer</summary>

**Correct: C**

Azure Policy with a `Deny` effect on missing tags. RBAC controls *who*; Policy controls *what can exist*.
</details>

---

### Q6. Which Azure Policy effect logs non-compliance without blocking creation?

A. Deny
B. Audit
C. Append
D. Modify

<details><summary>Answer</summary>

**Correct: B**

`Audit` records non-compliant resources in compliance reports but doesn't block. `Deny` blocks.
</details>

---

### Q7. (Multi-select) Which are valid management hierarchy levels? (Choose three.)

A. Tenant
B. Management Group
C. Subscription
D. Department

<details><summary>Answer</summary>

**Correct: A, B, C**

Tenant → Management Group → Subscription → Resource Group → Resource. "Department" is not an Azure concept (you might model departments as MGs or tags).
</details>

---

### Q8. Which lock prevents resource deletion but allows updates?

A. ReadOnly
B. CanNotDelete
C. WriteOnly
D. DeleteOnly

<details><summary>Answer</summary>

**Correct: B**

`CanNotDelete` allows reads and updates; only blocks delete. `ReadOnly` blocks updates too.
</details>

---

### Q9. A subscription is best described as:

A. A billing boundary that contains resource groups
B. A network boundary across regions
C. A user account
D. An Entra ID tenant

<details><summary>Answer</summary>

**Correct: A**

Subscription = billing + quota + permission boundary. One subscription = one bill.
</details>

---

### Q10. PIM (Privileged Identity Management) is used to:

A. Encrypt secrets in Key Vault
B. Provide just-in-time elevation to admin roles
C. Manage network identities for VMs
D. Federate identities across clouds

<details><summary>Answer</summary>

**Correct: B**

PIM enables JIT activation of role assignments — users are "eligible" and activate temporarily, reducing standing admin access.
</details>

---

### Q11. (True/False) Custom RBAC role definitions can be assigned at the subscription or resource-group scope, but their `assignableScopes` must include that scope.

<details><summary>Answer</summary>

**Correct: True**

`assignableScopes` lists where the role can be assigned. The actual assignment must be at a scope in (or under) that list.
</details>

---

### Q12. Which CLI command lists role assignments for the currently signed-in user?

A. `az role definition list`
B. `az role assignment list --assignee $(az ad signed-in-user show --query id -o tsv)`
C. `az ad user list`
D. `az policy assignment list`

<details><summary>Answer</summary>

**Correct: B**

`role assignment list --assignee <objectId>` returns assignments. `role definition list` returns role definitions (templates), not assignments.
</details>

---

## Storage (10 questions)

### Q13. Which storage redundancy option survives an entire region failure?

A. LRS
B. ZRS
C. GRS
D. None of the above

<details><summary>Answer</summary>

**Correct: C**

GRS replicates to a paired region. LRS = single DC, ZRS = across zones in one region.
</details>

---

### Q14. (Multi-select) Which blob access tiers exist? (Choose three.)

A. Hot
B. Cool
C. Cold
D. Frozen

<details><summary>Answer</summary>

**Correct: A, B, C**

The newer Cold tier sits between Cool and Archive. Archive is also valid. "Frozen" is not an Azure tier.
</details>

---

### Q15. For lowest storage cost (highest read cost), choose:

A. Hot
B. Cool
C. Cold
D. Archive

<details><summary>Answer</summary>

**Correct: D**

Archive is cheapest to store but most expensive (and slowest, hours-of-rehydration) to read. Best for compliance backups.
</details>

---

### Q16. Which authentication method is recommended for client apps accessing blob data?

A. Account access keys
B. SAS tokens with short expiry
C. Entra ID + RBAC (e.g., Storage Blob Data Reader)
D. Anonymous public access

<details><summary>Answer</summary>

**Correct: C**

Entra ID + RBAC is the most secure (auditable, rotateable, no shared secret). SAS is acceptable for time-bound client access; access keys are the most powerful and riskiest.
</details>

---

### Q17. You want a storage account reachable only from one specific VNet, with no public access. Use:

A. Service endpoint
B. Private endpoint
C. SAS URL
D. Storage firewall IP allowlist

<details><summary>Answer</summary>

**Correct: B**

Private endpoint gives the storage account a private IP inside your VNet, with public access disabled. Service endpoint is older and still allows public endpoint usage.
</details>

---

### Q18. To enable point-in-time restore for blobs, you must first enable:

A. Soft delete + versioning
B. GRS replication
C. Premium tier
D. Network ACL

<details><summary>Answer</summary>

**Correct: A**

Point-in-time restore requires the prerequisites of blob soft delete + versioning + change feed.
</details>

---

### Q19. Which service mounts as a network drive (SMB/NFS)?

A. Azure Blob
B. Azure Files
C. Azure Disks
D. Azure Queue

<details><summary>Answer</summary>

**Correct: B**

Azure Files = managed file shares mountable over SMB or NFS.
</details>

---

### Q20. (True/False) A storage account name must be globally unique across all Azure.

<details><summary>Answer</summary>

**Correct: True**

Storage account names are used as a subdomain (`<name>.blob.core.windows.net`) — globally unique, lowercase, 3-24 alphanumeric.
</details>

---

### Q21. You need a write-once-read-many (WORM) policy for compliance. Which feature?

A. Soft delete
B. Versioning
C. Immutable storage (legal hold or time-based)
D. Lifecycle policy

<details><summary>Answer</summary>

**Correct: C**

Immutable storage policies prevent modification/deletion for a retention period or until a legal hold is removed.
</details>

---

### Q22. Which command enables HTTPS-only on a storage account via Azure CLI?

A. `az storage account update -n <name> --https-only true`
B. `az storage account update -n <name> --https-traffic-only true`
C. `az storage account update -n <name> --allow-https true`
D. `az storage account update -n <name> --enable-https true`

<details><summary>Answer</summary>

**Correct: A**

`--https-only true` (or `--https-traffic-only` on older CLI) enforces HTTPS.
</details>

---

## Compute (14 questions)

### Q23. Which VM family is most appropriate for a memory-intensive in-memory database?

A. B-series (burstable)
B. D-series (general purpose)
C. E-series (memory optimized)
D. F-series (compute optimized)

<details><summary>Answer</summary>

**Correct: C**

E-series VMs have a higher memory-to-vCPU ratio. M-series is the extreme (12+ TB RAM).
</details>

---

### Q24. To resize a VM with persistent state, you typically need to:

A. Re-create the VM from scratch
B. Deallocate, resize, start
C. Just resize while running
D. Snapshot, restore, swap

<details><summary>Answer</summary>

**Correct: B**

Some size changes require deallocate first. After deallocation, resize and restart. Disks persist.
</details>

---

### Q25. Which provides the highest SLA for a single-VM workload?

A. Availability Set with 3 fault domains
B. Single VM with Premium SSD
C. Availability Zone deployment (zonal VM)
D. Spot VM

<details><summary>Answer</summary>

**Correct: C**

Zone-redundant deployment can give up to 99.99% SLA. Availability Set is 99.95%, single Premium VM is 99.9%, Spot has no SLA.
</details>

---

### Q26. (Multi-select) Which are valid VMSS orchestration modes? (Choose two.)

A. Uniform
B. Flexible
C. Distributed
D. Federated

<details><summary>Answer</summary>

**Correct: A and B**

Uniform = identical VMs at very high scale. Flexible = mixed, default for new VMSS.
</details>

---

### Q27. To autoscale a VMSS on CPU you use:

A. Azure Monitor autoscale rules
B. Azure Policy
C. Application Insights
D. Resource Graph

<details><summary>Answer</summary>

**Correct: A**

Autoscale rules live under Azure Monitor and define add/remove conditions based on metrics like CPU.
</details>

---

### Q28. App Service "deployment slots" are most analogous to:

A. Multiple subscriptions
B. Blue/green deployment with metadata swap
C. AKS namespaces
D. Reserved instances

<details><summary>Answer</summary>

**Correct: B**

Slots are a built-in blue/green pattern. Swap is near-instant because it's a metadata change, not a compute move.
</details>

---

### Q29. Which compute service runs containers with HTTP-driven scale-to-zero, without managing Kubernetes?

A. AKS
B. Azure Container Instances
C. Azure Container Apps
D. App Service

<details><summary>Answer</summary>

**Correct: C**

Container Apps gives KEDA-based scale-to-zero, ingress, and revisions without exposing Kubernetes.
</details>

---

### Q30. Which authentication is recommended for an AKS pod calling Azure SQL?

A. Connection string with password in code
B. Stored secret in Kubernetes Secret object
C. Workload Identity (federated, no secret)
D. SAS token

<details><summary>Answer</summary>

**Correct: C**

Workload Identity gives the pod an Entra ID identity via federated credentials — no secret stored, fully rotatable.
</details>

---

### Q31. To attach an existing ACR to an AKS cluster for pull access, run:

A. `kubectl create secret docker-registry`
B. `az aks update -n <cluster> -g <rg> --attach-acr <acr-name>`
C. `az role assignment create --role AcrPull`
D. `helm install acr-pull`

<details><summary>Answer</summary>

**Correct: B**

`--attach-acr` performs the role assignment automatically and AKS will pull with its kubelet identity. No kubeconfig secrets needed.
</details>

---

### Q32. Which AKS networking mode assigns pod IPs directly from the VNet using an overlay to save IP space?

A. Kubenet
B. Azure CNI
C. Azure CNI Overlay
D. Calico

<details><summary>Answer</summary>

**Correct: C**

Azure CNI Overlay gives nodes VNet IPs but pods get overlay IPs — saves VNet address space. Pure Azure CNI gives every pod a VNet IP.
</details>

---

### Q33. (Multi-select) Which scale Kubernetes Pods, not nodes? (Choose two.)

A. Cluster Autoscaler
B. HPA (Horizontal Pod Autoscaler)
C. KEDA
D. Karpenter

<details><summary>Answer</summary>

**Correct: B and C**

HPA and KEDA scale pods. Cluster Autoscaler and Karpenter scale nodes.
</details>

---

### Q34. (True/False) An Availability Set can be added to an existing running VM.

<details><summary>Answer</summary>

**Correct: False**

Availability Set membership is set at VM creation and cannot be added or changed afterward without recreating the VM.
</details>

---

### Q35. The cheapest way to host a static HTML site on Azure is:

A. VM with nginx
B. App Service Free tier
C. Blob Storage static website + (optional) Front Door / CDN
D. AKS

<details><summary>Answer</summary>

**Correct: C**

Blob's static website hosting is essentially free (pay per GB stored + egress). Azure Static Web Apps is also a great choice for SPAs with GitHub integration.
</details>

---

### Q36. App Service Plan SKU change from B1 to S1 is required to use:

A. Custom domains
B. Deployment slots
C. SSL certificates
D. HTTPS-only

<details><summary>Answer</summary>

**Correct: B**

Deployment slots require Standard tier or higher. Custom domains and SSL are available from Basic.
</details>

---

## Networking (11 questions)

### Q37. Two VNets in the same region need direct private connectivity. The simplest approach is:

A. VPN gateway
B. ExpressRoute
C. VNet peering
D. Service endpoint

<details><summary>Answer</summary>

**Correct: C**

Same-region peering is cheap, fast, and direct. VPN/ExpressRoute are for hybrid (cloud ↔ on-prem). Global peering for cross-region.
</details>

---

### Q38. By default, traffic from spoke A to spoke B in a hub-and-spoke topology:

A. Routes through the hub automatically
B. Is blocked because peering is not transitive
C. Goes over the public internet
D. Uses DNS-based routing

<details><summary>Answer</summary>

**Correct: B**

Peering is non-transitive. To enable spoke-to-spoke through hub, configure UDRs pointing at an NVA/Azure Firewall in the hub.
</details>

---

### Q39. Azure reserves how many IPs per subnet?

A. 0
B. 2
C. 5
D. 10

<details><summary>Answer</summary>

**Correct: C**

Azure reserves the first 4 and last 1 IP of every subnet. A `/24` gives 251 usable.
</details>

---

### Q40. (Multi-select) Which Bastion subnet requirements are correct? (Choose two.)

A. Must be named `AzureBastionSubnet`
B. Must be `/26` or larger
C. Must be in a separate VNet
D. Must have a public IP attached to every host

<details><summary>Answer</summary>

**Correct: A and B**

Exact name and minimum size are required. Bastion lives in the same VNet as the VMs you access; users don't need public IPs.
</details>

---

### Q41. Which Azure resource provides Layer 7 load balancing with WAF inside a region?

A. Azure Load Balancer
B. Application Gateway (WAF SKU)
C. Front Door
D. Traffic Manager

<details><summary>Answer</summary>

**Correct: B**

App Gateway is regional L7 with WAF. Load Balancer is L4. Front Door is global L7. Traffic Manager is DNS-based.
</details>

---

### Q42. For global anycast load balancing with CDN and WAF in front of multiple regions, use:

A. Application Gateway
B. Azure Front Door
C. Internal Load Balancer
D. Traffic Manager

<details><summary>Answer</summary>

**Correct: B**

Front Door = global L7 with CDN + WAF. Traffic Manager just returns DNS records.
</details>

---

### Q43. (True/False) Network Security Group rules with lower priority numbers are evaluated first.

<details><summary>Answer</summary>

**Correct: True**

Lower number = higher priority, evaluated first. Priorities run 100-4096.
</details>

---

### Q44. Which Azure service tag refers to all Microsoft-managed Azure IP ranges?

A. `Internet`
B. `VirtualNetwork`
C. `AzureCloud`
D. `Microsoft.AzureRanges`

<details><summary>Answer</summary>

**Correct: C**

`AzureCloud` covers all Azure ranges. `VirtualNetwork` is your VNet range. `Internet` is everything else.
</details>

---

### Q45. Application Security Groups (ASGs) are used to:

A. Group NICs so you can write NSG rules referencing the group instead of IPs
B. Apply Azure Policy to a group of apps
C. Group resources for RBAC
D. Scale apps automatically

<details><summary>Answer</summary>

**Correct: A**

ASGs let NSG rules reference logical groupings ("App-Web", "App-DB") so you don't manage IP lists as the environment scales.
</details>

---

### Q46. To give a VM internet access without a public IP, you can use:

A. NAT Gateway
B. Azure Firewall with SNAT
C. Default outbound (will be retired)
D. All of the above

<details><summary>Answer</summary>

**Correct: D**

All three work. NAT Gateway is the modern recommended choice for scaled outbound. Default outbound access is being retired in 2025-2026 — plan for NAT Gateway or Firewall.
</details>

---

### Q47. An Azure private DNS zone is best used for:

A. Public DNS records
B. Internal name resolution within and across linked VNets
C. DDoS mitigation
D. CDN routing

<details><summary>Answer</summary>

**Correct: B**

Private DNS zones resolve names only within VNets linked to them. Often paired with private endpoints to make storage/SQL "just work" privately.
</details>

---

## Monitor + Maintain (8 questions)

### Q48. Which Azure Monitor data type is most appropriate for "CPU > 80% for 5 min" alerts?

A. Metric
B. Log
C. Trace
D. Custom event

<details><summary>Answer</summary>

**Correct: A**

Metrics are numeric time-series, low-latency, perfect for threshold alerts. Logs are heavier and queried with KQL.
</details>

---

### Q49. Logs in Log Analytics are queried with:

A. SQL
B. KQL (Kusto Query Language)
C. T-SQL
D. PromQL

<details><summary>Answer</summary>

**Correct: B**

KQL is the query language for Log Analytics, App Insights, and many other Azure services (Sentinel, ADX).
</details>

---

### Q50. To send a VM's logs to Log Analytics, you must enable:

A. Backup
B. Diagnostic settings + Azure Monitor Agent
C. Defender for Cloud
D. ASR replication

<details><summary>Answer</summary>

**Correct: B**

Install the Azure Monitor Agent on the VM, create a Data Collection Rule sending desired sources to a workspace, and ensure diagnostic settings are configured for resource-level logs.
</details>

---

### Q51. (Multi-select) Which destinations can a diagnostic setting send to? (Choose three.)

A. Log Analytics workspace
B. Event Hub
C. Storage account
D. Resource Group

<details><summary>Answer</summary>

**Correct: A, B, C**

Diagnostic settings export to LA, Event Hub (for SIEM forwarding), and Storage (for archival). Resource Group is not a destination.
</details>

---

### Q52. Azure Backup vault is called:

A. Backup Vault
B. Storage Account
C. Recovery Services Vault (for VMs/files)
D. Key Vault

<details><summary>Answer</summary>

**Correct: C**

Recovery Services Vault holds VM, SQL-in-VM, Files backups. Backup Vault is the newer service for Blob/Postgres flexible/Disks. Both are valid depending on the workload.
</details>

---

### Q53. The fundamental difference between Azure Backup and Azure Site Recovery is:

A. ASR is for OS patching; Backup is for data
B. Backup creates periodic recovery points; ASR continuously replicates for failover
C. They are the same product with different names
D. ASR is only for AWS workloads

<details><summary>Answer</summary>

**Correct: B**

Backup = scheduled, low-cost, hours-RPO. ASR = continuous, higher-cost, minutes-RPO, designed for whole-app failover.
</details>

---

### Q54. (True/False) Deleting a Recovery Services Vault with active protected items will succeed silently.

<details><summary>Answer</summary>

**Correct: False**

Azure blocks vault deletion if protected items exist (data-safety design). You must first disable protection on each item, then delete the vault.
</details>

---

### Q55. To deploy resources declaratively in Azure with the friendliest syntax built by Microsoft, use:

A. ARM templates (JSON)
B. Bicep
C. PowerShell scripts
D. Azure CLI scripts

<details><summary>Answer</summary>

**Correct: B**

Bicep is the modern Microsoft DSL that compiles to ARM JSON. Same model, much friendlier syntax. Terraform is also widely used and multi-cloud.
</details>

---

## Score yourself

| Score | Verdict |
|---|---|
| 50-55 (90%+) | Strong — book the exam |
| 39-49 (70-89%) | Likely to pass — review weak topics |
| 33-38 (60-69%) | More study needed |
| < 33 | Work through course modules 4-19 again |

## Navigation

- ⬅ [Sample exam index](README.md)
- ⬅ [AZ-900 sample exam](az-900-exam.md)
- ⬅ [Course content](../course-content/README.md)
- ⬅ [Exam prep guide](../course-content/exam-prep.md)
