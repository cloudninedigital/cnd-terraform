variable "name" {
  description = "Workspace display name, e.g. \"My ETL (dev)\". Include the stage so every workspace is unique."
  type        = string
}

variable "description" {
  description = "Workspace description."
  type        = string
  default     = "Managed by Terraform"
}

variable "capacity_name" {
  description = "Display name of the Fabric capacity to assign the workspace to (see fabric_capacity module). null leaves it unassigned."
  type        = string
  default     = null
}

variable "create_workspace_identity" {
  description = "Create a workspace identity (used e.g. for trusted access to ADLS Gen2 shortcuts)."
  type        = bool
  default     = false
}

variable "role_assignments" {
  description = <<EOT
Workspace role assignments: map of <static label> => {
  principal_id   = object id of the user / group / service principal (e.g. a Function's managed identity)
  principal_type = "User", "Group" or "ServicePrincipal"
  role           = "Admin", "Member", "Contributor" or "Viewer"
}
EOT
  type = map(object({
    principal_id   = string
    principal_type = string
    role           = string
  }))
  default = {}
}

variable "lakehouses" {
  description = "Lakehouses to create (letters, numbers and underscores only), e.g. [\"bronze\", \"silver\", \"gold\"]."
  type        = list(string)
  default     = []
}

variable "lakehouse_enable_schemas" {
  description = "Create lakehouses with schema support."
  type        = bool
  default     = true
}

variable "warehouses" {
  description = "Warehouses to create."
  type        = list(string)
  default     = []
}

variable "notebooks" {
  description = "Map of notebook display name => path to an .ipynb file."
  type        = map(string)
  default     = {}
}

variable "data_pipelines" {
  description = "Map of data pipeline display name => path to a pipeline-content.json file."
  type        = map(string)
  default     = {}
}
