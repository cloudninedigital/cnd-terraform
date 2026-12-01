variable "name" {
  description = "Capacity name: 3-63 lowercase letters and numbers, starting with a letter. This is also the display name in Fabric."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9]{2,62}$", var.name))
    error_message = "Fabric capacity names must be 3-63 lowercase letters and numbers and start with a letter."
  }
}

variable "resource_group_name" {
  description = "Resource group in which to create the capacity."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "sku" {
  description = "Capacity size: F2, F4, F8, F16, F32, F64, ..."
  type        = string
  default     = "F2"
}

variable "administration_members" {
  description = "Capacity admins: user principal names (name@domain) and/or object ids of service principals. Include the Terraform deployer so it can assign workspaces to the capacity."
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to all resources."
  type        = map(string)
  default     = {}
}
