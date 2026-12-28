resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "azurerm_key_vault" "this" {
  name                          = format("%s%s", substr(replace(var.name_prefix, "-", ""), 0, 17), random_string.suffix.result)
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = "standard"
  enable_rbac_authorization      = true
  soft_delete_retention_days    = 90
  purge_protection_enabled      = true
  public_network_access_enabled = true
  tags                          = var.tags

  lifecycle {
    prevent_destroy = true
  }
}

data "azurerm_client_config" "current" {}
