output "workspace_id" {
  value = fabric_workspace.this.id
}

output "workspace_name" {
  value = fabric_workspace.this.display_name
}

output "lakehouse_ids" {
  description = "Map of lakehouse name => lakehouse id."
  value       = { for k, l in fabric_lakehouse.this : k => l.id }
}

output "warehouse_ids" {
  description = "Map of warehouse name => warehouse id."
  value       = { for k, w in fabric_warehouse.this : k => w.id }
}

output "onelake_lakehouse_paths" {
  description = "Map of lakehouse name => OneLake ABFS path of its Files folder (for writing from Functions / jobs)."
  value = {
    for k, l in fabric_lakehouse.this :
    k => "abfss://${fabric_workspace.this.id}@onelake.dfs.fabric.microsoft.com/${l.id}/Files"
  }
}
