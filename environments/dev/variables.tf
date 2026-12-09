variable "environment" {
    description = "Deployment environment name (e.g., dev)"
    type = string
}

variable "resource_group_name" {
    description = "Name of the existing Azure Resource Group"
    type = string
}

variable "location" {
    description = "Azure region for all resources"
    type = string
}

variable "vnet_address_space" {
    description = "CIDR block for the virtual network"
    type = list(string)
    default = ["10.0.0.0/16"]
}

variable "public_subnet_prefix" {
    description = "CIDR block for the public subnet"
    type = list(string)
    default = ["10.0.1.0/24"]
}

variable "private_subnet_prefix" {
    description = "CIDR block for the virtual network"
    type = list(string)
    default = ["10.0.2.0/24"]
}

variable "vm_size" {
    description = "Azure VM SKU vm_size"
    type = string
    default = "Standard_B2s"
}

variable "admin_username" {
    description = "Administrator username for the linux VM"
    type = string
    default = "azureuser"
}

variable "admin_ssh_public_key" {
    description = "SSH public key for VM authentication"
    type = string
}

variable "storage_account_name" {
    description = "Globally unique lowercase alphanumeric name"
    type = string
}
