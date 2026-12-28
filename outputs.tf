output "resource_group_name" {
  description = "Landing-zone resource group."
  value       = azurerm_resource_group.landing_zone.name
}

output "hub_vnet_id" {
  description = "Hub virtual network resource ID."
  value       = module.networking.hub_vnet_id
}

output "dev_vnet_id" {
  description = "Development spoke virtual network resource ID."
  value       = module.networking.dev_vnet_id
}

output "prod_vnet_id" {
  description = "Production spoke virtual network resource ID."
  value       = module.networking.prod_vnet_id
}

output "log_analytics_workspace_id" {
  description = "Central Log Analytics workspace resource ID."
  value       = module.monitoring.workspace_id
}

output "key_vault_name" {
  description = "Key Vault name. No secret values are output."
  value       = module.security.key_vault_name
}
