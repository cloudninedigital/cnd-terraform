output "client_id" {
  description = "Set as GitHub variable AZURE_CLIENT_ID."
  value       = azuread_application.this.client_id
}

output "tenant_id" {
  description = "Set as GitHub variable AZURE_TENANT_ID."
  value       = data.azuread_client_config.current.tenant_id
}

output "service_principal_object_id" {
  description = "Object id of the deployer service principal (e.g. for Fabric capacity admin)."
  value       = azuread_service_principal.this.object_id
}

output "client_secret" {
  description = "Only when create_client_secret = true. Set as GitHub secret AZURE_CLIENT_SECRET."
  value       = var.create_client_secret ? azuread_application_password.this[0].value : null
  sensitive   = true
}
