locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "azurerm_resource_group" "app" {
  name     = "rg-${local.name_prefix}-01"
  location = var.location
  tags     = var.tags
}

module "networking" {
  source              = "./modules/networking"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  address_space       = var.vnet_address_space
  subnets             = var.subnets
  hub_firewall_ip     = var.hub_firewall_ip
  tags                = var.tags
}

module "observability" {
  source              = "./modules/observability"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  alert_emails        = var.alert_emails
  tags                = var.tags
}

module "acr" {
  source              = "./modules/acr"
  name                = replace("acr${local.name_prefix}01", "-", "")
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  sku                 = var.environment == "prod" ? "Premium" : "Standard"
  log_analytics_id    = module.observability.log_analytics_id
  tags                = var.tags
}

module "keyvault" {
  source              = "./modules/keyvault"
  name                = "kv-${local.name_prefix}-01"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  tags                = var.tags
}

module "aks" {
  source              = "./modules/aks"
  name                = "aks-${local.name_prefix}-01"
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  subnet_id           = module.networking.subnet_ids["snet-aks"]
  acr_id              = module.acr.id
  log_analytics_id    = module.observability.log_analytics_id
  kubernetes_version  = var.kubernetes_version
  system_node_size    = var.system_node_size
  user_node_size      = var.user_node_size
  enable_spot_pool    = var.enable_spot_pool
  enable_zone_ha      = var.enable_zone_ha
  tags                = var.tags
}

module "data_services" {
  source              = "./modules/data-services"
  name_prefix         = local.name_prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.app.name
  storage_accounts    = var.storage_accounts
  servicebus_queues   = var.servicebus_queues
  tags                = var.tags
}
