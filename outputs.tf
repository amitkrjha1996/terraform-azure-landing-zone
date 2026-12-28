output "resource_group_name" {
  value = azurerm_resource_group.landing_zone.name
}

output "hub_vnet_id" {
  value = module.networking.hub_vnet_id
}

output "dev_vnet_id" {
  value = module.networking.dev_vnet_id
}

output "prod_vnet_id" {
  value = module.networking.prod_vnet_id
}

output "log_analytics_workspace_id" {
  value = module.monitoring.workspace_id
}

output "key_vault_name" {
  value = module.security.key_vault_name
}

output "key_vault_private_endpoint_ip" {
  value = module.security.private_endpoint_ip
}

output "azure_firewall_private_ip" {
  description = "Firewall private IP, or null when disabled."
  value       = module.networking.azure_firewall_private_ip
}

output "environment_tag_policy_assignment_id" {
  description = "Resource ID of the Environment tag audit policy assignment."
  value       = module.governance.policy_assignment_id
}
