# Architecture decisions

## Scope

This is a subscription-scoped Azure landing-zone foundation. It is not represented as a complete enterprise-scale Cloud Adoption Framework implementation.

## Network topology

- Hub: `10.0.0.0/16`; shared services, private endpoints, and an optional Azure Firewall subnet.
- Development spoke: `10.10.0.0/16`; application subnet.
- Production spoke: `10.20.0.0/16`; application subnet.
- Hub-to-spoke peering is configured in both directions. Spokes are not directly peered.
- Network Security Groups are associated with workload subnets. Azure's default inbound deny behavior remains in place.
- Optional Azure Firewall Standard provides a centralized egress next hop. When enabled, spoke default routes point to its private IP. The firewall is disabled by default because it incurs ongoing Azure charges.

## Private Key Vault access

- Key Vault has public network access disabled.
- A private endpoint is placed in the hub private-endpoint subnet.
- The `privatelink.vaultcore.azure.net` private DNS zone is linked to hub, dev, and prod VNets.
- The endpoint DNS zone group manages the private DNS record.
- Name resolution and reachability from peered spokes depend on the VNet links and peering. This baseline does not add custom DNS forwarders.
- Key Vault data-plane access still requires appropriate Azure RBAC roles. Network reachability alone does not grant access.

## Egress design

- `enable_azure_firewall` defaults to false.
- Enabling it creates an Azure Firewall Standard, Standard public IP, firewall policy, route tables, and default routes for dev/prod.
- Review Azure Firewall pricing, regional availability, zones, and routing requirements before enabling it.
- The firewall policy starts without broad allow rules. Define application-specific network/application rules before expecting outbound traffic to work.
- Do not enable forced tunneling or add default routes until required platform endpoints and DNS flows have been designed.

## Governance and operations

- Resource tags are applied consistently to supported resources.
- Log Analytics Workspace is deployed centrally with configurable retention.
- Terraform state must use a remote backend with locking before team or production use.
- CI performs formatting, initialization, validation, and static scanning only. It never authenticates to Azure or applies infrastructure.

## Production follow-ups

1. Add Azure Policy assignments at the appropriate management-group or subscription scope.
2. Add diagnostic settings for Key Vault, firewall, and network resources.
3. Add private DNS resolver or approved DNS forwarding for hybrid name resolution.
4. Add route and firewall policy tests.
5. Configure remote state and GitHub Actions OIDC after subscription and federated identity setup.
6. Review firewall SKU, availability zones, private endpoint policies, and regional service support for the target region.
