resource_group_name = {
  "rg-nextops-dev" = {
    location = "Central India"
  }
}

virtual_network_name = {
  "vnet-nextops-dev" = {
    location            = "Central India"
    resource_group_name = "rg-nextops-dev"
    address_space       = ["10.18.0.0/16"]
  }
}

subnets = {
  "snet-nextops-dev-app" = {
    resource_group_name  = "rg-nextops-dev"
    virtual_network_name = "vnet-nextops-dev"
    address_prefixes     = ["10.18.1.0/24"]
  }
}

linux_virtual_machine_name = {
  "vm-nextops-dev-01" = {
    resource_group_name  = "rg-nextops-dev"
    location             = "Central India"
    virtual_network_name = "vnet-nextops-dev"
    subnet_name          = "snet-nextops-dev-app"
    vm_size              = "Standard_B2s"
    admin_username       = "nextopsadmin"
    admin_source_cidr    = "152.58.42.40/32"
  }
}

# Set admin_passwords with TF_VAR_admin_passwords so the password is not stored here.
