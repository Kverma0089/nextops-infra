resource "azurerm_virtual_network" "virtual_networks" {
  for_each = var.virtual_network_name

  name                = each.key
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  address_space       = each.value.address_space
}