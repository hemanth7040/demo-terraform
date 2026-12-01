
terraform {
  required_version = ">= 1.11"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Azure Blob Storage remote backend
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "demotfstate123456"
    container_name       = "tfstate"
    key                  = "demo-terraform/terraform.tfstate"

    # GitHub Actions OIDC authentication
    use_oidc         = true
    use_azuread_auth = true
    use_cli          = false

    tenant_id       = "9f122c03-d548-4dba-b627-df017ff29650"
    client_id       = "20119083-f08d-4854-899c-3ddcdc8cbb85"
    subscription_id = "d53f30ad-dce4-4346-a05f-741be2709900"
  }
}

# Azure provider
provider "azurerm" {
  features {}

  # Prevent registration attempts for unrelated resource providers.
  resource_provider_registrations = "none"
}

# Variables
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

# Resource Group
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

# Azure Storage Account
resource "azurerm_storage_account" "demo" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.demo.name
  location                 = azurerm_resource_group.demo.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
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

# Private Blob Container
resource "azurerm_storage_container" "demo" {
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.demo.id
  container_access_type = "private"
}

# Outputs
output "storage_account_name" {
  value = azurerm_storage_account.demo.name
}

output "container_name" {
  value = azurerm_storage_container.demo.name
}

output "storage_account_id" {
  value = azurerm_storage_account.demo.id
}
