terraform {
  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "stellarhubtfstate"
    container_name       = "tfstate"
    key                  = "stg/terraform.tfstate"
  }
}