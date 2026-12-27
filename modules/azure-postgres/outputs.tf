output "postgreSQL_server_fqdn" {
  value = azurerm_postgresql_flexible_server.db_server.fqdn
}

output "postgreSQL_admin_username" {
  value = azurerm_postgresql_flexible_server.db_server.administrator_login
}

output "postgreSQL_admin_password" {
  value = azurerm_postgresql_flexible_server.db_server.administrator_password
  sensitive = true
}