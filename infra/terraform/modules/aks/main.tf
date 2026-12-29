variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "subnet_id" { type = string }
variable "acr_id" { type = string }
variable "log_analytics_id" { type = string }
variable "kubernetes_version" { type = string }
variable "system_node_size" { type = string }
variable "user_node_size" { type = string }
variable "enable_spot_pool" { type = bool }
variable "enable_zone_ha" { type = bool }
variable "tags" { type = map(string) }

resource "azurerm_kubernetes_cluster" "this" {
  name                      = var.name
  location                  = var.location
  resource_group_name       = var.resource_group_name
  dns_prefix                = var.name
  kubernetes_version        = var.kubernetes_version
  private_cluster_enabled   = true
  oidc_issuer_enabled       = true
  workload_identity_enabled = true

  default_node_pool {
    name                 = "system"
    vm_size              = var.system_node_size
    vnet_subnet_id       = var.subnet_id
    auto_scaling_enabled = true
    min_count            = var.enable_zone_ha ? 3 : 1
    max_count            = 5
    zones                = var.enable_zone_ha ? ["1", "2", "3"] : null
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin = "azure"
    network_policy = "calico"
  }

  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }

  oms_agent {
    log_analytics_workspace_id = var.log_analytics_id
  }

  tags = var.tags
}

resource "azurerm_kubernetes_cluster_node_pool" "apps" {
  name                  = "apps"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this.id
  vm_size               = var.user_node_size
  vnet_subnet_id        = var.subnet_id
  priority              = var.enable_spot_pool ? "Spot" : "Regular"
  eviction_policy       = var.enable_spot_pool ? "Delete" : null
  auto_scaling_enabled  = true
  min_count             = var.enable_zone_ha ? 3 : 1
  max_count             = 12
  zones                 = var.enable_zone_ha ? ["1", "2", "3"] : null
  tags                  = var.tags
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  principal_id                     = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
  role_definition_name             = "AcrPull"
  scope                            = var.acr_id
  skip_service_principal_aad_check = true
}

output "name" { value = azurerm_kubernetes_cluster.this.name }
output "oidc_issuer_url" { value = azurerm_kubernetes_cluster.this.oidc_issuer_url }
