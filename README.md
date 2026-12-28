# Terraform Azure Landing Zone

A portfolio-grade Azure landing-zone foundation built with Terraform. It demonstrates hub-and-spoke networking, private service access, centralized monitoring, security controls, and optional centralized egress.

> **No Azure subscription is required for GitHub Actions formatting, initialization, validation, or static security checks. Actual provisioning requires an Azure subscription and appropriate permissions.**

## Architecture

```mermaid
flowchart TB
  GH[GitHub Actions<br/>fmt · validate · Checkov]
  subgraph Azure["Azure subscription"]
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
    DNS[Private DNS<br/>privatelink.vaultcore.azure.net]
    LAW[Log Analytics]
    Hub <-->|Peering| Dev
    Hub <-->|Peering| Prod
    PE --> KV
    DNS -. linked to all VNets .-> Hub
    DNS -.-> Dev
    DNS -.-> Prod
    FW -. optional default routes .-> DA
    FW -. optional default routes .-> PA
    RG --> LAW
  end
  GH -. validation only .-> RG
```

## Features

- Hub, development, and production virtual networks.
- Bidirectional hub-to-spoke VNet peering with forwarded traffic enabled for the optional inspection path.
- Dedicated subnets and Network Security Groups.
- Key Vault with Azure RBAC authorization, explicit deny network ACLs, soft delete, purge protection, and public network access disabled.
- Key Vault private endpoint and private DNS zone linked to all three VNets.
- Central Log Analytics Workspace.
- Optional Azure Firewall Standard with spoke default routes. Disabled by default to avoid accidental cost.
- Custom Azure Policy definition and resource-group assignment to audit resources missing the Environment tag.
- Consistent tags and environment configuration.
- GitHub Actions checks for Terraform formatting, initialization, validation, and Checkov scanning.

## Repository layout

```text
.
├── .github/workflows/terraform-ci.yml
├── architecture/architecture.md
├── environments/dev.tfvars
├── modules/
│   ├── monitoring/
│   ├── networking/
│   └── security/
├── versions.tf
├── providers.tf
├── variables.tf
├── main.tf
└── outputs.tf
```

## Validate without Azure credentials

```bash
terraform fmt -recursive -check
terraform init -backend=false
terraform validate
```

CI does not run a plan or apply and does not require Azure secrets.

## Deploy to an Azure subscription

Review the firewall setting and estimated costs first. The example uses local Terraform state for a simple sandbox only. Configure a remote backend with locking before collaboration or production.

```bash
az login
az account set --subscription "<subscription-id>"
terraform init
terraform plan -var-file="environments/dev.tfvars" -out=tfplan
terraform apply tfplan
```

To enable centralized egress, set `enable_azure_firewall = true` in the selected tfvars file. Azure Firewall Standard and its public IP incur ongoing charges. The firewall policy has no broad allow rules by default; add and review required application/network rules before expecting outbound connectivity.

## Security and operational notes

- Key Vault public network access is disabled. Only clients with private network connectivity and correct DNS resolution can reach its data plane.
- Key Vault data access additionally requires appropriate Azure RBAC roles.
- Hub-and-spoke peering is not transitive. Centralized inspection requires the optional firewall, forwarded-traffic support, and correct route design.
- The firewall is disabled by default. Enabling it creates billable resources and routes all spoke default traffic to it.
- The tag policy is audit-only. Its custom policy definition is created at subscription scope, so deployment requires permission to write policy definitions at that scope as well as assign the policy at the resource-group scope.\n- The baseline does not include a VPN/ExpressRoute gateway, custom DNS resolver, diagnostic settings, or a full management-group hierarchy.
- Never commit credentials, Terraform state, plan files, or secret values.
- Review Terraform plans, Azure service availability, regional support, and cost before applying.

## Roadmap

1. Subscription-scoped network, private access, and monitoring foundation.
2. Optional Azure Firewall egress and route tables.
3. Expand Azure Policy initiatives and management-group governance.
4. Diagnostic settings and operational dashboards.
5. Remote state with Azure Storage and GitHub OIDC deployment.
6. Automated policy tests and runbooks.

## License

MIT. See [LICENSE](LICENSE).
