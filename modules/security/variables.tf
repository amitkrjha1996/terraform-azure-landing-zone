variable "name_prefix" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "hub_vnet_id" {
  type = string
}

variable "dev_vnet_id" {
  type = string
}

variable "prod_vnet_id" {
  type = string
}

variable "private_endpoint_subnet_id" {
  type = string
}

variable "tags" {
  type = map(string)
}
