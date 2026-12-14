variable "resource_group_name" {
  description = "Resource groups keyed by resource group name."
  type = map(object({
    location = string
  }))
}

variable "virtual_network_name" {
  description = "Virtual networks keyed by virtual network name."
  type = map(object({
    location            = string
    resource_group_name = string
    address_space       = list(string)
  }))
}

variable "subnets" {
  description = "Subnets keyed by subnet name."
  type = map(object({
    resource_group_name  = string
    virtual_network_name = string
    address_prefixes     = list(string)
  }))
}

variable "linux_virtual_machine_name" {
  description = "Linux VMs keyed by VM name."
  type = map(object({
    resource_group_name  = string
    location             = string
    virtual_network_name = string
    subnet_name          = string
    vm_size              = string
    admin_username       = string
    admin_source_cidr    = string
  }))
}

variable "admin_passwords" {
  description = "Linux VM administrator passwords keyed by VM name."
  type        = map(string)
  sensitive   = true
}
