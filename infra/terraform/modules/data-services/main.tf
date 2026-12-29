variable "name_prefix" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "storage_accounts" {
  type = map(object({
    account_tier             = string
    account_replication_type = string
  }))
}
variable "servicebus_queues" { type = list(string) }
variable "tags" { type = map(string) }

resource "azurerm_storage_account" "this" {
  for_each                   = var.storage_accounts
  name                       = replace("st${var.name_prefix}${each.key}", "-", "")
  resource_group_name        = var.resource_group_name
  location                   = var.location
  account_tier               = each.value.account_tier
  account_replication_type   = each.value.account_replication_type
  https_traffic_only_enabled = true
  min_tls_version            = "TLS1_2"
  tags                       = var.tags
}

resource "azurerm_servicebus_namespace" "this" {
  count               = length(var.servicebus_queues) > 0 ? 1 : 0
  name                = "sb-${var.name_prefix}-01"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  minimum_tls_version = "1.2"
  tags                = var.tags
}

resource "azurerm_servicebus_queue" "this" {
  for_each     = toset(var.servicebus_queues)
  name         = each.value
  namespace_id = azurerm_servicebus_namespace.this[0].id
}
