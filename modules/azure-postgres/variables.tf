variable "environment" {
  description = "The environment name to use for naming resources."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group to create."
  type        = string
}

variable "location" {
  description = "The Azure region where the resource group will be created."
  type        = string
}

variable "tags" {
  description = "Tags to apply to networking resources."
  type        = map(string)
  default = {
    environment = "Terraform"
  }
}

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

variable "sku_name" {
  description = "The SKU name for the PostgreSQL server."
  type        = string
  default     = "B_Standard_B1ms"
}

variable "zone_count" {
  description = "The number of availability zones to use for the PostgreSQL server."
  type        = number
  default     = 1
}

variable "storage_mb" {
  description = "The storage size in MB for the PostgreSQL server."
  type        = number
  default     = 32768
}

variable "backup_retention_days" {
  description = "The number of days to retain backups for the PostgreSQL server."
  type        = number
  default     = 7
}

variable "geo_redundant_backup" {
  description = "Whether to enable geo-redundant backups for the PostgreSQL server."
  type        = bool
  default     = false
}

variable "high_availability_mode" {
  description = "The high availability mode for the PostgreSQL server."
  type        = string
  default     = "SameZone"
}

variable "subnet_id" {
  description = "The ID of the subnet to which the PostgreSQL server will be delegated."
  type        = string
}

variable "private_dns_zone_name" {
  description = "The name of the private DNS zone for the PostgreSQL server."
  type        = string
  default     = "privatelink.postgres.database.azure.com"
}

variable "maintenance_window_day_of_week" {
  description = "The day of the week for the maintenance window (0=Sunday, 6=Saturday)."
  type        = number
  default     = 0
}

variable "maintenance_window_start_hour" {
  description = "The start hour for the maintenance window."
  type        = number
  default     = 0
}

variable "maintenance_window_start_minute" {
  description = "The start minute for the maintenance window."
  type        = number
  default     = 0
}

variable "virtual_network" {
  description = "The virtual network object to link with the private DNS zone."
  type = object({
    name = string
    id   = string
  })
}