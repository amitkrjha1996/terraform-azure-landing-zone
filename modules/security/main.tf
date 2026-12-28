resource "azurerm_key_vault" "this" {
  name                          = substr(replace("${var.name_prefix}-kv", "-", ""), 0, 24)
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  enable_rbac_authorization     = true
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  public_network_access_enabled = true
  tags                          = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

data "azurerm_client_config" "current" {}
