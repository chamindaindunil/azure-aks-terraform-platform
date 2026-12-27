module "azure-vnet" {
  source             = "../../modules/azure-vnet"
  environment        = var.environment
  location           = var.location
  vnet_address_space = var.vnet_address_space
  subnets            = var.subnets
  nsgs               = var.nsgs
  nsg_rules          = var.nsg_rules
}

module "azure-postgres" {
  source                          = "../../modules/azure-postgres"
  environment                     = var.environment
  location                        = var.location
  resource_group_name             = module.azure-vnet.resource_group_name
  subnet_id                       = module.azure-vnet.subnet_ids["data"]
  virtual_network                 = module.azure-vnet.virtual_network
  database_names                  = var.database_names
  postgresql_version              = var.postgresql_version
  sku_name                        = var.postgresql_sku_name
  zone_count                      = var.postgresql_zone_count
  storage_mb                      = var.postgresql_storage_mb
  backup_retention_days           = var.postgresql_backup_retention_days
  geo_redundant_backup            = var.postgresql_geo_redundant_backup
  high_availability_mode          = var.postgresql_high_availability_mode
  maintenance_window_day_of_week  = var.postgresql_maintenance_window_day_of_week
  maintenance_window_start_hour   = var.postgresql_maintenance_window_start_hour
  maintenance_window_start_minute = var.postgresql_maintenance_window_start_minute
}

module "azure-keyvault" {
  source              = "../../modules/azure-keyvault"
  environment         = var.environment
  location            = var.location
  resource_group_name = module.azure-vnet.resource_group_name
}

module "azure-storage" {
  source              = "../../modules/azure-storage"
  environment         = var.environment
  location            = var.location
  resource_group_name = module.azure-vnet.resource_group_name
  replication_type    = var.storage_replication_type
}

module "azure-redis" {
  source              = "../../modules/azure-redis"
  environment         = var.environment
  location            = var.location
  resource_group_name = module.azure-vnet.resource_group_name
  redis_sku_name      = var.redis_sku_name
  key_eviction_policy = var.key_eviction_policy
  virtual_network     = module.azure-vnet.virtual_network
  subnet_id           = module.azure-vnet.subnet_ids["app"]
}

module "azure-apim" {
  source              = "../../modules/azure-apim"
  environment         = var.environment
  location            = var.location
  resource_group_name = module.azure-vnet.resource_group_name
  publisher_name      = var.publisher_name
  publisher_email     = var.publisher_email
  apim_sku_name       = var.apim_sku_name
}

module "azure-aks" {
  source                     = "../../modules/azure-k8s"
  environment                = var.environment
  location                   = var.location
  resource_group_name        = module.azure-vnet.resource_group_name
  k8s_version                = var.k8s_version
  system_node_vmsku_size     = var.system_node_vmsku_size
  system_node_count          = var.system_node_count
  worker_node_vmsku_size     = var.worker_node_vmsku_size
  worker_node_count          = var.worker_node_count
  enable_default_autoscaling = var.enable_system_autoscaling
  enable_worker_autoscaling  = var.enable_worker_autoscaling
  subnet_id                  = module.azure-vnet.subnet_ids["app"]
  dns_prefix                 = var.dns_prefix
  node_os_disk_size_gb       = var.node_os_disk_size_gb
}

module "azure-acr" {
  source              = "../../modules/azure-registry"
  environment         = var.environment
  location            = var.location
  resource_group_name = module.azure-vnet.resource_group_name
  sku_name            = var.acr_sku_name
}

module "azure-fd" {
  source               = "../../modules/azure-frontdoor"
  environment          = var.environment
  resource_group_name  = module.azure-vnet.resource_group_name
  fd_sku_name          = var.fd_sku_name
  fd_response_timeout  = var.fd_response_timeout
  fd_endpoints         = var.fd_endpoints
  fd_origin_groups     = var.fd_origin_groups
  fd_origins           = var.fd_origins
  fd_domains           = var.fd_domains
  fd_routes            = var.fd_routes
  fd_waf_enabled       = var.fd_waf_enabled
  fd_waf_mode          = var.fd_waf_mode
  fd_waf_managed_rules = var.fd_waf_managed_rules
  fd_waf_custom_rules  = var.fd_waf_custom_rules
}