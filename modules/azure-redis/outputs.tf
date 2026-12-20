output "redis_hostname" {
  value = azurerm_managed_redis.redis.hostname
}

output "redis_ssl_port" {
  value = azurerm_managed_redis.redis.default_database[0].port
}

output "redis_primary_access_key" {
  value = azurerm_managed_redis.redis.default_database[0].primary_access_key
  sensitive = true
}