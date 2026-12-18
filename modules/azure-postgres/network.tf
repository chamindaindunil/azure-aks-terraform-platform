# Create a private DNS zone for the PostgreSQL Flexible Server
resource "azurerm_private_dns_zone" "postgresql_private_dns_zone" {
  name                = "${var.environment}.postgres.database.azure.com"
  resource_group_name = var.resource_group_name

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "postgresql_private_dns_zone_link" {
  name                  = var.virtual_network.name
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.postgresql_private_dns_zone.name
  virtual_network_id    = var.virtual_network.id
}