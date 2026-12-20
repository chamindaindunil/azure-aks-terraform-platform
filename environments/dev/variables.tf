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

variable "tags" {
  description = "Tags to apply to networking resources."
  type        = map(string)
  default = {
    environment = "Terraform"
  }
}

# Networking variables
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
  type        = list(string)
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

# PostgreSQL variables
variable "database_names" {
  description = "A list of database names to create in the PostgreSQL server."
  type        = list(string)
  default     = []
}

variable "postgresql_version" {
  description = "The version of PostgreSQL to use for the server."
  type        = string
  default     = "13"
}

variable "postgresql_sku_name" {
  description = "The SKU name for the PostgreSQL server."
  type        = string
  default     = "B_Standard_B1ms"
}

variable "postgresql_zone_count" {
  description = "The number of availability zones to use for the PostgreSQL server."
  type        = number
  default     = 1
}

variable "postgresql_storage_mb" {
  description = "The storage size in MB for the PostgreSQL server."
  type        = number
  default     = 5120
}

variable "postgresql_backup_retention_days" {
  description = "The number of days to retain backups for the PostgreSQL server."
  type        = number
  default     = 7
}

variable "postgresql_geo_redundant_backup" {
  description = "Whether to enable geo-redundant backups for the PostgreSQL server."
  type        = bool
  default     = false
}

variable "postgresql_high_availability_mode" {
  description = "The high availability mode for the PostgreSQL server."
  type        = string
  default     = "SameZone"
}

variable "postgresql_maintenance_window_day_of_week" {
  description = "The day of the week for the maintenance window (0-6, where 0 is Sunday)."
  type        = number
  default     = 0
}

variable "postgresql_maintenance_window_start_hour" {
  description = "The hour of the day (0-23) when the maintenance window starts."
  type        = number
  default     = 0
}

variable "postgresql_maintenance_window_start_minute" {
  description = "The minute of the hour (0-59) when the maintenance window starts."
  type        = number
  default     = 0
}

variable "key_vault_allowed_ips" {
  type    = list(string)
  default = []
}

variable "storage_replication_type" {
  type    = string
  default = "LRS"
}

variable "redis_sku_name" {
  type    = string
  default = "Balanced_B3"
}

variable "key_eviction_policy" {
  type    = string
  default = "VolatileLRU"
}

variable "publisher_name" {
  type = string
}

variable "publisher_email" {
  type = string
}

variable "apim_sku_name" {
  type    = string
  default = "Standard_1"
}

variable "k8s_version" {
  type = number
}

variable "dns_prefix" {
  type = string
}

variable "k8s_sku_tier" {
  type    = string
  default = "Free"
}

variable "enable_system_autoscaling" {
  type = bool
}

variable "system_node_vmsku_size" {
  type = string
}

variable "system_node_count" {
  type = number
}

variable "node_os_disk_size_gb" {
  type = number
}

variable "worker_node_vmsku_size" {
  type = string
}

variable "worker_node_count" {
  type = number
}

variable "enable_worker_autoscaling" {
  type = bool
}