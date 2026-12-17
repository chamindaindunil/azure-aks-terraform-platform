resource "random_password" "db_admin_password" {
  length           = 16
  special          = true
  override_special = "!@#$%^&*()-_=+[]{}<>:?"
}

resource "azurerm_postgresql_flexible_server" "db_server" {
  name                = "${var.environment}-db-server"
  location            = var.location
  resource_group_name = var.resource_group_name
  version             = var.postgresql_version
  administrator_login = "dbadmin"
  administrator_password = random_password.db_admin_password.result
  sku_name   = var.sku_name
  delegated_subnet_id = var.subnet_id
  public_network_access_enabled = false
  private_dns_zone_id = azurerm_private_dns_zone.postgresql_private_dns_zone.id
  backup_retention_days = var.backup_retention_days
  geo_redundant_backup_enabled = var.geo_redundant_backup
  zone = var.zone_count
  storage_mb = var.storage_mb

  high_availability {
    mode = var.high_availability_mode
  }

  maintenance_window {
    day_of_week   = var.maintenance_window_day_of_week
    start_hour    = var.maintenance_window_start_hour
    start_minute  = var.maintenance_window_start_minute
  }

  tags = var.tags

  depends_on = [random_password.db_admin_password, azurerm_private_dns_zone.postgresql_private_dns_zone]
}

resource "azurerm_postgresql_flexible_server_database" "db" {
  for_each = toset(var.database_names)

  name        = each.value
  server_id   = azurerm_postgresql_flexible_server.db_server.id
  charset     = "UTF8"
  collation   = "en_US.UTF8"

  depends_on  = [azurerm_postgresql_flexible_server.db_server]
}
