terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.30"
    }
  }
}

locals {
  enable_blob_events = var.blob_event_container != null
}

resource "azurerm_storage_account" "this" {
  name                            = var.name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_kind                    = "StorageV2"
  account_tier                    = "Standard"
  account_replication_type        = var.replication_type
  is_hns_enabled                  = var.enable_hierarchical_namespace
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = var.shared_access_key_enabled
  tags                            = var.tags

  blob_properties {
    delete_retention_policy {
      days = var.soft_delete_retention_days
    }
    container_delete_retention_policy {
      days = var.soft_delete_retention_days
    }
  }
}

resource "azurerm_storage_container" "this" {
  for_each              = toset(var.containers)
  name                  = each.value
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
}

resource "azurerm_storage_management_policy" "this" {
  count              = var.delete_blobs_after_days == null ? 0 : 1
  storage_account_id = azurerm_storage_account.this.id

  rule {
    name    = "delete-old-blobs"
    enabled = true
    filters {
      blob_types   = ["blockBlob"]
      prefix_match = var.lifecycle_prefixes
    }
    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = var.delete_blobs_after_days
      }
    }
  }
}

###
### Optional: BlobCreated events -> Event Grid -> Storage queue.
### A queue-triggered Function (or any other consumer) can then process new files reliably,
### with retries and a poison queue, on every hosting plan (including Flex Consumption).
###
resource "azurerm_storage_queue" "blob_events" {
  count              = local.enable_blob_events ? 1 : 0
  name               = var.blob_event_queue_name
  storage_account_id = azurerm_storage_account.this.id
}

resource "azurerm_storage_queue" "blob_events_poison" {
  count              = local.enable_blob_events ? 1 : 0
  name               = "${var.blob_event_queue_name}-poison"
  storage_account_id = azurerm_storage_account.this.id
}

resource "azurerm_eventgrid_system_topic" "this" {
  count               = local.enable_blob_events ? 1 : 0
  name                = "${var.name}-evgt"
  resource_group_name = var.resource_group_name
  location            = var.location
  source_resource_id  = azurerm_storage_account.this.id
  topic_type          = "Microsoft.Storage.StorageAccounts"
  tags                = var.tags
}

resource "azurerm_eventgrid_system_topic_event_subscription" "blob_created" {
  count               = local.enable_blob_events ? 1 : 0
  name                = "blob-created-to-queue"
  system_topic        = azurerm_eventgrid_system_topic.this[0].name
  resource_group_name = var.resource_group_name

  included_event_types  = ["Microsoft.Storage.BlobCreated"]
  event_delivery_schema = "EventGridSchema"

  subject_filter {
    subject_begins_with = "/blobServices/default/containers/${var.blob_event_container}/blobs/${var.blob_event_prefix}"
    subject_ends_with   = var.blob_event_suffix
  }

  storage_queue_endpoint {
    storage_account_id = azurerm_storage_account.this.id
    queue_name         = azurerm_storage_queue.blob_events[0].name
  }

  depends_on = [azurerm_storage_container.this]
}
