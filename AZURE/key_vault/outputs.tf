output "id" {
  value = azurerm_key_vault.this.id
}

output "name" {
  value = azurerm_key_vault.this.name
}

output "vault_uri" {
  value = azurerm_key_vault.this.vault_uri
}

output "secret_versionless_ids" {
  description = "Map of secret name => versionless secret id (for Key Vault references in app settings / Container Apps)."
  value       = { for k, s in azurerm_key_vault_secret.placeholders : k => s.versionless_id }
}
