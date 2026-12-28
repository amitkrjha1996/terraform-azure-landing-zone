output "hub_vnet_id" {
  value = azurerm_virtual_network.hub.id
}

output "dev_vnet_id" {
  value = azurerm_virtual_network.dev.id
}

output "prod_vnet_id" {
  value = azurerm_virtual_network.prod.id
}

output "private_endpoint_subnet_id" {
  value = azurerm_subnet.private_endpoints.id
}

output "azure_firewall_private_ip" {
  value = var.enable_azure_firewall ? azurerm_firewall.this[0].ip_configuration[0].private_ip_address : null
}
