output "postgreSQL_server_fqdn" {
  value = module.azure-postgres.postgreSQL_server_fqdn
}

output "postgreSQL_admin_username" {
  value = module.azure-postgres.postgreSQL_admin_username
}

output "postgreSQL_admin_password" {
  value     = module.azure-postgres.postgreSQL_admin_password
  sensitive = true
}

output "redis_hostname" {
  value = module.azure-redis.redis_hostname
}

output "redis_ssl_port" {
  value = module.azure-redis.redis_ssl_port
}

output "redis_primary_access_key" {
  value     = module.azure-redis.redis_primary_access_key
  sensitive = true
}

output "blob_primary_blob_endpoint" {
  value = module.azure-storage.blob_primary_blob_endpoint
}

output "blob_primary_access_key" {
  value     = module.azure-storage.blob_primary_access_key
  sensitive = true
}

output "kube_config" {
  value     = module.azure-aks.kube_config
  sensitive = true
}

output "keyvault_uri" {
  value = module.azure-keyvault.keyvault_uri
}

output "custom_domain_txt_records" {
  value = module.azure-fd.custom_domain_txt_records
}

output "api_gateway_url" {
  value = module.azure-apim.api_gateway_url
}

output "api_developer_portal_url" {
  value = module.azure-apim.api_developer_portal_url
}

output "acr_login_server" {
  value = module.azure-acr.acr_login_server
}

output "acr_admin_user" {
  value = module.azure-acr.acr_admin_user
}

output "acr_admin_password" {
  value     = module.azure-acr.acr_admin_password
  sensitive = true
}