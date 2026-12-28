variable "subscription_id" {
  description = "Azure subscription ID; optional for static CI."
  type        = string
  default     = ""
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "centralindia"
}

variable "project" {
  description = "Short project identifier."
  type        = string
  default     = "alz"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test, or prod."
  }
}

variable "owner" {
  description = "Responsible team."
  type        = string
  default     = "platform-engineering"
}

variable "hub_address_space" {
  type    = list(string)
  default = ["10.0.0.0/16"]
}

variable "dev_address_space" {
  type    = list(string)
  default = ["10.10.0.0/16"]
}

variable "prod_address_space" {
  type    = list(string)
  default = ["10.20.0.0/16"]
}

variable "log_retention_days" {
  description = "Log Analytics retention period."
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "Log retention must be between 30 and 730 days."
  }
}

variable "enable_azure_firewall" {
  description = "Deploy Azure Firewall Standard and spoke default routes. This incurs ongoing cost."
  type        = bool
  default     = false
}

variable "common_tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
