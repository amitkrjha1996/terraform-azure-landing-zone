# Terraform Azure Landing Zone

A portfolio-grade, modular Azure landing zone demonstrating secure infrastructure foundations with Terraform. The first milestone focuses on a subscription-scoped foundation that can be validated in GitHub Actions without Azure credentials.

> **Deployment status:** CI and static validation are designed to run without an Azure subscription. Creating Azure resources requires an active Azure subscription and appropriate RBAC permissions.

## Architecture

```mermaid
flowchart TB
  GH[GitHub Actions<br/>fmt · validate · security scan]
  subgraph Azure["Azure subscription"]
    RG[Landing Zone Resource Group]
    subgraph Hub["Hub virtual network"]
      HSN[Shared services subnet]
    end
    subgraph Dev["Development spoke"]
      DSN[Application subnet]
    end
    subgraph Prod["Production spoke"]
      PSN[Application subnet]
    end
    LAW[Log Analytics Workspace]
    KV[Key Vault<br/>RBAC authorization]
    Hub <-->|VNet peering| Dev
    Hub <-->|VNet peering| Prod
    RG --> Hub
    RG --> Dev
    RG --> Prod
    RG --> LAW
    RG --> KV
  end
  GH -. validation only .-> RG
```

## Included in this foundation

- Separate hub, development, and production virtual networks.
- Bidirectional hub-to-spoke VNet peering.
- Dedicated subnets and Network Security Groups.
- Central Log Analytics workspace.
- Key Vault configured for Azure RBAC authorization, soft delete, and purge protection.
- Consistent resource naming, tags, and configurable address spaces.
- GitHub Actions checks for formatting, initialization, validation, and Checkov static analysis.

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
├── outputs.tf
└── README.md
```

## Prerequisites for deployment

- Terraform (version declared in `versions.tf`).
- Azure CLI authenticated to the target tenant and subscription.
- An Azure subscription and permissions to create resource groups, VNets, peerings, Log Analytics workspaces, and Key Vault resources.
- A remote Terraform backend with state locking for team or production use.

## Validate locally (no Azure login required)

```bash
terraform fmt -recursive -check
terraform init -backend=false
terraform validate
```

The CI workflow performs these checks and a static security scan. It does not run `terraform plan` or `terraform apply` and does not need Azure credentials.

## Deploy when an Azure subscription is available

```bash
az login
az account set --subscription "<subscription-id>"
terraform init
terraform plan -var-file="environments/dev.tfvars" -out=tfplan
terraform apply tfplan
```

For an initial sandbox deployment, create a backend configuration or temporarily use local state. Do not use local state for shared or production deployments. Never commit state files, plan files, credentials, or real secret values.

## Important security notes

- This is a **subscription-level landing-zone foundation**, not a complete enterprise Azure Landing Zone implementation. Management-group hierarchy, policy assignments, connectivity appliances, private DNS, private endpoints, and centralized identity governance are planned extensions.
- VNet peering provides connectivity; it does not automatically provide centralized routing, firewall inspection, or transitive connectivity.
- Network Security Groups use restrictive inbound rules. Review and adapt rules to your workload before deployment.
- Key Vault is configured with RBAC authorization and purge protection. Network isolation and private endpoint/DNS integration are planned for a later milestone.
- The example does not create secrets or store credentials.
- Review all Terraform plans and security findings before applying changes.

## Roadmap

1. Subscription-scoped network, security, and monitoring foundation.
2. Private endpoints, private DNS, and controlled egress.
3. Azure Policy initiatives and management-group hierarchy.
4. Remote state with Azure Storage and workload identity federation.
5. Environment promotion and policy-as-code tests.
6. Architecture diagrams, runbooks, and cost guidance.

## License

MIT. See [LICENSE](LICENSE).
