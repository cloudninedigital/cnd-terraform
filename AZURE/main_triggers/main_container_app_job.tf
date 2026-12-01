###
### Scheduled Container Apps Job (the Azure equivalent of a Cloud Run Job) + Azure Container Registry.
###
### Copy into terraform/main.tf of an Azure ETL template project. Relies on the locals and the
### `observability` module from terraform/core.tf of that template.
###
### Image lifecycle:
###   1. First apply creates the job with a public quickstart image.
###   2. CI (deploy workflow) runs `az acr build` on the repo Dockerfile and
###      `az containerapp job update --image <acr>/<app>:<sha>` when `container_app_job_name` is an output.
###

module "container_registry" {
  source              = "github.com/cloudninedigital/cnd-terraform//AZURE/container_registry?ref=main"
  name                = "cr${local.unique_short}"
  resource_group_name = local.resource_group_name
  location            = local.location
  tags                = local.tags
}

module "etl_job" {
  source              = "github.com/cloudninedigital/cnd-terraform//AZURE/container_app_job?ref=main"
  name                = substr("job-${var.application_name}-${local.stage}", 0, 32)
  resource_group_name = local.resource_group_name
  location            = local.location
  environment         = local.stage

  log_analytics_workspace_id      = module.observability.log_analytics_workspace_id
  container_registry_id           = module.container_registry.id
  container_registry_login_server = module.container_registry.login_server

  cron_expression = "0 4 * * *" # 04:00 UTC daily; set to null for a manually started job
  timeout_seconds = 3600
  cpu             = 1
  memory          = "2Gi"

  env = {
    LOG_LEVEL = "INFO"
  }

  # Uncomment when main_function_app.tf (key_vault module) is also used:
  # key_vault_id         = module.key_vault.id
  # key_vault_secret_env = { API_KEY = module.key_vault.secret_versionless_ids["api-key"] }

  # Uncomment to give the job access to the landing storage:
  # role_assignments = {
  #   landing_blob = { scope = module.landing_zone.id, role = "Storage Blob Data Contributor" }
  # }

  tags = local.tags
}

# CI reads these outputs to build and roll out the container image.
output "container_registry_name" {
  value = module.container_registry.name
}

output "container_app_job_name" {
  value = module.etl_job.name
}
