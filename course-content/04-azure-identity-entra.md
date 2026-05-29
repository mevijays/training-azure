# Module 4 — Azure Identity (Microsoft Entra ID)

> **AZ-104 domain:** Manage Azure identities and governance (20-25%).

## Why this matters

Every Azure action — clicking, deploying, billing — happens *as someone*. Identity is the foundation. Get this wrong and you either lock yourself out or give the world admin.

## Theory

### Microsoft Entra ID (formerly Azure AD)

Entra ID is Microsoft's cloud identity service. It's:

- A **directory** of users, groups, devices.
- An **authentication** service (SSO, MFA, conditional access).
- An **authorization** issuer (tokens that Azure RBAC consumes).

Each Azure subscription is linked to exactly one Entra **tenant**.

### Analogy: a corporate building's security desk

- **Tenant** = the building.
- **Users** = employees with badges.
- **Groups** = teams (HR, Engineering) — easier to manage than per-employee permissions.
- **Roles** = who's allowed in which rooms.
- **Conditional Access** = the badge reader: "I'll only let you in from approved devices, and ask for MFA from suspicious locations."
- **Guest users** = visitors with temporary badges.

### Identity types

| Type | Use |
|---|---|
| **User** | Internal employee. Member type = "Member". |
| **Guest user** | External collaborator (B2B). Member type = "Guest". |
| **Group** | Collection of users (and possibly other groups). |
| **Service Principal (SP)** | An identity for an app/service. |
| **Managed Identity** | Like an SP, but Azure manages the credentials for you. |
| **Device** | A laptop, phone, etc., registered with Entra. |

### Service Principals vs Managed Identities

You'll see both — and the exam asks the difference.

- **Service Principal** — a security object for an application. You create it; you manage its secret/cert.
- **Managed Identity** — an SP that Azure creates and rotates for you. Two flavors:
  - **System-assigned** — tied to a single resource's lifecycle (delete the VM, the identity goes).
  - **User-assigned** — standalone, can be attached to many resources.

**Use Managed Identity whenever you can** — no secret rotation, no credential leak risk.

### Groups

Two membership types:

- **Assigned** — you add members by hand.
- **Dynamic** — membership based on rules (e.g., `department = "Engineering"`).

Use dynamic groups + RBAC to drive permissions from HR data.

### Authentication features

- **MFA** (Multi-Factor Authentication) — combine something you know (password) + have (phone) + are (biometric).
- **Self-Service Password Reset (SSPR)** — users reset their own password.
- **Passwordless** — FIDO2 keys, Microsoft Authenticator phone sign-in.
- **Conditional Access** — policies that grant/block/require-MFA based on user, app, device, location, risk.
- **Identity Protection** — risk detections (impossible travel, leaked credentials).

### SSO and Federation

- **SSO** — log in once, access many apps.
- **Federation** — Entra ID is the identity provider (IdP) for third-party apps (Salesforce, Workday, etc.).

### Editions (briefly)

- **Free** — directory, basic security.
- **P1** — Conditional Access, dynamic groups, MFA for everyone.
- **P2** — Identity Protection, PIM (Privileged Identity Management).

### Privileged Identity Management (PIM)

JIT (just-in-time) elevation. Users have *eligible* role assignments; activate temporarily when needed. Reduces standing admin.

## Lab — Users, groups, guest invite, and managed identity

**Goal:** touch each identity type once.

1. **Portal → Microsoft Entra ID → Users → New user**:
   - Create internal user `alice@<yourdomain>.onmicrosoft.com`. Note password.
2. **Groups → New group**:
   - Name: `engineering`
   - Type: Security
   - Members: alice
3. Invite a guest (use a second email you control):
   - **Users → New guest user → Invite user**.
4. **Service Principal** via CLI:
   ```bash
   az ad sp create-for-rbac --name "sp-lab" --role Reader --scopes /subscriptions/<sub-id>
   ```
   Note the JSON output — **this is the only time you see the secret**.
5. **System-assigned Managed Identity** on a new VM:
   ```bash
   az group create -n rg-id-lab -l eastus
   az vm create -g rg-id-lab -n vm-mi --image Ubuntu2204 \
     --admin-username azureuser --generate-ssh-keys \
     --assign-identity --size Standard_B1s
   ```
6. Grant the VM's MI permission to read its RG:
   ```bash
   PRINCIPAL_ID=$(az vm identity show -g rg-id-lab -n vm-mi --query principalId -o tsv)
   az role assignment create --assignee $PRINCIPAL_ID --role Reader \
     --scope $(az group show -n rg-id-lab --query id -o tsv)
   ```
7. SSH into the VM. From inside the VM, hit the IMDS endpoint to get a token:
   ```bash
   curl 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fmanagement.azure.com%2F' \
     -H 'Metadata: true'
   ```
   The token works as that managed identity — no secrets stored on disk.
8. Clean up: `az group delete -n rg-id-lab --yes`.

## Trainer notes

- Show the difference in `az login` output between a user, SP, and MI.
- Common confusion: tenant ≠ subscription ≠ resource group. Draw the hierarchy.
- Pop quiz: "Which is more secure for a VM calling another Azure service — secret in env var or managed identity?" (MI.)

## Next

➡ [Module 5 — RBAC, Policies, Governance](05-rbac-policies-governance.md)
⬅ [Module 3 — Azure Management and Governance](03-azure-management-governance.md)
