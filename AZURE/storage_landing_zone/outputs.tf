output "id" {
  value = azurerm_storage_account.this.id
}

output "name" {
  value = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  value = azurerm_storage_account.this.primary_blob_endpoint
}

output "primary_queue_endpoint" {
  value = azurerm_storage_account.this.primary_queue_endpoint
}

output "primary_dfs_endpoint" {
  value = azurerm_storage_account.this.primary_dfs_endpoint
}

output "container_names" {
  value = [for c in azurerm_storage_container.this : c.name]
}

output "blob_event_queue_name" {
  value = local.enable_blob_events ? azurerm_storage_queue.blob_events[0].name : null
}
