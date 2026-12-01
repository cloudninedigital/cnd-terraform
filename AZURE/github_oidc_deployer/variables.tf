variable "display_name" {
  description = "Display name of the app registration, e.g. \"github-my-etl-deployer\"."
  type        = string
}

variable "github_repository" {
  description = "GitHub repository in \"owner/name\" form, e.g. \"cloudninedigital/my-etl\"."
  type        = string
  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "Use the \"owner/name\" form."
  }
}

variable "github_environments" {
  description = "GitHub environments whose jobs may log in (one federated credential each)."
  type        = list(string)
  default     = ["dev", "stg", "prd"]
}

variable "allow_pull_requests" {
  description = "Allow pull request workflows to log in (for terraform plan)."
  type        = bool
  default     = true
}

variable "create_client_secret" {
  description = "Also create a client secret (fallback for when OIDC cannot be used). Prefer OIDC."
  type        = bool
  default     = false
}

variable "owners" {
  description = "Extra owner object ids for the app registration."
  type        = list(string)
  default     = []
}

variable "role_assignments" {
  description = "Azure role assignments for the deployer: map of <static label> => { scope, role }."
  type = map(object({
    scope = string
    role  = string
  }))
  default = {}
}
