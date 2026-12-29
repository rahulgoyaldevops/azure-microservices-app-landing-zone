package main

import rego.v1

test_allow_compliant_acr if {
  res := deny with input as {
    "resource_changes": [{
      "address": "azurerm_container_registry.this",
      "type": "azurerm_container_registry",
      "change": {
        "actions": ["create"],
        "after": {
          "admin_enabled": false,
          "tags": {"Environment": "prod", "Owner": "platform", "CostCenter": "CC-1"}
        }
      }
    }]
  }
  count(res) == 0
}

test_deny_acr_admin_enabled if {
  res := deny with input as {
    "resource_changes": [{
      "address": "azurerm_container_registry.this",
      "type": "azurerm_container_registry",
      "change": {
        "actions": ["create"],
        "after": {
          "admin_enabled": true,
          "tags": {"Environment": "prod", "Owner": "platform", "CostCenter": "CC-1"}
        }
      }
    }]
  }
  count(res) == 1
}

test_deny_missing_tags if {
  res := deny with input as {
    "resource_changes": [{
      "address": "azurerm_storage_account.this",
      "type": "azurerm_storage_account",
      "change": {
        "actions": ["create"],
        "after": {"https_traffic_only_enabled": true, "tags": {"Environment": "dev"}}
      }
    }]
  }
  count(res) == 1
}
