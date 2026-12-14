variable "virtual_network_name" {
  type = map(object({
    location            = string
    resource_group_name = string
    address_space       = list(string)
  }))
}
