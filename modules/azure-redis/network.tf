module "private-endpoint" {
  source = "../azure-endpoint"
  name = "${var.environment}-redis"
  location = var.location
  resource_group_name = var.resource_group_name
  virtual_network = var.virtual_network
  subnet_id = var.subnet_id
  private_dns_zone_name = "${var.environment}.redis.cache.azure.com"
  private_connection_resource_id = azurerm_managed_redis.redis.id
  subresource_names = [ "redisEnterprise" ]
  tags = var.tags
}