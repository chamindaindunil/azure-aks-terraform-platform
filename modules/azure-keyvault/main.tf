data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "vault" {
  name = "${var.environment}-vault"
  location                    = var.location
  resource_group_name         = var.resource_group_name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  rbac_authorization_enabled  = true
  sku_name                    = "standard"
  enabled_for_disk_encryption = true
  enabled_for_deployment      = true

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = var.key_vault_allowed_ips
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [network_acls]
  }

  tags = var.tags
}
