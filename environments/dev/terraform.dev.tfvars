# Subscription and Tenant IDs for Azure authentication
subscription_id = "5c90cb79-c794-4923-992f-63180bc7f04d"
tenant_id       = "774f23c7-7b7d-43bc-a2cd-b1ab70ba1eef"

# Environment and location settings for the Azure resources
environment = "stellarhub-dev"
location    = "Australia Central"

# Networking configuration for the virtual network, subnets, NSGs, and route tables
vnet_address_space = ["10.0.0.0/16"]
subnets = {
  dmz = {
    subnet_prefixes = ["10.0.0.0/24"]
  }
  app = {
    subnet_prefixes                 = ["10.0.1.0/24"]
    default_outbound_access_enabled = false
  }
  data = {
    subnet_prefixes = ["10.0.2.0/24"]
    delegation = {
      name = "postgres-delegation"
      service_delegation = {
        name    = "Microsoft.DBforPostgreSQL/flexibleServers"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
    default_outbound_access_enabled               = false
    private_endpoint_network_policies             = "Enabled"
    private_link_service_network_policies_enabled = true
  }
}
nsgs = ["dmz", "app", "data"]
nsg_rules = {
  dmz-ssh = {
    nsg_name                   = "dmz"
    name                       = "AllowSSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  app-http = {
    nsg_name                   = "app"
    name                       = "AllowHTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "10.0.1.0/24"
    destination_address_prefix = "*"
  }
  app-https = {
    nsg_name                   = "app"
    name                       = "AllowHTTPS"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "10.0.1.0/24"
    destination_address_prefix = "*"
  }
  data-postgres = {
    nsg_name                   = "data"
    name                       = "AllowPostgres"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = "10.0.2.0/24"
    destination_address_prefix = "*"
  }
}

# PostgreSQL configuration for the Azure PostgreSQL Flexible Server
postgresql_version                         = "13"
postgresql_sku_name                        = "B_Standard_B1ms"
postgresql_zone_count                      = 1
postgresql_storage_mb                      = 32768
postgresql_backup_retention_days           = 7
postgresql_geo_redundant_backup            = false
postgresql_high_availability_mode          = "SameZone"
postgresql_maintenance_window_day_of_week  = 0
postgresql_maintenance_window_start_hour   = 0
postgresql_maintenance_window_start_minute = 0
database_names                             = ["customer", "order", "inventory"]

publisher_name  = "Stellarhub"
publisher_email = "admin@stellarhub.com"
apim_sku_name   = "Developer_1"

dns_prefix                = ""
k8s_version               = 35
enable_system_autoscaling = true
enable_worker_autoscaling = true
system_node_count         = 1
worker_node_count         = 1
system_node_vmsku_size    = "Standard_DS2_v2"
worker_node_vmsku_size    = "Standard_DS2_v2"
node_os_disk_size_gb      = 64

acr_sku_name = "Basic"

fd_sku_name  = "Standard_AzureFrontDoor"
fd_endpoints = ["primary"]
fd_origin_groups = {
  "api" = {
    session_affinity = false
  }
}
fd_origins = {
  "api" = {
    origin_group = "api"
    host_name    = "api.stellarhub.com"
  }
}

fd_domains = {
  "api" = {
    host_name = "api.stellarhub.com"
    routes    = ["api"]
  }
}

fd_routes = {
  "api" = {
    endpoint     = "primary"
    origin_group = "api"
    origins      = ["api"]
    domains      = ["api"]
    host_name    = "api.stellarhub.com"
    patterns     = ["/*"]
    weight       = 1
  }
}