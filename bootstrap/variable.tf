
variable "location" {
  description = "Azure region for Terraform state"
  type        = string
  default     = "Central India"
}

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name (3-24 lowercase letters and numbers)"
  type        = string
  default     = "demotfstate123456"
}
