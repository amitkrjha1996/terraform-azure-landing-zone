# Architecture decisions

## Scope

This repository starts with a subscription-scoped landing-zone foundation. It intentionally does not claim to deploy the full Microsoft Cloud Adoption Framework enterprise-scale architecture.

## Network topology

- Hub: `10.0.0.0/16`, shared-services subnet.
- Development spoke: `10.10.0.0/16`, application subnet.
- Production spoke: `10.20.0.0/16`, application subnet.
- Hub-to-spoke peering is configured in both directions.
- Spokes are not directly peered to one another.
- No public IPs, NAT gateways, VPN gateways, or firewall appliances are provisioned in this baseline.

## Security baseline

- Network Security Groups are associated with the three subnets. Azure's default inbound deny rules remain in effect; workload-specific rules should be added only after requirements are defined.
- Key Vault uses Azure RBAC authorization, soft delete, and purge protection.
- Key Vault public network access remains enabled in this learning baseline. Production hardening should add private endpoints, private DNS, and an explicit network access strategy before storing sensitive material.
- No secrets, passwords, or private keys are created by this project.

## Operations

- Log Analytics Workspace is deployed centrally with configurable retention.
- Terraform state must be stored remotely with locking before team or production use.
- CI performs static validation only and never authenticates to Azure or applies infrastructure.

## Planned decisions

1. Add private endpoints and private DNS zones.
2. Add Azure Firewall or an approved egress design and route tables.
3. Add policy assignments and management-group structure in a dedicated platform scope.
4. Configure diagnostic settings for supported resources.
5. Add OIDC-based GitHub Actions deployment after subscription and federated identity setup.
