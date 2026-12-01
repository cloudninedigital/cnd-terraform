terraform {
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = ">= 1.0"
    }
  }
}

###
### Microsoft Fabric workspace with lakehouses, warehouses, notebooks, data pipelines and role assignments.
###
### Requirements for the identity running Terraform (see AZURE/README.md):
###   * Fabric tenant setting "Service principals can use Fabric APIs" enabled for it (CI).
###   * Capacity admin (or contributor) on the capacity, to assign the workspace to it.
###

data "fabric_capacity" "this" {
  count        = var.capacity_name == null ? 0 : 1
  display_name = var.capacity_name
}

resource "fabric_workspace" "this" {
  display_name = var.name
  description  = var.description
  capacity_id  = var.capacity_name == null ? null : data.fabric_capacity.this[0].id
  identity     = var.create_workspace_identity ? { type = "SystemAssigned" } : null
}

resource "fabric_workspace_role_assignment" "this" {
  for_each     = var.role_assignments
  workspace_id = fabric_workspace.this.id
  role         = each.value.role

  principal = {
    id   = each.value.principal_id
    type = each.value.principal_type
  }
}

resource "fabric_lakehouse" "this" {
  for_each     = toset(var.lakehouses)
  display_name = each.value
  workspace_id = fabric_workspace.this.id

  configuration = {
    enable_schemas = var.lakehouse_enable_schemas
  }
}

resource "fabric_warehouse" "this" {
  for_each     = toset(var.warehouses)
  display_name = each.value
  workspace_id = fabric_workspace.this.id
}

# Notebooks deployed from .ipynb files in the repository.
resource "fabric_notebook" "this" {
  for_each                  = var.notebooks
  display_name              = each.key
  workspace_id              = fabric_workspace.this.id
  format                    = "ipynb"
  definition_update_enabled = true

  definition = {
    "notebook-content.ipynb" = {
      source = each.value
    }
  }
}

# Data pipelines deployed from pipeline-content.json files in the repository.
resource "fabric_data_pipeline" "this" {
  for_each                  = var.data_pipelines
  display_name              = each.key
  workspace_id              = fabric_workspace.this.id
  format                    = "Default"
  definition_update_enabled = true

  definition = {
    "pipeline-content.json" = {
      source = each.value
    }
  }
}
