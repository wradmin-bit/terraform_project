terraform {
    required_version = ">= 1.5.0"
    required_providers {
        azurerm = {
            source = "hashicorp/azurerm"
            version = "~> 4.0"
            }
        }
    }
provider "azurerm" {
    features {}
    resource_provider_registrations = "none"
}
module "poc_network_compute" {
    source = "../../modules/poc_network_compute"

    environment = var.environment
    resource_group_name = var.resource_group_name
    location = var.location
    vnet_address_space = var.vnet_address_space
    public_subnet_prefix = var.public_subnet_prefix
    private_subnet_prefix = var.private_subnet_prefix
    vm_size = var.vm_size
    admin_username = var.admin_username
    admin_ssh_public_key = var.admin_ssh_public_key
    storage_account_name  = var.storage_account_name
}

