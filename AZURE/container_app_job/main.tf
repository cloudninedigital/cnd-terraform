terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.30"
    }
  }
}

###
### Container Apps Job: the Azure equivalent of a Cloud Run Job.
### Use it for long-running / heavy ETL that does not fit in a Function (> 10 min, big memory, custom deps).
###
### The image is owned by CI after the first apply: CI builds with `az acr build` and runs
### `az containerapp job update --image ...`. Terraform ignores later image changes so a
### `terraform apply` never rolls the job back to the bootstrap image.
###

locals {
  create_environment = var.container_app_environment_id == null
  environment_id     = local.create_environment ? azurerm_container_app_environment.this[0].id : var.container_app_environment_id
  # Container Apps secret names: lowercase letters, numbers and '-'.
  secret_env = { for env_name, secret_id in var.key_vault_secret_env : env_name => {
    secret_name = lower(replace(env_name, "_", "-"))
    secret_id   = secret_id
  } }
}

resource "azurerm_user_assigned_identity" "this" {
  name                = "${var.name}-id"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_role_assignment" "acr_pull" {
  count                = var.container_registry_id == null ? 0 : 1
  scope                = var.container_registry_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
}

resource "azurerm_role_assignment" "key_vault_secrets_user" {
  count                = var.key_vault_id == null ? 0 : 1
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
}

resource "azurerm_role_assignment" "extra" {
  for_each             = var.role_assignments
  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = azurerm_user_assigned_identity.this.principal_id
}

resource "azurerm_container_app_environment" "this" {
  count                      = local.create_environment ? 1 : 0
  name                       = "${var.name}-env"
  resource_group_name        = var.resource_group_name
  location                   = var.location
  log_analytics_workspace_id = var.log_analytics_workspace_id
  tags                       = var.tags
}

resource "azurerm_container_app_job" "this" {
  name                         = var.name
  resource_group_name          = var.resource_group_name
  location                     = var.location
  container_app_environment_id = local.environment_id
  replica_timeout_in_seconds   = var.timeout_seconds
  replica_retry_limit          = var.retry_limit
  tags                         = var.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.this.id]
  }

  dynamic "schedule_trigger_config" {
    for_each = var.cron_expression == null ? [] : [1]
    content {
      cron_expression          = var.cron_expression
      parallelism              = var.parallelism
      replica_completion_count = var.parallelism
    }
  }

  dynamic "manual_trigger_config" {
    for_each = var.cron_expression == null ? [1] : []
    content {
      parallelism              = var.parallelism
      replica_completion_count = var.parallelism
    }
  }

  dynamic "registry" {
    for_each = var.container_registry_login_server == null ? [] : [1]
    content {
      server   = var.container_registry_login_server
      identity = azurerm_user_assigned_identity.this.id
    }
  }

  dynamic "secret" {
    for_each = local.secret_env
    content {
      name                = secret.value.secret_name
      key_vault_secret_id = secret.value.secret_id
      identity            = azurerm_user_assigned_identity.this.id
    }
  }

  template {
    container {
      name    = "main"
      image   = var.image
      cpu     = var.cpu
      memory  = var.memory
      command = var.command
      args    = var.args

      env {
        name  = "ENVIRONMENT"
        value = var.environment
      }

      # Lets DefaultAzureCredential pick the user-assigned identity.
      env {
        name  = "AZURE_CLIENT_ID"
        value = azurerm_user_assigned_identity.this.client_id
      }

      dynamic "env" {
        for_each = var.env
        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = local.secret_env
        content {
          name        = env.key
          secret_name = env.value.secret_name
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [template[0].container[0].image]
  }

  depends_on = [
    azurerm_role_assignment.acr_pull,
    azurerm_role_assignment.key_vault_secrets_user,
  ]
}
