terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "nextopsstg89"
    container_name       = "dev-tfstate"
    key                  = "dev.terraform.tfstate"
  }

}

provider "azurerm" {
  features {}
}
