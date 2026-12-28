variable "subscription_id" {
  description = "Azure subscription ID used to create the Terraform state resources."
  type        = string
}

variable "location" {
  description = "Azure region for the state resource group and storage account."
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Dedicated resource group for Terraform state."
  type        = string
  default     = "rg-tfstate-alz"
}

variable "storage_account_name" {
  description = "Globally unique lowercase Azure Storage account name (3-24 characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account name must contain 3-24 lowercase letters or numbers."
  }
}

variable "container_name" {
  description = "Blob container for the landing-zone state."
  type        = string
  default     = "tfstate"
}
