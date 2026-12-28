locals {
  name_prefix = "${var.project}-${var.environment}"

  tags = merge(
    {
      Project     = "terraform-azure-landing-zone"
      Environment = var.environment
      ManagedBy   = "Terraform"
      Owner       = var.owner
    },
    var.common_tags
  )
}

resource "azurerm_resource_group" "landing_zone" {
  name     = "${local.name_prefix}-rg"
  location = var.location
  tags     = local.tags
}

module "networking" {
  source = "./modules/networking"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  hub_address_space   = var.hub_address_space
  dev_address_space   = var.dev_address_space
  prod_address_space  = var.prod_address_space
  tags                = local.tags
}

module "monitoring" {
  source = "./modules/monitoring"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  retention_days      = var.log_retention_days
  tags                = local.tags
}

module "security" {
  source = "./modules/security"

  name_prefix         = local.name_prefix
  location            = azurerm_resource_group.landing_zone.location
  resource_group_name = azurerm_resource_group.landing_zone.name
  tags                = local.tags
}
