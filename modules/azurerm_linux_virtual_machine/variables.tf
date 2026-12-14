variable "linux_virtual_machine_name" {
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
  type      = map(string)
  sensitive = true
}
