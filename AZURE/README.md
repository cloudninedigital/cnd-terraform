# Azure modules

Reusable Terraform modules for Azure, used by
[cnd-etl-template-azure](https://github.com/cloudninedigital/cnd-etl-template-azure). Reference them as:

```terraform
module "function_app" {
  source = "github.com/cloudninedigital/cnd-terraform//AZURE/function_app_flex?ref=main"
  # ...
}
```

| Module                  | Creates                                                                                         |
|-------------------------|--------------------------------------------------------------------------------------------------|
| `observability`         | Log Analytics workspace + workspace-based Application Insights                                  |
| `storage_landing_zone`  | ADLS Gen2 storage account, containers, lifecycle rule, optional BlobCreated → Event Grid → queue  |
| `key_vault`             | RBAC Key Vault, reader/admin role assignments, placeholder secrets (values set outside Terraform) |
| `function_app_flex`     | Python Function App on Flex Consumption, host storage, managed identity, role assignments        |
| `container_registry`    | Azure Container Registry (admin user disabled)                                                   |
| `container_app_job`     | Container Apps Job (schedule or manual), environment, user-assigned identity, ACR pull, Key Vault secrets |
| `fabric_capacity`       | Microsoft Fabric capacity (F SKU)                                                                |
| `fabric_workspace`      | Fabric workspace on a capacity, lakehouses, warehouses, notebooks, data pipelines, role assignments (`microsoft/fabric` provider) |
| `github_oidc_deployer`  | Entra app + service principal for GitHub Actions with OIDC federated credentials (optional client secret) and role assignments |
| `azure_function`        | *Legacy* - use `function_app_flex` for new projects                                             |

`main_triggers/` contains copy-paste examples that combine the modules, the Azure counterpart of
the GCP `main_triggers` folder. They expect the locals from `terraform/core.tf` of the Azure ETL template.

Provider requirements: `hashicorp/azurerm >= 4.30` (`key_vault`: `>= 4.42`), `hashicorp/azuread >= 3.0`,
`microsoft/fabric >= 1.0`, `hashicorp/time >= 0.9`.

## Notes

* Role assignments for managed identities take `map(object)` / `map(string)` inputs with **static keys**, so
  they work with principal ids that are only known after apply.
* Flex Consumption does not support the polling blob trigger. New files are delivered through Event Grid to
  a storage queue (`storage_landing_zone`), which a queue trigger processes with retries and a poison queue.
* Fabric: the identity running Terraform must be allowed to use the Fabric APIs (tenant setting) and be an
  admin of the capacity to assign workspaces to it.
