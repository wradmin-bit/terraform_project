output "vnet_id" {
    description = "ID of the provisioned Virtual Network"
    value = azurerm_virtual_network.vnet.id
}

output "load_balancer_public_ip" {
    description = "Frontend public Ip address of the load balancer"
    value = azurerm_public_ip.lb_pip.ip_address
}

output "public_vm_private_ip" {
    description = "Private IP of thePrivate Subnet VM"
    value = azurerm_network_interface.public_nic.private_ip_address
}

output "private_vm_private_ip" {
    description = "Private IP of the Private Subnet VM"
    value = azurerm_network_interface.private_nic.private_ip_address

}

output "assets_storage_account_name" {
    description = "Name of the Assets Object Storage Account"
    value = azurerm_storage_account.assets.name
}
