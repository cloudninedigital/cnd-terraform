###
### ETL Function App: landing storage (+ BlobCreated events) + Key Vault + Python Function App (Flex Consumption).
###
### Copy into terraform/main.tf of an Azure ETL template project. Relies on the locals and the
### `observability` module from terraform/core.tf of that template.
###
### Triggers live in code (function_app.py):
###   * HTTP       -> main_http_event            (POST https://<app>.azurewebsites.net/api/refresh?code=...)
###   * Timer      -> main_scheduled             (schedule from REFRESH_SCHEDULE, NCRONTAB with seconds)
###   * New blob   -> main_landing_file_event    (Event Grid -> queue LANDING_QUEUE_NAME)
###

module "landing_zone" {
  source              = "github.com/cloudninedigital/cnd-terraform//AZURE/storage_landing_zone?ref=main"
  name                = "st${local.unique_short}"
  resource_group_name = local.resource_group_name
  location            = local.location
  containers          = ["landing", "processed", "archive"]

  # Route "BlobCreated" events in the landing container to a queue the Function listens on.
  blob_event_container = "landing"
  # blob_event_prefix  = "orders/"
  # blob_event_suffix  = ".csv"

  tags = local.tags
}

module "key_vault" {
  source              = "github.com/cloudninedigital/cnd-terraform//AZURE/key_vault?ref=main"
  name                = "kv${local.unique_short}"
  resource_group_name = local.resource_group_name
  location            = local.location

  # Created with value "changeme"; set the real value with:
  #   az keyvault secret set --vault-name <name> --name api-key --value '...'
  secret_names = ["api-key"]

  purge_protection_enabled = terraform.workspace == "prd"
  tags                     = local.tags
}

module "function_app" {
  source               = "github.com/cloudninedigital/cnd-terraform//AZURE/function_app_flex?ref=main"
  name                 = "func-${var.application_name}-${local.stage}-${random_string.suffix.result}"
  storage_account_name = "stfn${local.unique_short}"
  resource_group_name  = local.resource_group_name
  location             = local.location
  environment          = local.stage
  python_version       = "3.11"

  application_insights_connection_string = module.observability.application_insights_connection_string

  app_settings = {
    # Identity-based connection used by the queue trigger (connection="LandingStorage").
    LandingStorage__blobServiceUri  = module.landing_zone.primary_blob_endpoint
    LandingStorage__queueServiceUri = module.landing_zone.primary_queue_endpoint
    LANDING_STORAGE_ACCOUNT         = module.landing_zone.name
    LANDING_QUEUE_NAME              = module.landing_zone.blob_event_queue_name
    PROCESSED_CONTAINER             = "processed"

    REFRESH_SCHEDULE = "0 0 3 * * *" # every day at 03:00 UTC

    KEY_VAULT_URI = module.key_vault.vault_uri
    # Key Vault reference: resolved by the platform, read in code as os.environ["API_KEY"].
    API_KEY = "@Microsoft.KeyVault(SecretUri=${module.key_vault.secret_versionless_ids["api-key"]})"

    # Used when writing to a Fabric lakehouse (see main_fabric_workspace.tf).
    FABRIC_WORKSPACE_NAME = local.fabric_workspace_name
    FABRIC_LAKEHOUSE_NAME = "bronze"
  }

  role_assignments = {
    landing_blob  = { scope = module.landing_zone.id, role = "Storage Blob Data Contributor" }
    landing_queue = { scope = module.landing_zone.id, role = "Storage Queue Data Contributor" }
    key_vault     = { scope = module.key_vault.id, role = "Key Vault Secrets User" }
  }

  tags = local.tags
}

# CI reads this output to know where to deploy the Python code.
output "function_app_name" {
  value = module.function_app.name
}

output "landing_storage_account" {
  value = module.landing_zone.name
}

output "key_vault_name" {
  value = module.key_vault.name
}
