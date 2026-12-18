data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "vault" {
  name = "${var.environment}-vault"
  location                    = var.location
  resource_group_name         = var.resource_group_name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  sku_name                    = "standard"
  enabled_for_disk_encryption = true
  enabled_for_deployment      = true

  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    key_permissions = [
      "Get",
      "List",
      "Create",
      "Delete",
      "Update",
      "WrapKey",
      "UnwrapKey",
      "Decrypt",
      "Encrypt",
      "Recover",
      "Backup",
      "Restore",
      "Import",
    ]

    secret_permissions = [
      "Get",
      "List",
      "Set",
      "Delete",
      "Purge",
      "Recover",
      "Backup",
      "Restore",
    ]
  }

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [
      network_acls, access_policy
    ]
  }

  tags = var.tags
}