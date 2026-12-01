terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.42"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9"
    }
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  name                       = var.name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = var.purge_protection_enabled
  soft_delete_retention_days = var.soft_delete_retention_days
  tags                       = var.tags
}

# The identity running Terraform (you locally, the GitHub OIDC app in CI) can manage secrets.
resource "azurerm_role_assignment" "deployer_secrets_officer" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "admins" {
  for_each             = var.secret_admin_principal_ids
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = each.value
}

resource "azurerm_role_assignment" "readers" {
  for_each             = var.secret_reader_principal_ids
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = each.value
}

# RBAC assignments take a little while to propagate before secrets can be written.
resource "time_sleep" "rbac_propagation" {
  count           = length(var.secret_names) > 0 ? 1 : 0
  depends_on      = [azurerm_role_assignment.deployer_secrets_officer]
  create_duration = "60s"
}

# Placeholder secrets: Terraform creates them, the real values are set afterwards
# (portal / `az keyvault secret set`) and are never overwritten by Terraform.
resource "azurerm_key_vault_secret" "placeholders" {
  for_each     = toset(var.secret_names)
  name         = each.value
  value        = "changeme"
  key_vault_id = azurerm_key_vault.this.id

  lifecycle {
    ignore_changes = [value, tags]
  }

  depends_on = [time_sleep.rbac_propagation]
}
