variable "name_prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "hub_address_space" {
  type = list(string)
}

variable "dev_address_space" {
  type = list(string)
}

variable "prod_address_space" {
  type = list(string)
}

variable "enable_azure_firewall" {
  type    = bool
  default = false
}

variable "tags" {
  type = map(string)
}
