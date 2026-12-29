variable "environment" {
  description = "Deployment environment (dev, test, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be one of: dev, test, prod."
  }
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralindia"
}

variable "project_name" {
  description = "Short project prefix for globally unique naming"
  type        = string
}

variable "vnet_address_space" {
  description = "Non-overlapping spoke VNet CIDR block"
  type        = list(string)
}

variable "subnets" {
  description = "Map-driven subnet definitions (add new subnets with zero module changes)"
  type = map(object({
    address_prefixes = list(string)
  }))
}

variable "hub_firewall_ip" {
  description = "Private IP of central Hub Azure Firewall for forced tunneling"
  type        = string
  default     = "10.100.1.4"
}

variable "kubernetes_version" {
  description = "AKS Kubernetes version"
  type        = string
  default     = "1.30"
}

variable "system_node_size" {
  type    = string
  default = "Standard_D2s_v5"
}

variable "user_node_size" {
  type    = string
  default = "Standard_D4s_v5"
}

variable "enable_spot_pool" {
  description = "Use Spot VM pool for non-prod cost savings"
  type        = bool
  default     = true
}

variable "enable_zone_ha" {
  description = "Enable availability zones across AKS pools"
  type        = bool
  default     = false
}

variable "alert_emails" {
  description = "Email recipients for Azure Monitor Action Group alerts"
  type        = list(string)
}

variable "storage_accounts" {
  description = "Generic map-driven storage accounts (add entries without editing modules)"
  type = map(object({
    account_tier             = string
    account_replication_type = string
  }))
  default = {}
}

variable "servicebus_queues" {
  description = "Generic map-driven Service Bus queues for microservice events"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Mandatory governance tags enforced by OPA/Rego"
  type        = map(string)
}
