output "key_vault_name" {
  value = azurerm_key_vault.this.name
}

output "private_endpoint_ip" {
  value = azurerm_private_endpoint.key_vault.private_service_connection[0].private_ip_address
}
