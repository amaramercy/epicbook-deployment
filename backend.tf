terraform {
  backend "azurerm" {
    resource_group_name  = "tfstate-amah-rg"
    storage_account_name = "tfstateamah"
    container_name       = "tfstate"
    key                  = "amah-epicbook.tfstate"
  }
}
