<!-- Portfolio showcase: project positioning, verified CI, and interview-ready highlights. -->

# Terraform Azure Landing Zone

[![Terraform CI](https://github.com/amitkrjha1996/terraform-azure-landing-zone/actions/workflows/terraform-ci.yml/badge.svg?branch=main)](https://github.com/amitkrjha1996/terraform-azure-landing-zone/actions/workflows/terraform-ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Cloud](https://img.shields.io/badge/Cloud-Microsoft%20Azure-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/)

**A secure, modular Azure landing-zone foundation built with Terraform.** This portfolio project demonstrates hub-and-spoke networking, private service access, centralized monitoring, governance, remote state, and GitHub Actions deployment design using workload identity federation (OIDC).

> **Current status:** Terraform formatting, initialization, validation, and Checkov security scanning run without Azure credentials. The latest verified CI run completed successfully with **121 passed, 0 failed, and 2 skipped**. No Azure resources have been deployed. State bootstrap and infrastructure deployment require an Azure subscription and appropriate permissions.

## Project at a glance

| Area | Implementation |
| --- | --- |
| Infrastructure as Code | Terraform with reusable networking, security, monitoring, and governance modules |
| Network design | Hub-and-spoke VNets, peering, dedicated subnets, NSGs, optional firewall routing |
| Private access | Key Vault private endpoint and private DNS integration |
| Security | Azure RBAC, disabled Key Vault public access, network ACL deny, soft delete and purge protection |
| Governance | Custom Azure Policy audit for missing Environment tags |
| State management | Azure Blob remote state, Entra ID authentication, state locking, versioning and soft-delete retention |
| CI/CD | GitHub Actions, Terraform validation, Checkov, manual plan/apply workflow, OIDC |
| Cost awareness | Firewall disabled by default; CI does not provision billable Azure resources |

## Architecture

![Terraform Azure Landing Zone architecture](docs/architecture.svg)

*Architecture reference diagram. This is a design illustration, not a screenshot of deployed Azure resources.*

```mermaid
```mermaid
flowchart TB
  GH[GitHub Actions<br/>fmt · validate · Checkov]
  OIDC[GitHub Actions OIDC]
  subgraph Azure["Azure subscription"]
    State[Dedicated state storage<br/>Blob versioning · Entra auth]
    RG[Landing Zone Resource Group]
    subgraph Hub["Hub VNet · 10.0.0.0/16"]
      SH[Shared services subnet]
      PE[Private endpoint subnet]
      FW[Azure Firewall subnet<br/>optional]
    end
    subgraph Dev["Development VNet · 10.10.0.0/16"]
      DA[Application subnet]
    end
    subgraph Prod["Production VNet · 10.20.0.0/16"]
      PA[Application subnet]
    end
    KV[Key Vault<br/>Public access disabled]
    DNS[Private DNS]
    LAW[Log Analytics]
    Hub <-->|Peering| Dev
    Hub <-->|Peering| Prod
    PE --> KV
    FW -. optional routes .-> DA
    FW -. optional routes .-> PA
    RG --> LAW
    OIDC --> State
    OIDC --> RG
  end
  GH --> OIDC
```

```

## What this project demonstrates

- Translating cloud landing-zone concepts into repeatable Terraform configuration.
- Separating shared hub services from development and production spokes.
- Restricting access to Key Vault through private networking and Azure RBAC.
- Applying baseline governance through Azure Policy.
- Separating state-storage bootstrap from the main infrastructure deployment.
- Designing GitHub Actions authentication with OIDC instead of long-lived client secrets.
- Running infrastructure quality and security checks without requiring a cloud subscription.

## Features

- Hub, development, and production virtual networks with hub-to-spoke peering.
- Dedicated subnets and Network Security Groups.
- Key Vault with Azure RBAC authorization, explicit deny network ACLs, soft delete, purge protection, and public network access disabled.
- Key Vault private endpoint and private DNS zone linked to all three VNets.
- Central Log Analytics Workspace.
- Optional Azure Firewall Standard with spoke default routes. Disabled by default to avoid accidental cost.
- Custom Azure Policy definition and resource-group assignment to audit resources missing the Environment tag.
- Separate Terraform state bootstrap stack using Azure Blob versioning and soft-delete retention.
- Azure Storage remote backend with Entra ID/OIDC authentication and state locking.
- Manual GitHub Actions deployment workflow using OIDC, with a protected production environment for apply.
- CI checks for Terraform formatting, initialization, validation, and Checkov scanning. CI does not need Azure credentials.


## Repository layout

```text
```text
.
├── .github/workflows/
│   ├── terraform-ci.yml
│   └── terraform-deploy.yml
├── architecture/architecture.md
├── bootstrap/state/           # One-time state storage bootstrap
├── environments/dev.tfvars
├── modules/
│   ├── governance/
│   ├── monitoring/
│   ├── networking/
│   └── security/
├── backend.hcl.example
├── versions.tf
├── providers.tf
├── variables.tf
├── main.tf
└── outputs.tf
```

```

## Validate without Azure credentials

```bash
terraform fmt -recursive -check
terraform init -backend=false
terraform validate
```

The GitHub CI workflow runs these checks and Checkov. It does not authenticate to Azure, create a plan, or apply infrastructure.


**Latest verified security scan:** 121 passed, 0 failed, 2 skipped. [View the GitHub Actions run](https://github.com/amitkrjha1996/terraform-azure-landing-zone/actions/runs/52213246363).

## Project demonstration

### 1. Run the checks locally

Prerequisites: Terraform CLI and (optionally) Checkov.

```bash
# Check formatting
terraform fmt -recursive -check -diff

# Initialize providers without configuring or contacting an Azure backend
terraform init -backend=false -input=false

# Validate the root Terraform configuration
terraform validate -no-color

# Run the static security scan used by CI
checkov -d . --framework terraform --config-file .checkov.yaml
```

The validation workflow intentionally uses `-backend=false`. It checks the Terraform configuration without Azure credentials, a remote state account, or an Azure subscription. The workflow does not create a plan or deploy resources.

### 2. Inspect the verified GitHub Actions run

[**Open the latest verified CI run**](https://github.com/amitkrjha1996/terraform-azure-landing-zone/actions/runs/52213246363)

Verified result for that run:

| Job | Result |
| --- | --- |
| Format and validate | Passed |
| Terraform format | Passed |
| Terraform init (`-backend=false`) | Passed |
| Terraform validate | Passed |
| Static security scan (Checkov) | Passed |
| Checkov findings | 121 passed, 0 failed, 2 skipped |

Open the run and select each job to inspect its individual steps and logs. The scan configuration and documented exceptions are in [`.checkov.yaml`](.checkov.yaml).

### 3. Walk through the repository

For a short technical walkthrough, follow this order:

1. Start with the [architecture diagram](docs/architecture.svg) and explain the hub-and-spoke network.
2. Open [`modules/networking`](modules/networking), [`modules/security`](modules/security), [`modules/monitoring`](modules/monitoring), and [`modules/governance`](modules/governance) to show separation of responsibilities.
3. Review [`terraform-ci.yml`](.github/workflows/terraform-ci.yml) to show credential-free validation and security scanning.
4. Review [`terraform-deploy.yml`](.github/workflows/terraform-deploy.yml) and the OIDC setup below to explain the intended protected deployment process.
5. Explain the operational trade-offs: private Key Vault access, state protection, optional firewall cost, and why deployment is not claimed as complete.

### 4. Understand what is and is not demonstrated

- **Demonstrated and verified:** Terraform formatting, initialization, validation, Checkov scanning, repository structure, and the documented deployment workflow design.
- **Designed but not live-tested:** Azure remote-state bootstrap, GitHub OIDC federation, Azure role assignments, plan and apply.
- **Not deployed:** No Azure resources have been created by this project. An Azure subscription and appropriate permissions are required to test the deployment path.

## Configure remote state and OIDC deployment

This is a ready-to-configure deployment path. It is not active until an Azure subscription, state storage, federated credentials, GitHub secrets/variables, and role assignments are configured.

### 1. Bootstrap the state storage account once

The bootstrap stack uses local state because it creates the storage account that will hold the main landing-zone state. Run it from a trusted workstation with Azure CLI login and permissions to create the resource group and storage resources:

```bash
cd bootstrap/state
terraform init
terraform apply \
  -var="subscription_id=<subscription-id>" \
  -var="storage_account_name=<globally-unique-lowercase-name>"
```

Record the output values. Keep the bootstrap state secure and back it up. Do not delete the state storage account while the landing-zone state is stored in it.

The storage account enforces HTTPS, TLS 1.2, private container access, disabled shared-key authorization, geo-redundant replication, blob versioning, and 14-day blob/container soft-delete retention. Its public endpoint is enabled so GitHub-hosted runners can reach it; access is authenticated through Microsoft Entra ID. Checkov exceptions are documented in `.checkov.yaml` for the public endpoint/private-endpoint controls and unused Queue service logging. Customer-managed key encryption and Blob diagnostic logging are separately marked as deferred in the Terraform bootstrap. For private-only storage networking, use a self-hosted runner with private connectivity and configure the storage firewall accordingly.

### 2. Assign the GitHub deployment identity access

Create an Entra application or user-assigned managed identity for GitHub Actions and configure federated identity credentials. Do not create a client secret.

Create two federated credentials for this repository, both using issuer `https://token.actions.githubusercontent.com` and audience `api://AzureADTokenExchange`:

| GitHub environment | Federated subject |
| --- | --- |
| `plan` | `repo:amitkrjha1996/terraform-azure-landing-zone:environment:plan` |
| `production` | `repo:amitkrjha1996/terraform-azure-landing-zone:environment:production` |

The deployment identity needs:
- **Storage Blob Data Contributor** on the state storage account.
- **Contributor** on the landing-zone resource group.
- **Resource Policy Contributor** at subscription scope for the subscription-scoped custom policy definition and assignment. Review whether your organization's policy permissions model requires a narrower custom role.

The state bootstrap itself is a one-time privileged operation. Do not grant the GitHub identity broad subscription Owner access.

### 3. Configure GitHub repository settings

Create GitHub Environments named `plan` and `production`. Keep `plan` unprotected. Configure required reviewers on `production` so an apply requires approval.

Add these repository secrets:

| Secret | Value |
| --- | --- |
| `AZURE_CLIENT_ID` | Entra application/client ID |
| `AZURE_TENANT_ID` | Microsoft Entra tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Target subscription ID |

Add these repository variables:

| Variable | Value |
| --- | --- |
| `TF_STATE_RESOURCE_GROUP` | State resource group name |
| `TF_STATE_STORAGE_ACCOUNT` | State storage account name |
| `TF_STATE_CONTAINER` | State blob container name |

The workflow is restricted to manual runs from `main`. Choose `plan` first. Choose `apply` only after reviewing the plan and approving the protected `production` environment. The apply workflow creates a fresh plan immediately before applying it.

### 4. Local backend migration (optional)

For a local workstation, copy `backend.hcl.example` to `backend.hcl`, replace the storage values, then run:

```bash
terraform init -backend-config=backend.hcl -migrate-state
```

The local backend file is ignored by Git. Do not commit state, plan files, backend credentials, or secret values. The GitHub workflow passes backend settings from repository variables and uses OIDC; it does not read `backend.hcl`.


## Deploying the landing zone

After state and OIDC are configured, use the GitHub Actions workflow **Terraform Azure Deployment (OIDC)**. The manual workflow supports plan and apply. Apply runs in the protected `production` environment.

For a local deployment, configure the backend first and then run:

```bash
terraform plan -var-file="environments/dev.tfvars" -var="subscription_id=<subscription-id>" -out=tfplan
terraform apply tfplan
```

Review firewall settings and estimated costs before applying. Azure Firewall Standard is disabled by default and incurs ongoing charges when enabled. Its policy has no broad allow rules by default.


## Security and operational notes

- Key Vault public network access is disabled. Clients need private connectivity, DNS resolution, and appropriate data-plane RBAC.
- Hub-and-spoke peering is not transitive. Centralized inspection requires the optional firewall and correct routes/rules.
- The tag policy is audit-only. Its definition is created at subscription scope.
- State storage has a public endpoint for GitHub-hosted runner compatibility. It disables shared-key authorization and requires Entra ID data-plane access. A self-hosted private runner is the recommended next step for a private storage endpoint.
- The baseline does not include VPN/ExpressRoute, custom DNS resolver, diagnostic settings, or a full management-group hierarchy.
- Never commit credentials, Terraform state, plan files, or secret values.
- Review Terraform plans, Azure service availability, regional support, and cost before applying.


## Skills demonstrated

- **Azure:** Virtual Networks, Network Security Groups, Key Vault, Private Endpoint, Private DNS, Log Analytics, Azure Policy, Azure Storage, RBAC.
- **Infrastructure as Code:** Terraform modules, variables, outputs, remote backend, state bootstrap, environment-specific variables.
- **DevSecOps:** GitHub Actions, Checkov, Terraform validation, OIDC workload identity federation, protected deployment environments.
- **Cloud security:** Network isolation, least-privilege access, secretless CI authentication, state protection, cost-aware defaults.

## Next improvements

- Add diagnostic settings and centralized operational dashboards.
- Expand Azure Policy into reusable initiatives and additional compliance controls.
- Add a private state-storage endpoint with a self-hosted runner and private network connectivity.
- Add optional VPN/ExpressRoute and custom DNS resolver patterns.

## License

MIT. See [LICENSE](LICENSE).
