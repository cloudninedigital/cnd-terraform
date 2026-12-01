output "id" {
  description = "Azure resource id of the capacity."
  value       = azurerm_fabric_capacity.this.id
}

output "name" {
  description = "Capacity name; use it as capacity_name in the fabric_workspace module."
  value       = azurerm_fabric_capacity.this.name
}
