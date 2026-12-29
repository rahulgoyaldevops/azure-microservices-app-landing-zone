package main

import rego.v1

required_tags := {"Environment", "Owner", "CostCenter"}

deny contains msg if {
  rc := input.resource_changes[_]
  rc.change.actions[_] in {"create", "update"}
  after := rc.change.after
  tags := object.get(after, "tags", {})
  missing := required_tags - {k | tags[k]}
  count(missing) > 0
  msg := sprintf("Resource '%s' (%s) is missing required tags: %v", [rc.address, rc.type, missing])
}

deny contains msg if {
  rc := input.resource_changes[_]
  rc.type == "azurerm_storage_account"
  rc.change.actions[_] in {"create", "update"}
  object.get(rc.change.after, "https_traffic_only_enabled", true) == false
  msg := sprintf("Storage account '%s' must enforce HTTPS-only traffic", [rc.address])
}

deny contains msg if {
  rc := input.resource_changes[_]
  rc.type == "azurerm_container_registry"
  rc.change.actions[_] in {"create", "update"}
  object.get(rc.change.after, "admin_enabled", false) == true
  msg := sprintf("ACR '%s' must disable admin user; use Azure OIDC/AcrPull RBAC", [rc.address])
}
