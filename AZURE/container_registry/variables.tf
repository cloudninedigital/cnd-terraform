variable "name" {
  description = "Registry name: 5-50 letters and numbers, globally unique."
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.name))
    error_message = "Container registry names must be 5-50 letters and numbers."
  }
}

variable "resource_group_name" {
  description = "Resource group in which to create the registry."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "sku" {
  description = "Basic, Standard or Premium."
  type        = string
  default     = "Basic"
}

variable "push_principal_ids" {
  description = "Map of <static label> => principal (object) id that gets AcrPush."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
