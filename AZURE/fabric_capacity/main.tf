terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.30"
    }
  }
}

###
### Microsoft Fabric capacity (F SKU), billed per hour while running.
### Typically deployed ONCE (shared workspace) and used by the dev/stg/prd Fabric workspaces.
### Tip: pause the capacity outside office hours to save cost (az fabric capacity suspend / resume).
###
resource "azurerm_fabric_capacity" "this" {
  name                   = var.name
  resource_group_name    = var.resource_group_name
  location               = var.location
  administration_members = var.administration_members
  tags                   = var.tags

  sku {
    name = var.sku
    tier = "Fabric"
  }
}
