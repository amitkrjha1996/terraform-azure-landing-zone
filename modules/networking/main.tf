resource "azurerm_virtual_network" "hub" {
  name                = "${var.name_prefix}-hub-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.hub_address_space
  tags                = var.tags

  subnet {
    name             = "snet-shared-services"
    address_prefixes = [cidrsubnet(var.hub_address_space[0], 8, 1)]
    security_group   = azurerm_network_security_group.hub.id
  }
}

resource "azurerm_virtual_network" "dev" {
  name                = "${var.name_prefix}-dev-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.dev_address_space
  tags                = var.tags

  subnet {
    name             = "snet-app"
    address_prefixes = [cidrsubnet(var.dev_address_space[0], 8, 1)]
    security_group   = azurerm_network_security_group.dev.id
  }
}

resource "azurerm_virtual_network" "prod" {
  name                = "${var.name_prefix}-prod-vnet"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.prod_address_space
  tags                = var.tags

  subnet {
    name             = "snet-app"
    address_prefixes = [cidrsubnet(var.prod_address_space[0], 8, 1)]
    security_group   = azurerm_network_security_group.prod.id
  }
}

resource "azurerm_network_security_group" "hub" {
  name                = "${var.name_prefix}-hub-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_network_security_group" "dev" {
  name                = "${var.name_prefix}-dev-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_network_security_group" "prod" {
  name                = "${var.name_prefix}-prod-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_virtual_network_peering" "hub_to_dev" {
  name                      = "peer-hub-to-dev"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.dev.id
  allow_forwarded_traffic   = false
  allow_gateway_transit     = false
}

resource "azurerm_virtual_network_peering" "dev_to_hub" {
  name                      = "peer-dev-to-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.dev.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  allow_forwarded_traffic   = false
  use_remote_gateways       = false
}

resource "azurerm_virtual_network_peering" "hub_to_prod" {
  name                      = "peer-hub-to-prod"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.hub.name
  remote_virtual_network_id = azurerm_virtual_network.prod.id
  allow_forwarded_traffic   = false
  allow_gateway_transit     = false
}

resource "azurerm_virtual_network_peering" "prod_to_hub" {
  name                      = "peer-prod-to-hub"
  resource_group_name       = var.resource_group_name
  virtual_network_name      = azurerm_virtual_network.prod.name
  remote_virtual_network_id = azurerm_virtual_network.hub.id
  allow_forwarded_traffic   = false
  use_remote_gateways       = false
}
