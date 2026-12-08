terraform {
    required_providers {
      
      azurerm = {
        source = "hashicorp/azurerm"
        version = "~> 4.0"
      }
    }
    backend "azurerm" {
        resource_group_name = "rg-terraform-state"
        storage_account_name = "sttstatus"
        container_name = "tfstate"
        key = "vnet-vm.tfstate"
    }
}

provider "azurerm" {
    features {}
  
}
resource "azurerm_resource_group" "rg" {
  name = "rg-app-prod"
  location = "East US"
}

resource "azurerm_virtual_network" "vnet" {
  name = "vnet-app-prod"
  address_space = ["10.0.0.0/16"]
  location = "azurerm_resource_group.rg.location"
  resource_group_name = "azurerm_resource_group.name"
    
}

resource "azurerm_network_interface" "nic" {
  name = "nic-vm-01"
  location = "azurerm_resource_group.rg.location"
  resource_group_name = "azurerm_resource_group.name"

  ip_configuration {
    name = "internal"
    subnet_id = "azurerm_subnet.subnet.id"
    private_ip_address_allocation = "Dynamic"
    
    }
  
}
resource "azurerm_linux_virtual_machine" "vm" {
  name = "vm-app-01"
  resource_group_name = "azurerm_resource_group.rg.location"
  location = ""
  size = ""
  admin_username = ""
  network_interface_ids = [azurerm_network_interface.nic.id]

  admin_ssh_key {
    public_key = ""
    username = ""
    }

    os-disk{
        caching = "ReadWrite"
        storage_account_type = "Standard_LRS"
    }

  source_image_reference {

    publisher = "Canonical"
    offer = ""
    sku = ""
    version = ""
  }
}