variable "name" {
  description = "Name of workflow"
  type        = string
}

variable "description" {
  description = "Description of workflow"
  type        = string
}

variable "project" {
  description = "Project ID"
  type        = string
}

variable "dataset" {
  description = "BigQuery dataset to trigger workflow on"
  type        = string
  default     = ""
}

variable "table" {
  description = "BigQuery table (or table pattern) to trigger workflow on"
  type        = string
  default     = ""
}

variable "cloudfunctions" {
  description = "list of cloudfunction maps to execute in the flow"
  type        = list
  default     = [{name: "example_cf", table_updated: "some_dataset.iets"}]
}

variable "cloud_run_jobs" {
  description = "list of cloud run jobs maps to execute in the flow"
  type        = list
  default     = [{name: "example_crj", table_updated: "some_dataset.iets"}]
}

variable "cloud_run_job_timeout_seconds" {
  description = <<-EOT
    cloud_run_jobs workflows only: how long each job step waits for its job to finish
    before the workflow fails (the job itself keeps running, and later steps are skipped).
    Keep it above the longest job's own timeout_seconds plus startup time.
  EOT
  type        = number
  default     = 14400

  validation {
    condition     = var.cloud_run_job_timeout_seconds > 0 && var.cloud_run_job_timeout_seconds <= 31536000
    error_message = "cloud_run_job_timeout_seconds must be between 1 and 31536000 (the Workflows connector maximum)."
  }
}

variable "runtime_env_from_args" {
  description = <<-EOT
    cloud_run_jobs workflows only: environment variables to set on every job from the
    workflow's runtime argument, e.g. [{env = "CLIENT_ID", arg = "client_id"}] makes an
    execution started with {"client_id": "acme"} run each job with CLIENT_ID=acme.
    When the argument is missing (e.g. a scheduled run) the variable gets `default`.
    Only supported for http and schedule triggers; bq/gcs triggers receive an event instead.
  EOT
  type = list(object({
    env     = string
    arg     = string
    default = optional(string, "")
  }))
  default = []
}

variable "stage" {
  description = "development stage to be used"
  type        = string
  default     = "dev"
}
 
variable "dataform_project" {
  description = "project in which dataform runs"
  type = string
  default = "n.a."
}

variable "dataform_pipelines" {
  description = "list of dataform pipeline maps to execute in the flow"
  type        = list
  default     = [{name: "example_dp", tag: "example_tag", repository: "dataform_repo_example"}]
}

variable "create_trigger_bucket" {
  description = "whether or not to create the trigger bucket"
  type = bool
  default=false
}

variable "workflow_type" {
  description= <<-EOT
    Type of workflow (determines the template being used):
    - 'cf': cloud_functions one after the other;
    - 'cloud_run_jobs': cloud_run_jobs one after the other;
    - 'dataform': dataform_pipelines;
    - 'parallel_cf_crj': all cloud_functions (HTTP, gen2) at the same time, then the
      cloud_run_jobs one after the other (e.g. a dataform_cloud_run_job). Set
      cloud_run_jobs = [] or cloudfunctions = [] explicitly when one side is not used,
      since both variables have example defaults. http and schedule triggers only.
  EOT
  type = string
  default = "cf"
}

variable trigger_type {
  description = "Type of trigger used to start workflow. Available options: http, schedule, gcs, bq"
  type = string
  default = "http"
}

variable "region" {
  description = "Region of the workflow"
  type        = string
  default     = "europe-west3"
}

variable "functions_region" {
  description = "Region where Cloud functions are deployed."
  type = string
  default     = "europe-west3"
}

variable "cloud_run_jobs_region" {
  description = "Region where Cloud run jobs are deployed."
  type = string
  default     = "europe-west3"
}

variable "dataform_region" {
  description = "Region where dataform is deployed."
  type = string
  default     = "europe-west3"
}

variable "bucket_name" {
  description = "Name of bucket that triggers the workflow"
  type        = string
  default = ""
}

variable "schedule" {
  description = "The schedule on which to trigger the function."
  type        = string
  default     = "1 1 * * *"

}

variable "service_account_name" {
  description = "Name of service account to use for workflow"
  type        = string
}

variable "call_log_level" {
  description = "The log level to use for Cloud Workflow call logging. Valid values: CALL_LOG_LEVEL_UNSPECIFIED, LOG_ALL_CALLS, LOG_ERRORS_ONLY, LOG_NONE."
  type        = string
  default     = "LOG_ERRORS_ONLY"
}

variable "alert_on_failure" {
  description = "The schedule on which to trigger the function."
  type        = bool
  default     = false
}

variable "alert_email_addresses" {
  description = "email addresses to send notifications to"
  type = map(string)
  default = {
    cnd_alerts = "alerting@cloudninedigital.nl"
  }
}
