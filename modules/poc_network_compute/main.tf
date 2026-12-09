#Virtual Network (VPC)
resource "azurerm_virtual_network" "vnet" {
    name    = "vnet-${var.environment}-poc"
    address_space = var.vnet_address_space
    location    = var.location
    resource_group_name = var.resource_group_name
}

#Public subnet
resource "azurerm_subnet" "public" {
    name = "snet-${var.environment}-public"
    resource_group_name = var.resource_group_name
    virtual_network_name = azurerm_virtual_network.vnet.name
    address_prefixes = var.public_subnet_prefix

}

#Private Subnet
resource "azurerm_subnet" "private" {
    name = "snet-${var.environment}-private"
    resource_group_name = var.resource_group_name
    virtual_network_name = azurerm_virtual_network.vnet.name
    address_prefixes = var.private_subnet_prefix
    service_endpoints = ["Microsoft.Storage"]
}

#Network Security Groups
resource "azurerm_network_security_group" "public_nsg" {
    name = "nsg-${var.environment}-public"
    location = var.location
    resource_group_name = var.resource_group_name

    security_rule {
        name = "AllowHTTPInbound"
        priority = 100
        direction = "Inbound"
        access = "Allow"
        protocol = "Tcp"
        source_port_range = "*"
        destination_port_range = "80"
        source_address_prefix = "*"
        destination_address_prefix = "*"
    }
}

resource "azurerm_subnet_network_security_group_association" "public_assoc" {
    subnet_id = azurerm_subnet.public.id
    network_security_group_id = azurerm_network_security_group.public_nsg.id

}

resource "azurerm_network_security_group" "private_nsg" {
    name = "nsg-${var.environment}-private"
    location = var.location
    resource_group_name = var.resource_group_name

    security_rule {
        name            = "AllowPublicSubnetInbound"
        priority        = 100
        direction       = "Inbound"
        access          = "Allow"
        protocol        = "*"
        source_port_range = "*"
        destination_port_range = "*"
        source_address_prefixes   = var.public_subnet_prefix
        destination_address_prefix  = "*"
        
    }
}

resource "azurerm_subnet_network_security_group_association" "private_assoc" {
subnet_id = azurerm_subnet.private.id
network_security_group_id = azurerm_network_security_group.private_nsg.id

}

# Nat Gateway for Private Subnet Outbound Internet access
resource "azurerm_public_ip" "nat_pip" {
    name = "pip-${var.environment}-nat"
    location = var.location
    resource_group_name = var.resource_group_name
    allocation_method = "Static"
    sku = "Standard"
}

resource "azurerm_nat_gateway" "nat" {
    name            = "nat-${var.environment}-private"
    location        = var.location
    resource_group_name = var.resource_group_name
    sku_name        ="Standard"

}

resource "azurerm_nat_gateway_public_ip_association" "nat_pip_assoc" {
    nat_gateway_id  = azurerm_nat_gateway.nat.id
    public_ip_address_id = azurerm_public_ip.nat_pip.id
    
}

resource "azurerm_subnet_nat_gateway_association" "private_nat_assoc" {
subnet_id   = azurerm_subnet.private.id
nat_gateway_id = azurerm_nat_gateway.nat.id

}

#External Load balancer -- Public VM Instance
resource "azurerm_public_ip" "lb_pip" {
name = "pip-${var.environment}-lb"
location = var.location
resource_group_name = var.resource_group_name
allocation_method = "Static"
sku = "Standard"

}

resource "azurerm_lb" "public_lb" {
    name = "lb-${var.environment}-public"
    location = var.location
    resource_group_name = var.resource_group_name
    sku = "Standard"

    frontend_ip_configuration {
        name = "PublicFrontend"
        public_ip_address_id = azurerm_public_ip.lb_pip.id
    }
}

resource "azurerm_lb_backend_address_pool" "bepool" {
    loadbalancer_id = azurerm_lb.public_lb.id
    name = "PublicVMBackendPool"
}

resource "azurerm_lb_probe" "http_probe" {
    loadbalancer_id = azurerm_lb.public_lb.id
    name = "http-probe"
    port = 80
}

resource "azurerm_lb_rule" "http_rule" {
    loadbalancer_id = azurerm_lb.public_lb.id
    name = "http-rule"
    protocol = "Tcp"
    frontend_port = 80
    backend_port = 80
    frontend_ip_configuration_name = "PublicFrontend"
    backend_address_pool_ids = [azurerm_lb_backend_address_pool.bepool.id]
    probe_id = azurerm_lb_probe.http_probe.id
}

# Public Subnet VM Instance
resource "azurerm_network_interface" "public_nic" {
    name    = "nic-${var.environment}-public-vm"
    location = var.location
    resource_group_name  = var.resource_group_name

    ip_configuration {
        name = "internal"
        subnet_id = azurerm_subnet.public.id
        private_ip_address_allocation = "Dynamic"
    }
}

resource "azurerm_network_interface_backend_address_pool_association" "public_vm_lb_assoc" {
    network_interface_id = azurerm_network_interface.public_nic.id
    ip_configuration_name = "internal"
    backend_address_pool_id = azurerm_lb_backend_address_pool.bepool.id
}

resource "azurerm_linux_virtual_machine" "public_vm" {
    name = "vm-${var.environment}-public"
    resource_group_name = var.resource_group_name
    location = var.location
    size = var.vm_size
    admin_username = var.admin_username
    network_interface_ids = [azurerm_network_interface.private_nic.id]

    admin_ssh_key {
        username = var.admin_username
        public_key = var.admin_ssh_public_key
    }

    os_disk {
        caching = "ReadWrite"
        storage_account_type = "Standard_LRS"
        
    }
    source_image_reference {
        publisher = "Canonical"
        offer = "ubuntu-24_04-lts"
        sku = "server"
        version = "latest"
    }

}

#Private Subnet VM Instance
resource "azurerm_network_interface" "private_nic" {
    name = "nic-${var.environment}-private-vm"
    location = var.location
    resource_group_name = var.resource_group_name

    ip_configuration {
        name = "internal"
        subnet_id = azurerm_subnet.private.id
        private_ip_address_allocation = "Dynamic"
    }
}

resource"azurerm_linux_virtual_machine" "private_vm" {
    name = "vm-${var.environment}-private"
    resource_group_name = var.resource_group_name
    location = var.location
    size = var.vm_size
    admin_username = var.admin_username
    network_interface_ids = [azurerm_network_interface.private_nic.id]

    admin_ssh_key {
        username = var.admin_username
        public_key = var.admin_ssh_public_key
    }

    os_disk {
        caching = "ReadWrite"
        storage_account_type = "Standard_LRS"
    }

    source_image_reference {
        publisher = "Canoonical"
        offer  = "ubuntu-24_04-lts"
        sku = "server"
        version = "latest"
    }
}

#Assets Object Storage (Resricted to Private Subnet Vnet Endpoint)
resource "azurerm_storage_account" "assets" {
    name = var.storage_account_name
    resource_group_name = var.resource_group_name
    location = var.location
    account_tier = "Standard"
    account_replication_type = "LRS"

    network_rules {
        default_action = "Deny"
        virtual_network_subnet_ids = [azurerm_subnet.private.id]
    }
}

resource "azurerm_storage_container" "assets_container" {
    name = "assets"
    storage_account_id = azurerm_storage_account.assets.id
    container_access_type = "private"
}
