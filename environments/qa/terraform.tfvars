resource_group_name = {
  "rg-nextops-qa" = {
    location = "Central India"
  }
}

virtual_network_name = {
  "vnet-nextops-qa" = {
    location            = "Central India"
    resource_group_name = "rg-nextops-qa"
    address_space       = ["10.19.0.0/16"]
  }
}

subnets = {
  "snet-nextops-qa-app" = {
    resource_group_name  = "rg-nextops-qa"
    virtual_network_name = "vnet-nextops-qa"
    address_prefixes     = ["10.19.1.0/24"]
  }
}

linux_virtual_machine_name = {
  "vm-nextops-qa-01" = {
    resource_group_name  = "rg-nextops-qa"
    location             = "Central India"
    virtual_network_name = "vnet-nextops-qa"
    subnet_name          = "snet-nextops-qa-app"
    vm_size              = "Standard_B2s"
    admin_username       = "nextopsadmin"
    admin_source_cidr    = "152.58.42.40/32"
  }
}

# Set admin_passwords with TF_VAR_admin_passwords so the password is not stored here.
