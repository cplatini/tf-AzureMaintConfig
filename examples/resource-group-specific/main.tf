# Example: Resource Group-specific Maintenance Configuration
# This example creates a maintenance configuration that applies to specific VMs in a resource group

terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

# Configure the Azure Provider
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# Create a resource group for the maintenance configuration
resource "azurerm_resource_group" "maintenance_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Create example VMs for demonstration (optional - you can use existing VMs)
resource "azurerm_virtual_network" "vnet" {
  name                = "maintenance-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.maintenance_rg.location
  resource_group_name = azurerm_resource_group.maintenance_rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "maintenance-subnet"
  resource_group_name  = azurerm_resource_group.maintenance_rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_interface" "nic" {
  count               = var.vm_count
  name                = "maintenance-nic-${count.index + 1}"
  location            = azurerm_resource_group.maintenance_rg.location
  resource_group_name = azurerm_resource_group.maintenance_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_virtual_machine" "vm" {
  count                = var.vm_count
  name                 = "maintenance-vm-${count.index + 1}"
  location             = azurerm_resource_group.maintenance_rg.location
  resource_group_name  = azurerm_resource_group.maintenance_rg.name
  network_interface_ids = [azurerm_network_interface.nic[count.index].id]
  vm_size              = "Standard_DS1_v2"

  storage_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  storage_os_disk {
    name              = "maintenance-osdisk-${count.index + 1}"
    caching           = "ReadWrite"
    create_option     = "FromImage"
    managed_disk_type = "Standard_LRS"
  }

  os_profile {
    computer_name  = "maintenance-vm-${count.index + 1}"
    admin_username = "azureuser"
  }

  os_profile_linux_config {
    disable_password_authentication = true
    ssh_keys {
      path     = "/home/azureuser/.ssh/authorized_keys"
      key_data = var.ssh_public_key
    }
  }

  tags = var.tags
}

# Call the maintenance configuration module
module "resource_group_maintenance_config" {
  source = "../../modules/azure_maintenance_config"

  # Basic configuration
  subscription_id         = var.subscription_id
  resource_group_name    = azurerm_resource_group.maintenance_rg.name
  maintenance_config_name = var.maintenance_config_name
  location              = var.location
  maintenance_scope_type = "ResourceGroup"
  
  # Use the VMs created above as scope (or provide your own VM IDs)
  maintenance_scope_ids = var.use_existing_vms ? var.existing_vm_ids : [
    for vm in azurerm_virtual_machine.vm : vm.id
  ]
  
  # Maintenance window - Every Saturday at 10 PM UTC for 6 hours
  window_start_time_utc    = var.window_start_time_utc
  window_duration_in_hours = var.window_duration_in_hours
  time_zone               = var.time_zone
  recurrence_type         = var.recurrence_type
  recurrence_days         = var.recurrence_days
  
  # Update configuration
  reboot_setting = var.reboot_setting
  linux_classifications_to_include = var.linux_classifications_to_include
  windows_classifications_to_include = var.windows_classifications_to_include
  
  # Visibility and tags
  visibility = var.visibility
  tags       = merge(var.tags, {
    Example = "Resource-group-specific"
    Scope   = "ResourceGroup"
  })
}

# Output the results
output "maintenance_configuration_id" {
  description = "The ID of the resource group maintenance configuration"
  value       = module.resource_group_maintenance_config.maintenance_configuration_id
}

output "maintenance_configuration_name" {
  description = "The name of the resource group maintenance configuration"
  value       = module.resource_group_maintenance_config.maintenance_configuration_name
}

output "maintenance_assignments" {
  description = "The maintenance assignments created for virtual machines"
  value       = module.resource_group_maintenance_config.maintenance_assignments
}

output "vm_ids" {
  description = "The IDs of the VMs included in the maintenance scope"
  value       = var.use_existing_vms ? var.existing_vm_ids : [for vm in azurerm_virtual_machine.vm : vm.id]
} 