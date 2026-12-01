###
### Shared Microsoft Fabric capacity: one capacity used by the dev / stg / prd workspaces.
###
### Copy into terraform/shared/main.tf of an Azure ETL template project and deploy it with
### terraform/shared/deploy.sh. Afterwards set fabric_capacity_name in dev/stg/prd.tfvars to the
### `fabric_capacity_name` output.
###
### Cost: an F2 costs roughly EUR 300 / month when running 24/7. Pause it when not in use:
###   az fabric capacity suspend --resource-group <rg> --capacity-name <name>
###

module "fabric_capacity" {
  source              = "github.com/cloudninedigital/cnd-terraform//AZURE/fabric_capacity?ref=main"
  name                = "fc${local.unique_short}"
  resource_group_name = local.resource_group_name
  location            = local.location
  sku                 = "F2"

  # The GitHub deployer service principal must be an admin to assign workspaces to the capacity.
  administration_members = compact(concat(var.fabric_capacity_admins, [var.deployer_object_id]))

  tags = local.tags
}

output "fabric_capacity_name" {
  value = module.fabric_capacity.name
}
