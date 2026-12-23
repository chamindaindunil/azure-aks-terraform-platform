locals {
  acr_name = substr(
    join("", regexall("[a-z0-9]", lower("${var.environment}registry"))),
    0,
    50
  )
}

resource "azurerm_container_registry" "acr" {
  name                = local.acr_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku_name
  admin_enabled       = true

  tags = var.tags
}