# AZ-900 — Sample Exam (30 Questions)

Read each question, pick your answer, then click **Answer** to reveal the explanation.

Target: **≥ 21 / 30 (70%)** before attempting the real exam.

---

## Domain 1 — Cloud concepts (9 questions)

### Q1. Which statement best describes the cloud "consumption-based" pricing model?

A. You pay a flat monthly subscription fee regardless of usage
B. You pay only for what you actually use, billed by the second or hour
C. You commit to 3-year reserved capacity
D. You buy hardware up front and depreciate it

<details><summary>Answer</summary>

**Correct: B**

Consumption-based (a.k.a. pay-as-you-go) means usage drives the bill. Reservations (C) are a discount mechanism on top of consumption; A and D describe other models.
</details>

---

### Q2. Which is an example of CapEx?

A. Paying the monthly Azure bill for a VM running in West Europe
B. Buying physical servers and putting them in your own data center
C. Renting an Azure App Service plan for a year
D. Paying per data transfer GB out of Azure

<details><summary>Answer</summary>

**Correct: B**

CapEx = upfront capital purchase you depreciate. A, C, D are operational expenses (OpEx).
</details>

---

### Q3. (Multi-select) Which are characteristics of the cloud? (Choose three.)

A. Scalability
B. Elasticity
C. High availability
D. Lower physical security than on-prem

<details><summary>Answer</summary>

**Correct: A, B, C**

Cloud is generally MORE physically secure than most on-prem data centers; major providers invest heavily in physical security.
</details>

---

### Q4. Match the service model to the example: an organization runs Outlook for email.

A. IaaS
B. PaaS
C. SaaS
D. FaaS

<details><summary>Answer</summary>

**Correct: C**

Outlook (Microsoft 365) is finished software the customer just uses — SaaS.
</details>

---

### Q5. An organization wants to manage the OS but not the hardware. Which model fits?

A. IaaS
B. PaaS
C. SaaS
D. On-premises

<details><summary>Answer</summary>

**Correct: A**

IaaS = customer manages OS + runtime + app; cloud manages the underlying hypervisor and hardware. Azure VMs are IaaS.
</details>

---

### Q6. Which cloud deployment model uses both on-premises and cloud resources, connected together?

A. Public
B. Private
C. Hybrid
D. Multi-cloud

<details><summary>Answer</summary>

**Correct: C**

Hybrid = mix of on-prem and cloud, connected. Multi-cloud means using more than one cloud provider (which may or may not be hybrid).
</details>

---

### Q7. In the shared responsibility model, which item is ALWAYS the customer's responsibility, regardless of IaaS/PaaS/SaaS?

A. Patching the host OS
B. Physical data-center security
C. Identity and access management of users
D. Hypervisor maintenance

<details><summary>Answer</summary>

**Correct: C**

Identities and the data they access remain customer responsibility in every cloud service model. Microsoft handles A, B, D for you.
</details>

---

### Q8. (True/False) Reliability and elasticity are the same thing.

<details><summary>Answer</summary>

**Correct: False**

Reliability = stays up despite failures. Elasticity = automatically scales up AND down based on demand.
</details>

---

### Q9. Which is a primary benefit of cloud scalability?

A. Hardware lasts longer
B. You can handle traffic spikes without manual capacity planning weeks ahead
C. Lower latency to all users globally
D. Less compliance work

<details><summary>Answer</summary>

**Correct: B**

Scalability allows you to scale up (and down) capacity to match demand, often automatically.
</details>

---

## Domain 2 — Azure architecture and services (12 questions)

### Q10. Which is the smallest physical-isolation deployment unit you can target in Azure?

A. Region
B. Availability Zone
C. Region pair
D. Geography

<details><summary>Answer</summary>

**Correct: B**

Availability Zones are physically separate data centers within a region. They give the strongest in-region isolation.
</details>

---

### Q11. Region pairs are used for what?

A. Network peering
B. Failover and paired-region disaster recovery
C. Tenant federation
D. Billing aggregation

