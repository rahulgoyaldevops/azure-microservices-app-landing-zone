environment        = "prod"
location           = "centralindia"
project_name       = "appalz"
vnet_address_space = ["10.101.0.0/16"]

subnets = {
  "snet-aks" = { address_prefixes = ["10.101.0.0/22"] }
  "snet-pe"  = { address_prefixes = ["10.101.10.0/24"] }
}

hub_firewall_ip    = "10.100.1.4"
kubernetes_version = "1.30"
system_node_size   = "Standard_D4s_v5"
user_node_size     = "Standard_D8s_v5"
enable_spot_pool   = false
enable_zone_ha     = true
alert_emails       = ["rahulgoyal.devops@gmail.com"]

storage_accounts = {
  media = {
    account_tier             = "Standard"
    account_replication_type = "ZRS"
  }
}

servicebus_queues = [
  "orders-created",
  "payments-processed",
  "notifications-dispatch",
  "healthcheck-alerts"
]

tags = {
  Environment = "prod"
  Owner       = "platform-engineering"
  CostCenter  = "CC-APP-PROD-01"
  ManagedBy   = "terraform"
}
