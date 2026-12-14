variable "virtual_network_name" {
  type = string
}

module "resource_group" {
  source = "../../modules/azurerm_resource_group"

  resource_group_name = var.resource_group_name
}

module "virtual_network" {
  source = "../../modules/azurerm_virtual_network"

  virtual_network_name = var.virtual_network_name

  depends_on = [module.resource_group]
}

module "subnet" {
  source = "../../modules/azurerm_subnet"

  subnets = var.subnets

  depends_on = [module.virtual_network]
}

module "virtual_machine" {
  source = "../../modules/azurerm_linux_virtual_machine"

  linux_virtual_machine_name = var.linux_virtual_machine_name
  admin_passwords            = var.admin_passwords

  depends_on = [module.subnet]
}
