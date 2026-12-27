resource "azurerm_managed_redis" "redis" {
  name = "${var.environment}-redis"
  location = var.location
  resource_group_name = var.resource_group_name
  sku_name = var.redis_sku_name
  public_network_access = "Disabled"

  default_database {
    access_keys_authentication_enabled = true
    eviction_policy = var.key_eviction_policy
  }

  tags = var.tags
}