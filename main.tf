
terraform {
  required_version = ">= 1.11"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Use the Storage Account and container created by bootstrap.
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "demotfstate123456"
    container_name       = "tfstate"
    key                  = "demo-terraform/terraform.tfstate"
    use_azuread_auth     = true
    use_oidc         = true
  }
}

provider "azurerm" {
  features {}

  # Avoid automatic registration of unrelated providers.
  # Ensure required resource providers are registered separately.
  resource_provider_registrations = "none"
}

variable "location" {
  type        = string
  description = "Azure region for the demo resources"
  default     = "Central India"
}

variable "storage_account_name" {
  type        = string
  description = "Globally unique name for the demo Storage Account"
  default     = "hemanthappstorage123"
}

variable "container_name" {
  type        = string
  description = "Name of the demo Blob Container"
  default     = "application-data"
}

resource "azurerm_resource_group" "demo" {
  name     = "rg-demo-application"
  location = var.location

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
    Branch      = "test-change-production-branch"
    Location    = "hyderabad"
  }
}

resource "azurerm_storage_account" "demo" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled     = true
  allow_nested_items_to_be_public = false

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
    Environment = "dev"
    ManagedBy   = "terraform"
    Branch      = "test-change-production-branch"
  }
}

resource "azurerm_storage_container" "demo" {
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.demo.id
  container_access_type = "private"
}

output "storage_account_name" {
  value = azurerm_storage_account.demo.name
}

output "container_name" {
  value = azurerm_storage_container.demo.name
}

output "storage_account_id" {
  value = azurerm_storage_account.demo.id
}
