variable "name" {
  description = "Key Vault name: 3-24 letters, numbers and hyphens, globally unique."
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "Key Vault names must be 3-24 characters, start with a letter and contain only letters, numbers and hyphens."
  }
}

variable "resource_group_name" {
  description = "Resource group in which to create the Key Vault."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "secret_names" {
  description = "Secrets to create with a placeholder value. Set the real values outside Terraform."
  type        = list(string)
  default     = []
}

variable "secret_reader_principal_ids" {
  description = "Map of <static label> => principal (object) id that gets 'Key Vault Secrets User'. Use static keys so it works with ids only known after apply."
  type        = map(string)
  default     = {}
}

variable "secret_admin_principal_ids" {
  description = "Map of <static label> => principal (object) id that gets 'Key Vault Secrets Officer' (e.g. a developer group)."
  type        = map(string)
  default     = {}
}

variable "purge_protection_enabled" {
  description = "Enable purge protection. Recommended for production, but it blocks re-creating a vault with the same name for the retention period."
  type        = bool
  default     = false
}

variable "soft_delete_retention_days" {
  description = "Soft delete retention (7-90 days)."
  type        = number
  default     = 7
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
