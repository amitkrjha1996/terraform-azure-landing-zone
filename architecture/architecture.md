# Architecture decisions

## Scope

This is a subscription-scoped Azure landing-zone foundation. It is not represented as a complete enterprise-scale Cloud Adoption Framework implementation.

## Network topology

- Hub: `10.0.0.0/16`, shared services, private endpoints, and an optional Azure Firewall subnet.
- Development spoke: `10.10.0.0/16`, application subnet.
- Production spoke: `10.20.0.0/16`, application subnet.
- Hub-to-spoke peering is configured in both directions. Spokes are not directly peered.
- Network Security Groups are associated with workload subnets. Azure's default inbound deny behavior remains in place.
- Forwarded traffic is enabled on the hub/spoke peerings to support the optional firewall routing design.

## Private Key Vault access

- Key Vault has public network access disabled.
- A private endpoint is placed in the hub private-endpoint subnet.
- The `privatelink.vaultcore.azure.net` private DNS zone is linked to hub, dev, and prod VNets.
- The endpoint DNS zone group manages the private DNS record.
- Workloads need network reachability, DNS resolution, and appropriate Key Vault data-plane RBAC permissions.
- This baseline does not add custom DNS forwarders or hybrid DNS integration.

## Egress design

- `enable_azure_firewall` defaults to false.
- When enabled, the configuration creates Azure Firewall Standard, a Standard public IP, firewall policy, route tables, and default routes from dev/prod to the firewall private IP.
- Azure Firewall Standard has ongoing hourly and data-processing charges.
- The firewall policy has no broad allow rules by default. Add workload-specific rules before expecting outbound internet traffic to work.

## Terraform state and deployment identity

- The root configuration uses the `azurerm` backend. Static CI initializes with `-backend=false`, so no state storage or Azure account is required for validation.
- `bootstrap/state` creates the dedicated storage account and private blob container. It is intentionally a separate, one-time bootstrap stack using local state.
- The state account enables blob versioning and 14-day soft-delete retention, enforces HTTPS/TLS 1.2, and disables shared-key authorization.
- The storage endpoint is public to support GitHub-hosted runners. Data access is authenticated through Microsoft Entra ID with OIDC. A private endpoint and self-hosted runner are required for private-only state access.
- The manual deployment workflow supports plan and apply from `main`. Apply uses a GitHub Environment named `production`, which should have required reviewers configured.
- Separate federated identity credentials are required for the GitHub `plan` and `production` environments. No client secret is required.
- The GitHub identity needs Storage Blob Data Contributor on the state account, Contributor on the landing-zone resource group, and suitable subscription-level policy-definition permissions.
- No Azure deployment has been executed by this repository change. OIDC remains unverified until the identity, subscription, role assignments, and GitHub environment settings are supplied.

## Governance and operations

- A custom Azure Policy definition and resource-group assignment audit indexed resources missing the Environment tag. The definition is created at subscription scope, so deployment needs permission to write policy definitions at subscription scope and assign the policy at the resource-group scope.
- Resource tags are applied consistently to supported resources.
- Log Analytics Workspace is deployed centrally with configurable retention.
- CI performs formatting, initialization, validation, and static scanning only. It never authenticates to Azure or applies infrastructure.

## Production follow-ups

1. Expand Azure Policy initiatives and management-group governance.
2. Add diagnostic settings for Key Vault, firewall, and network resources.
3. Add Private DNS Resolver or approved DNS forwarding for hybrid name resolution.
4. Add route and firewall policy tests.
5. Configure private state networking and a self-hosted runner for private-only storage access.
6. Review firewall SKU, availability zones, and regional service support for the target region.