<details><summary>Answer</summary>

**Correct: B**

Microsoft pairs regions (e.g., East US ↔ West US) for replicating GRS storage and other DR scenarios. Updates also roll one region at a time across a pair.
</details>

---

### Q12. The correct hierarchy of Azure organization is:

A. Subscription → Management Group → Tenant → Resource Group
B. Tenant → Management Group → Subscription → Resource Group → Resource
C. Resource → Resource Group → Tenant → Subscription
D. Tenant → Subscription → Management Group → Resource Group

<details><summary>Answer</summary>

**Correct: B**

Tenant (Entra ID) at the top, then optional Management Group hierarchy, then Subscription, then Resource Group, then Resource.
</details>

---

### Q13. Which Azure compute service is best for an event-driven, short-lived workload with pay-per-execution billing?

A. Virtual Machines
B. App Service
C. Azure Functions
D. AKS

<details><summary>Answer</summary>

**Correct: C**

Azure Functions on the Consumption plan is event-driven and per-execution priced. App Service is for longer-running web apps; AKS for full Kubernetes; VMs for full OS control.
</details>

---

### Q14. Which Azure service is a managed Kubernetes control plane?

A. Azure Container Instances
B. Azure Container Apps
C. AKS (Azure Kubernetes Service)
D. App Service

<details><summary>Answer</summary>

**Correct: C**

AKS is full managed Kubernetes. Container Apps abstracts K8s away. ACI runs single containers without orchestration.
</details>

---

### Q15. (Multi-select) Which are Azure storage services inside a single storage account? (Choose three.)

A. Blob
B. File
C. SQL Database
D. Queue

<details><summary>Answer</summary>

**Correct: A, B, D**

Blob, File, Queue, Table all live inside a storage account. SQL Database is a separate PaaS service.
</details>

---

### Q16. Which service is Microsoft's identity provider for Azure?

A. Active Directory Domain Services
B. Microsoft Entra ID (formerly Azure AD)
C. ADFS
D. Defender for Identity

<details><summary>Answer</summary>

**Correct: B**

Entra ID is the cloud directory + identity provider. AD DS is the on-prem Windows directory service.
</details>

---

### Q17. (Jan 2026 addition) Which Azure service provides managed access to OpenAI's GPT models?

A. Azure AI Search
B. Azure OpenAI Service
C. Azure Machine Learning
D. Cognitive Services Computer Vision

<details><summary>Answer</summary>

**Correct: B**

Azure OpenAI Service hosts OpenAI models (GPT, DALL-E, Whisper) in Azure regions with enterprise data, network, and compliance controls.
</details>

---

### Q18. (Jan 2026 addition) Azure AI Foundry replaces which earlier-branded offering?

A. Azure Machine Learning Studio Classic
B. Azure AI Studio
C. Cognitive Services
D. Azure DevOps

<details><summary>Answer</summary>

**Correct: B**

Azure AI Foundry is the new unified name for what was previously called Azure AI Studio — the platform for building and deploying GenAI applications.
</details>

---

### Q19. (Jan 2026 addition) Which is NOT one of Microsoft's six Responsible AI principles?

A. Fairness
B. Reliability & safety
C. Cost optimization
D. Inclusiveness

<details><summary>Answer</summary>

**Correct: C**

The six are: Fairness, Reliability & safety, Privacy & security, Inclusiveness, Transparency, Accountability. Cost optimization is a separate well-architected pillar.
</details>

---

### Q20. Which Microsoft Copilot product helps software engineers in their IDE?

A. Copilot in Microsoft 365
B. GitHub Copilot
C. Copilot for Security
D. Copilot in Power Platform

<details><summary>Answer</summary>

**Correct: B**

GitHub Copilot is the developer copilot — IDE plugins for VS Code, JetBrains, Vim, plus PR review on github.com.
</details>

---

### Q21. (True/False) A Resource Group can contain resources from multiple regions.

<details><summary>Answer</summary>

**Correct: True**

