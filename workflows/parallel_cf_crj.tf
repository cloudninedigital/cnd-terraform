## workflow_type = "parallel_cf_crj"
##
## Step 1: call every HTTP Cloud Function (gen2) in var.cloudfunctions at the same
##         time (parallel branches). The step fails as soon as one function
##         returns an error, so step 2 never runs on incomplete data.
## Step 2: run every Cloud Run job in var.cloud_run_jobs one after the other and
##         wait for each execution to finish (e.g. a dataform_cloud_run_job).
##
## Built with jsonencode instead of a .tftpl template, so the definition is always
## valid JSON. "$${...}" is a literal Workflows expression, not Terraform.

locals {
  runs_cloud_run_jobs = contains(["cloud_run_jobs", "parallel_cf_crj"], var.workflow_type)

  parallel_cf_crj_function_steps = {
    for index, cf in var.cloudfunctions : index => [
      {
        "call_${replace(cf.name, "-", "_")}" = {
          call = "http.post"
          args = {
            url     = "https://${replace(cf.name, "_", "-")}-${data.google_project.project.number}.${var.functions_region}.run.app"
            timeout = 1800.0
            body = {
              workflow_execution_id = "$${sys.get_env(\"GOOGLE_CLOUD_WORKFLOW_EXECUTION_ID\")}"
            }
            auth = { type = "OIDC" }
          }
          result = "cf_result"
        }
      },
      {
        "log_${replace(cf.name, "-", "_")}" = {
          call = "sys.log"
          args = {
            severity = "INFO"
            json = {
              step     = "cloud_function"
              function = cf.name
              code     = "$${cf_result.code}"
              output   = "$${cf_result.body}"
            }
          }
        }
      }
    ]
  }

  # A parallel step needs at least two branches: one function is called directly.
  # jsonencode/jsondecode keeps both sides of the conditional the same type.
  parallel_cf_crj_function_stage = jsondecode(length(var.cloudfunctions) == 0 ? "[]" : length(var.cloudfunctions) == 1 ? jsonencode(local.parallel_cf_crj_function_steps[0]) : jsonencode([
    {
      run_cloud_functions_in_parallel = {
        parallel = {
          branches = [
            for index, cf in var.cloudfunctions : {
              "branch_${replace(cf.name, "-", "_")}" = {
                steps = local.parallel_cf_crj_function_steps[index]
              }
            }
          ]
        }
      }
    }
  ]))

  parallel_cf_crj_job_stage = flatten([
    for index, crj in var.cloud_run_jobs : [
      {
        "run_job_${index}" = {
          call = "googleapis.run.v2.projects.locations.jobs.run"
          args = {
            name = "projects/${var.project}/locations/${var.cloud_run_jobs_region}/jobs/${crj.name}"
            connector_params = {
              timeout = var.cloud_run_job_timeout_seconds
            }
          }
          result = "job_${index}_result"
        }
      },
      {
        "log_job_${index}" = {
          call = "sys.log"
          args = {
            severity = "INFO"
            json = {
              step   = "cloud_run_job"
              job    = crj.name
              output = "$${job_${index}_result}"
            }
          }
        }
      }
    ]
  ])

  parallel_cf_crj_source = jsonencode({
    main = {
      steps = concat(
        local.parallel_cf_crj_function_stage,
        local.parallel_cf_crj_job_stage,
        [{ done = { return = "Cloud functions and cloud run jobs finished successfully." } }]
      )
    }
  })
}

# http.post with OIDC auth: the Workflows service agent mints the ID token as the
# workflow's service account. In a fresh project it lacks that right on a
# service account created by Terraform ("IAM permission denied for service account").
resource "google_service_account_iam_member" "workflows_agent_token_creator" {
  count              = var.workflow_type == "parallel_cf_crj" && length(var.cloudfunctions) > 0 ? 1 : 0
  service_account_id = google_service_account.workflows_service_account.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-workflows.iam.gserviceaccount.com"
}
