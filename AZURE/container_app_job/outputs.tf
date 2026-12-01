output "id" {
  value = azurerm_container_app_job.this.id
}

output "name" {
  value = azurerm_container_app_job.this.name
}

output "container_app_environment_id" {
  value = local.environment_id
}

output "principal_id" {
  description = "Object id of the job's user-assigned identity."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "client_id" {
  description = "Client id of the job's user-assigned identity."
  value       = azurerm_user_assigned_identity.this.client_id
}
