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

variable "publisher_name" {
  type = string
}

variable "publisher_email" {
  type = string
}

variable "apim_sku_name" {
  type = string
  default = "Standard_1"
}