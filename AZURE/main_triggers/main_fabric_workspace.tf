###
### Microsoft Fabric workspace per stage (dev / stg / prd) with lakehouses, a warehouse and access.
###
### Copy into terraform/main.tf of an Azure ETL template project. Relies on the locals from
### terraform/core.tf and on `fabric_capacity_name` in the <stage>.tfvars files. The capacity itself
### is deployed once from terraform/shared (see AZURE/main_triggers/shared_fabric_capacity.tf).
###
### Before the first apply (one-time, by a Fabric admin):
###   * Admin portal > Tenant settings > "Service principals can use Fabric APIs": enable it for a
###     security group that contains the GitHub deployer service principal.
###

module "fabric_workspace" {
  source        = "github.com/cloudninedigital/cnd-terraform//AZURE/fabric_workspace?ref=main"
  name          = local.fabric_workspace_name
  description   = "${var.application_name} (${local.stage}) - managed by Terraform"
  capacity_name = var.fabric_capacity_name

  lakehouses = ["bronze", "silver", "gold"]
  warehouses = []

  # Notebooks / pipelines from the repo (paths relative to the terraform folder):
  # notebooks      = { "nb_transform_orders" = "${path.module}/../fabric/notebooks/nb_transform_orders.ipynb" }
  # data_pipelines = { "pl_daily_load" = "${path.module}/../fabric/pipelines/pl_daily_load/pipeline-content.json" }

  role_assignments = merge(
    {
      for label, group_id in { admins = var.fabric_admin_group_id } :
      label => { principal_id = group_id, principal_type = "Group", role = "Admin" } if group_id != null
    },
    # Lets the Function write to the lakehouses through OneLake. Remove if main_function_app.tf is not used.
    {
      function_app = { principal_id = module.function_app.principal_id, principal_type = "ServicePrincipal", role = "Contributor" }
    },
  )
}

output "fabric_workspace_id" {
  value = module.fabric_workspace.workspace_id
}

output "fabric_lakehouse_ids" {
  value = module.fabric_workspace.lakehouse_ids
}
