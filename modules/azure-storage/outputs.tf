output "blob_primary_blob_endpoint" {
  value = azurerm_storage_account.blob.primary_blob_endpoint
}

output "blob_primary_access_key" {
  value = azurerm_storage_account.blob.primary_access_key
  sensitive = true
}