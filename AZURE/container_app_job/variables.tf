variable "name" {
  description = "Job name: lowercase letters, numbers and '-', max 32 characters."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,30}[a-z0-9]$", var.name))
    error_message = "Container App Job names must be lowercase letters, numbers and '-', 2-32 characters."
  }
}

variable "resource_group_name" {
  description = "Resource group in which to create the job."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "environment" {
  description = "Stage name exposed to the container as ENVIRONMENT (usually terraform.workspace)."
  type        = string
}

variable "container_app_environment_id" {
  description = "Existing Container Apps environment to use. When null, a new environment is created."
  type        = string
  default     = null
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace for a newly created Container Apps environment."
  type        = string
  default     = null
}

variable "image" {
  description = "Image used when the job is first created. Afterwards CI updates the image (Terraform ignores changes)."
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart-jobs:latest"
}

variable "container_registry_id" {
  description = "ACR resource id; the job identity gets AcrPull on it."
  type        = string
  default     = null
}

variable "container_registry_login_server" {
  description = "ACR login server (e.g. myacr.azurecr.io) to pull images from with the job identity."
  type        = string
  default     = null
}

variable "cron_expression" {
  description = "Cron schedule in UTC (e.g. \"0 3 * * *\"). null creates a manually triggered job (az containerapp job start)."
  type        = string
  default     = null
}

variable "parallelism" {
  description = "Number of replicas per execution."
  type        = number
  default     = 1
}

variable "timeout_seconds" {
  description = "Maximum run time of a replica in seconds."
  type        = number
  default     = 3600
}

variable "retry_limit" {
  description = "Number of retries of a failed replica."
  type        = number
  default     = 1
}

variable "cpu" {
  description = "vCPU per replica (0.25 - 4). cpu/memory must be a valid pair, e.g. 0.5/1Gi, 1/2Gi, 2/4Gi."
  type        = number
  default     = 0.5
}

variable "memory" {
  description = "Memory per replica, e.g. \"1Gi\"."
  type        = string
  default     = "1Gi"
}

variable "command" {
  description = "Optional container command override."
  type        = list(string)
  default     = null
}

variable "args" {
  description = "Optional container args."
  type        = list(string)
  default     = null
}

variable "env" {
  description = "Plain environment variables."
  type        = map(string)
  default     = {}
}

variable "key_vault_id" {
  description = "Key Vault id; the job identity gets 'Key Vault Secrets User' on it."
  type        = string
  default     = null
}

variable "key_vault_secret_env" {
  description = "Map of ENV_VAR_NAME => versionless Key Vault secret id, exposed as secret environment variables."
  type        = map(string)
  default     = {}
}

variable "role_assignments" {
  description = "Extra role assignments for the job identity: map of <static label> => { scope, role }."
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
