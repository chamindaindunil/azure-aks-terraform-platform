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

variable "k8s_version" {
  type = number
  default = 35
}

variable "dns_prefix" {
  type = string
}

variable "k8s_sku_tier" {
  type = string
  default = "Free"
}

variable "enable_default_autoscaling" {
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

variable "subnet_id" {
  type = string
}