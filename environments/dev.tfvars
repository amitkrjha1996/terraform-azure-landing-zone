location              = "centralindia"
project               = "alz"
environment           = "dev"
owner                 = "platform-engineering"
hub_address_space     = ["10.0.0.0/16"]
dev_address_space     = ["10.10.0.0/16"]
prod_address_space    = ["10.20.0.0/16"]
log_retention_days    = 30
enable_azure_firewall = false

common_tags = {
  CostCenter = "portfolio"
  ManagedBy  = "Terraform"
}
