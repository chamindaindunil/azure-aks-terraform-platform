resource "azurerm_private_endpoint" "endpoint" {
  name = var.name
  location = var.location
  resource_group_name = var.resource_group_name
  subnet_id = var.subnet_id

  private_service_connection {
    name = "${var.name}-private-connection"
    private_connection_resource_id = var.private_connection_resource_id
    subresource_names = var.subresource_names
    is_manual_connection = false
  }

  private_dns_zone_group {
    name = "${var.name}-dns-zone-group"
    private_dns_zone_ids = [ azurerm_private_dns_zone.private_dns_zone.id ]
  }

  tags = var.tags
}

resource "azurerm_private_dns_zone" "private_dns_zone" {
  name                = var.private_dns_zone_name
  resource_group_name = var.resource_group_name

  tags = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "private_dns_zone_link" {
  name                  = var.virtual_network.name
  private_dns_zone_id   = azurerm_private_dns_zone.private_dns_zone.id
  virtual_network_id    = var.virtual_network.id
}