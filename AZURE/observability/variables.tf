variable "name" {
  description = "Base name for the Log Analytics workspace and Application Insights (e.g. \"my-etl-dev\")."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group in which to create the resources."
  type        = string
}

variable "location" {
  description = "Azure region (e.g. \"westeurope\")."
  type        = string
}

variable "retention_in_days" {
  description = "Log retention in days (30-730)."
  type        = number
  default     = 30
}

variable "daily_quota_gb" {
  description = "Daily ingestion cap in GB for Log Analytics. -1 means unlimited."
  type        = number
  default     = -1
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