The Resource Group itself has a location (metadata only). Resources inside can be in any region.
</details>

---

## Domain 3 — Azure management and governance (9 questions)

### Q22. Which tool lets you compare on-premises spending to equivalent Azure spending?

A. Pricing Calculator
B. TCO Calculator
C. Cost Management + Billing
D. Azure Advisor

<details><summary>Answer</summary>

**Correct: B**

TCO Calculator = on-prem vs cloud comparison. Pricing Calculator = estimate cost of specific Azure resources. Cost Management + Billing = analyze actual spend.
</details>

---

### Q23. Which option provides the biggest discount in exchange for a 1- or 3-year commitment?

A. Pay-as-you-go
B. Spot VMs
C. Reservations / Savings Plans
D. Free tier

<details><summary>Answer</summary>

**Correct: C**

Reservations give 30-60% off in exchange for committing to 1 or 3 years. Spot is also deeply discounted but can be evicted anytime.
</details>

---

### Q24. Spot VMs are best suited for:

A. Production databases
B. Real-time trading systems
C. Fault-tolerant, interruption-tolerant batch jobs
D. Domain controllers

<details><summary>Answer</summary>

**Correct: C**

Spot VMs can be evicted by Azure at any time. Use them for workloads that tolerate interruption — batch processing, dev/test, render farms.
</details>

---

### Q25. (Multi-select) Which Azure tools help with governance? (Choose three.)

A. Azure Policy
B. Azure Locks
C. Azure Bicep
D. Microsoft Entra ID (RBAC)

<details><summary>Answer</summary>

**Correct: A, B, D**

Policy enforces what can exist. Locks prevent accidental modify/delete. RBAC controls who can do what. Bicep is an IaC language, not a governance tool itself.
</details>

---

### Q26. Which lock type prevents resource modification but allows reads?

A. CanNotDelete
B. ReadOnly
C. WriteOnly
D. NoAccess

<details><summary>Answer</summary>

**Correct: B**

`ReadOnly` blocks both modify and delete. `CanNotDelete` blocks only delete. No `WriteOnly` or `NoAccess` lock types exist.
</details>

---

### Q27. Your composite SLA depends on what you stack. Two services each at 99.9% give a composite of approximately:

A. 99.99%
B. 99.9%
C. 99.8%
D. 99.0%

<details><summary>Answer</summary>

**Correct: C**

Composite SLAs multiply: 0.999 × 0.999 = 0.998001 ≈ 99.8%.
</details>

---

### Q28. Where would you find Microsoft's official compliance reports (ISO, SOC 2, HIPAA, etc.)?

A. Azure portal → Help
B. Service Trust Portal
C. Azure Advisor
D. Microsoft Defender for Cloud

<details><summary>Answer</summary>

**Correct: B**

Service Trust Portal (servicetrust.microsoft.com) is the hub for compliance documentation. Defender for Cloud reports your own posture, not Microsoft's.
</details>

---

### Q29. Which service informs you about Microsoft-side outages affecting your resources?

A. Azure Monitor Metrics
B. Azure Service Health
C. Azure Advisor
D. Azure Bastion

<details><summary>Answer</summary>

**Correct: B**

Service Health = personalized view of Azure platform incidents affecting your subscriptions. Monitor Metrics is for your own workloads.
</details>

---

### Q30. (True/False) Tags on a resource group are automatically inherited by all resources inside it.

<details><summary>Answer</summary>

**Correct: False**

By default no — you must explicitly apply tags to each resource, or use an Azure Policy with `modify` / `append` effect to auto-tag.
</details>

---

## Score yourself

| Score | Verdict |
|---|---|
| 27-30 (90%+) | Strong — book the exam |
| 21-26 (70-89%) | Likely to pass — review weak topics |
| 18-20 (60-69%) | More study needed |
| < 18 | Work through course modules 1-3 again |

## Navigation

- ⬅ [Sample exam index](README.md)
- ➡ [AZ-104 sample exam](az-104-exam.md)
- ⬅ [Course content](../course-content/README.md)
