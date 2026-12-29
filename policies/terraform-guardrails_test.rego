package main

import rego.v1

test_allow_compliant_storage_account if {
  result := deny with input as {
    "resource_changes": [{
      "address": "azurerm_storage_account.compliant",
      "type": "azurerm_storage_account",
      "change": {
        "actions": ["create"],
        "after": {
          "https_traffic_only_enabled": true,
          "tags": {
            "Environment": "prod",
            "Owner": "platform-engineering",
            "CostCenter": "CC-1001"
          }
        }
      }
    }]
  }
  count(result) == 0
}

test_deny_missing_required_tags if {
  result := deny with input as {
    "resource_changes": [{
      "address": "azurerm_storage_account.untagged",
      "type": "azurerm_storage_account",
      "change": {
        "actions": ["create"],
        "after": {
          "https_traffic_only_enabled": true,
          "tags": {"Environment": "dev"}
        }
      }
    }]
  }
  count(result) == 1
}

test_deny_public_ip_on_nic if {
  result := deny with input as {
    "resource_changes": [{
      "address": "azurerm_network_interface.exposed",
      "type": "azurerm_network_interface",
      "change": {
        "actions": ["create"],
        "after": {
          "ip_configuration": [{"public_ip_address_id": "/subscriptions/000/resourceGroups/rg/providers/Microsoft.Network/publicIPAddresses/pip"}],
          "tags": {
            "Environment": "prod",
            "Owner": "platform-engineering",
            "CostCenter": "CC-1001"
          }
        }
      }
    }]
  }
  count(result) == 1
}

test_deny_http_storage_account if {
  result := deny with input as {
    "resource_changes": [{
      "address": "azurerm_storage_account.insecure",
      "type": "azurerm_storage_account",
      "change": {
        "actions": ["update"],
        "after": {
          "https_traffic_only_enabled": false,
          "tags": {
            "Environment": "prod",
            "Owner": "platform-engineering",
            "CostCenter": "CC-1001"
          }
        }
      }
    }]
  }
  count(result) == 1
}
