variable "subscription_id" {
  description = "The subscription ID where the resources will be created."
  type        = string
}

variable "tenant_id" {
  description = "The tenant ID where the resources will be created."
  type        = string
}

variable "environment" {
  description = "The environment name (e.g., dev, staging, prod)."
  type        = string
}

variable "location" {
  description = "The Azure region where the resources will be created."
  type        = string
}

variable "vnet_address_space" {
  description = "The address space for the virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnets" {
  description = "A map of subnets to create within the virtual network."
  type = map(object({
    subnet_prefixes = list(string)
    delegation = optional(object({
      name = string
      service_delegation = object({
        name    = string
        actions = list(string)
      })
    }))
    default_outbound_access_enabled               = optional(bool, true)
    private_endpoint_network_policies             = optional(string)
    private_link_service_network_policies_enabled = optional(bool)
  }))
  default = {}
}

variable "nsgs" {
  description = "A map of network security groups to create."
  type = list(string)
}

variable "nsg_rules" {
  description = "A map of network security group rules to create."
  type = map(object({
    nsg_name                   = string
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    }))
    default = {}
  }
