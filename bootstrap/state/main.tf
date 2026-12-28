resource "azurerm_resource_group" "state" {
  name     = var.resource_group_name
  location = var.location
}

#checkov:skip=CKV2_AZURE_33:Public blob endpoint is required for GitHub-hosted runners; Entra ID OIDC is required and shared-key auth is disabled. Use a self-hosted private runner for private endpoint-only access.
#checkov:skip=CKV_AZURE_33:Queue service logging is not applicable because the state account only uses Blob storage and no Queue service.
resource "azurerm_storage_account" "state" {
  #checkov:skip=CKV2_AZURE_1:Azure Storage platform-managed encryption is enabled by default. A customer-managed key would add a Key Vault dependency to the state bootstrap and is intentionally deferred.
  name                            = var.storage_account_name
  resource_group_name             = azurerm_resource_group.state.name
  location                        = azurerm_resource_group.state.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false
  public_network_access_enabled   = true

  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 14
    }

    container_delete_retention_policy {
      days = 14
    }
  }

  tags = {
    Project   = "terraform-azure-landing-zone"
    Purpose   = "terraform-state"
    ManagedBy = "Terraform"
  }
}

resource "azurerm_storage_container" "state" {
  #checkov:skip=CKV2_AZURE_21:Bootstrap does not create a Log Analytics workspace; add Blob service diagnostic settings when centralized diagnostics are provisioned.
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}
