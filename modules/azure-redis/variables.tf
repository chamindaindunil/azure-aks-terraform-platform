variable "environment" {
  description = "The environment name to use for naming resources."
  type        = string
}

variable "location" {
  description = "The Azure region where the resource group will be created."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the key vault will be created."
  type        = string
}

variable "tags" {
  description = "Tags to apply to the key vault."
  type        = map(string)
  default = {
    environment = "Terraform"
  }
}

variable "redis_sku_name" {
  type = string
  default = "Balanced_B3"
}

variable "key_eviction_policy" {
  type = string
  default = "VolatileLRU"
}

variable "virtual_network" {
  description = "The virtual network object to link with the private DNS zone."
  type = object({
    name = string
    id   = string
  })
}

variable "subnet_id" {
  type = string
}