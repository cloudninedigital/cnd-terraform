output "id" {
  value = azurerm_function_app_flex_consumption.this.id
}

output "name" {
  value = azurerm_function_app_flex_consumption.this.name
}

output "default_hostname" {
  value = azurerm_function_app_flex_consumption.this.default_hostname
}

output "principal_id" {
  description = "Object id of the Function's system-assigned managed identity."
  value       = azurerm_function_app_flex_consumption.this.identity[0].principal_id
}

output "host_storage_account_name" {
  value = azurerm_storage_account.host.name
}
