
# Bootstrap: creates Azure Storage Account and Blob Container
# for Terraform remote state.
# Run ONCE locally using az login and local Terraform state.

terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  resource_provider_registrations = "none"
}

# Resource Group for Terraform state
resource "azurerm_resource_group" "state" {
  name     = "rg-terraform-state"
  location = var.location

  tags = {
    Purpose   = "terraform-state"
    ManagedBy = "terraform-bootstrap"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Storage Account for Terraform state
resource "azurerm_storage_account" "state" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.state.name
  location                 = azurerm_resource_group.state.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  # Enable blob versioning and soft delete.
  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  tags = {
    Purpose   = "terraform-state"
    ManagedBy = "terraform-bootstrap"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Private Blob Container
resource "azurerm_storage_container" "state" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.state.id
  container_access_type = "private"
}

# Outputs
output "resource_group_name" {
  value = azurerm_resource_group.state.name
}

output "storage_account_name" {
  value = azurerm_storage_account.state.name
}

output "container_name" {
  value = azurerm_storage_container.state.name
}

output "storage_account_id" {
  value = azurerm_storage_account.state.id
}
