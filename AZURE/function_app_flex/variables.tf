variable "name" {
  description = "Function App name (globally unique, becomes <name>.azurewebsites.net)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group in which to create the Function App."
  type        = string
}

variable "location" {
  description = "Azure region. Flex Consumption is not available in every region (westeurope / northeurope are)."
  type        = string
}

variable "storage_account_name" {
  description = "Name of the host storage account: 3-24 lowercase letters/numbers, globally unique."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account names must be 3-24 lowercase letters and numbers."
  }
}

variable "python_version" {
  description = "Python version: 3.10, 3.11 or 3.12."
  type        = string
  default     = "3.11"
}

variable "maximum_instance_count" {
  description = "Maximum number of instances the app can scale out to (40-1000)."
  type        = number
  default     = 40
}

variable "instance_memory_in_mb" {
  description = "Instance memory size: 512, 2048 or 4096."
  type        = number
  default     = 2048
}

variable "application_insights_connection_string" {
  description = "Application Insights connection string (see the observability module)."
  type        = string
  default     = null
  sensitive   = true
}

variable "environment" {
  description = "Stage name exposed to the code as ENVIRONMENT (usually terraform.workspace)."
  type        = string
}

variable "app_settings" {
  description = "Extra app settings (environment variables). Use \"@Microsoft.KeyVault(SecretUri=...)\" values for secrets."
  type        = map(string)
  default     = {}
}

variable "role_assignments" {
  description = "Extra role assignments for the Function identity: map of <static label> => { scope, role }."
  type = map(object({
    scope = string
    role  = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
