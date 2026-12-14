resource_group_name = {
  "rg-nextops-prod" = {
    location = "Central India"
  }
}

virtual_network_name = {
  "vnet-nextops-prod" = {
    location            = "Central India"
    resource_group_name = "rg-nextops-prod"
    address_space       = ["10.20.0.0/16"]
  }
}

subnets = {
  "snet-nextops-prod-app" = {
    resource_group_name  = "rg-nextops-prod"
    virtual_network_name = "vnet-nextops-prod"
    address_prefixes     = ["10.20.1.0/24"]
  }
}

linux_virtual_machine_name = {
  "vm-nextops-prod-01" = {
    resource_group_name  = "rg-nextops-prod"
    location             = "Central India"
    virtual_network_name = "vnet-nextops-prod"
    subnet_name          = "snet-nextops-prod-app"
    vm_size              = "Standard_B2s"
    admin_username       = "nextopsadmin"
    admin_source_cidr    = "152.58.42.40/32"
  }
}

# Set admin_passwords with TF_VAR_admin_passwords so the password is not stored here.
