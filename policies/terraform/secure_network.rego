package terraform.secure_network

deny[msg] {
  resource := input.resource_changes[_]
  resource.type == "azurerm_network_security_rule"
  after := resource.change.after
  after.access == "Allow"
  after.destination_port_range == "22"
  contains(after.source_address_prefix, "0.0.0.0")
  msg := sprintf("Resource %s allows SSH from the public internet", [resource.address])
}
