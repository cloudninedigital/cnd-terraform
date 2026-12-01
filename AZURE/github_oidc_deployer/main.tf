terraform {
  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = ">= 3.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.30"
    }
  }
}

###
### Entra ID app registration + service principal that GitHub Actions uses to deploy with Terraform.
###
### Authentication is passwordless by default (OIDC workload identity federation):
###   * one federated credential per GitHub environment (dev / stg / prd) -> apply jobs
###   * optionally one for pull requests                                  -> plan jobs
### Federated credentials do not support wildcards, which is why deploy jobs run in GitHub
### *environments* instead of matching on branch / tag names.
###
### A client secret can be created as a fallback (create_client_secret = true).
###

data "azuread_client_config" "current" {}

locals {
  repo_slug = replace(var.github_repository, "/", "-")
}

resource "azuread_application" "this" {
  display_name = var.display_name
  owners       = concat([data.azuread_client_config.current.object_id], var.owners)
}

resource "azuread_service_principal" "this" {
  client_id = azuread_application.this.client_id
  owners    = concat([data.azuread_client_config.current.object_id], var.owners)
}

resource "azuread_application_federated_identity_credential" "environments" {
  for_each       = toset(var.github_environments)
  application_id = azuread_application.this.id
  display_name   = substr("gh-${local.repo_slug}-env-${each.value}", 0, 120)
  description    = "GitHub Actions: ${var.github_repository}, environment ${each.value}"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repository}:environment:${each.value}"
}

resource "azuread_application_federated_identity_credential" "pull_request" {
  count          = var.allow_pull_requests ? 1 : 0
  application_id = azuread_application.this.id
  display_name   = substr("gh-${local.repo_slug}-pull-request", 0, 120)
  description    = "GitHub Actions: ${var.github_repository}, pull requests (terraform plan)"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repository}:pull_request"
}

resource "azuread_application_password" "this" {
  count          = var.create_client_secret ? 1 : 0
  application_id = azuread_application.this.id
  display_name   = "github-actions"
}

resource "azurerm_role_assignment" "this" {
  for_each             = var.role_assignments
  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = azuread_service_principal.this.object_id
}
