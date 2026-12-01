variable "name" {
  description = "Storage account name: 3-24 lowercase letters/numbers, globally unique."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Storage account names must be 3-24 lowercase letters and numbers."
  }
}

variable "resource_group_name" {
  description = "Resource group in which to create the storage account."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "containers" {
  description = "Blob containers to create (e.g. [\"landing\", \"processed\", \"archive\"])."
  type        = list(string)
  default     = ["landing", "processed"]
}

variable "replication_type" {
  description = "LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS."
  type        = string
  default     = "LRS"
}

variable "enable_hierarchical_namespace" {
  description = "Enable ADLS Gen2 (hierarchical namespace), e.g. for Fabric/OneLake shortcuts with folder semantics. Cannot be changed after creation."
  type        = bool
  default     = true
}

variable "shared_access_key_enabled" {
  description = "Allow shared key (account key / SAS) access. Keep true when Event Grid delivers to a queue in this account without a delivery identity."
  type        = bool
  default     = true
}

variable "soft_delete_retention_days" {
  description = "Soft delete retention for blobs and containers."
  type        = number
  default     = 7
}

variable "delete_blobs_after_days" {
  description = "If set, a lifecycle rule deletes block blobs older than this many days (limited to lifecycle_prefixes)."
  type        = number
  default     = null
}

variable "lifecycle_prefixes" {
  description = "Blob prefixes (\"container/path\") the delete lifecycle rule applies to."
  type        = list(string)
  default     = ["landing/"]
}

variable "blob_event_container" {
  description = "If set, BlobCreated events in this container are routed through Event Grid to a storage queue."
  type        = string
  default     = null
}

variable "blob_event_prefix" {
  description = "Optional path prefix inside blob_event_container to filter events on (e.g. \"orders/\")."
  type        = string
  default     = ""
}

variable "blob_event_suffix" {
  description = "Optional suffix to filter events on (e.g. \".csv\"). null means no suffix filter."
  type        = string
  default     = null
}

variable "blob_event_queue_name" {
  description = "Name of the storage queue receiving the BlobCreated events."
  type        = string
  default     = "blob-created"
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
