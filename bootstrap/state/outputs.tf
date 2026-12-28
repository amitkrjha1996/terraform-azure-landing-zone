output "resource_group_name" {
  value       = azurerm_resource_group.state.name
  description = "Resource group containing the Terraform state storage account."
}

output "storage_account_name" {
  value       = azurerm_storage_account.state.name
  description = "Storage account name to use in backend configuration."
}

output "container_name" {
  value       = azurerm_storage_container.state.name
  description = "Private blob container for Terraform state."
}

output "storage_account_id" {
  value       = azurerm_storage_account.state.id
  description = "Assign Storage Blob Data Contributor to the GitHub OIDC identity at this scope."
}
