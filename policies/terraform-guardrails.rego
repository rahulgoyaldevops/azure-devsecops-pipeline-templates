package main

import rego.v1

required_tags := {"Environment", "Owner", "CostCenter"}

# 1. Require mandatory governance tags on taggable Azure resources
deny contains msg if {
  rc := input.resource_changes[_]
  rc.change.actions[_] in {"create", "update"}
  after := rc.change.after
  tags := object.get(after, "tags", {})
  missing := required_tags - {k | tags[k]}
  count(missing) > 0
  msg := sprintf(
    "Resource '%s' (%s) is missing required tags: %v",
    [rc.address, rc.type, missing],
  )
}

# 2. Deny public IP associations on Azure Network Interfaces (NICs)
deny contains msg if {
  rc := input.resource_changes[_]
  rc.type == "azurerm_network_interface"
  rc.change.actions[_] in {"create", "update"}
  ip_cfg := rc.change.after.ip_configuration[_]
  ip_cfg.public_ip_address_id != null
  ip_cfg.public_ip_address_id != ""
  msg := sprintf(
    "Network interface '%s' must not attach a public IP address directly",
    [rc.address],
  )
}

# 3. Enforce HTTPS-only traffic on Azure Storage Accounts
deny contains msg if {
  rc := input.resource_changes[_]
  rc.type == "azurerm_storage_account"
  rc.change.actions[_] in {"create", "update"}
  after := rc.change.after
  https_enabled := object.get(after, "https_traffic_only_enabled", object.get(after, "enable_https_traffic_only", true))
  https_enabled == false
  msg := sprintf(
    "Storage account '%s' must enforce HTTPS-only traffic",
    [rc.address],
  )
}
