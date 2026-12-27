locals {
  # Remove all non-alphanumeric characters and convert to lowercase
  sanitized_env = lower(join("", regexall("[a-zA-Z0-9]+", var.environment)))
  # Truncate to ensure total length with 'blob' suffix does not exceed 24
  # 19 chars + 'blob' (4 chars) = 23 chars, always under the 24-char limit
  storage_name  = substr(local.sanitized_env, 0, 19)
}

resource "azurerm_storage_account" "blob" {
  name                            = "${local.storage_name}blob"
  location                        = var.location
  resource_group_name             = var.resource_group_name
  account_tier                    = "Standard"
  account_replication_type        = var.replication_type
  allow_nested_items_to_be_public = true
  https_traffic_only_enabled      = true
  public_network_access           = "Enabled"

  blob_properties {
    versioning_enabled = true
  }

  tags = var.tags

}

resource "azurerm_storage_container" "containers" {
  for_each = {
    images = "blob"
    files  = "private"
  }

  name                  = each.key
  storage_account_id    = azurerm_storage_account.blob.id
  container_access_type = each.value
}