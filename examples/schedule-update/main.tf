# Example: Updating Maintenance Schedule Configuration
# This example demonstrates how to modify an existing maintenance configuration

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

# Call the maintenance configuration module
module "schedule_update_maintenance_config" {
  source = "../../modules/azure_maintenance_config"

  # Basic configuration
  subscription_id         = var.subscription_id
  resource_group_name    = azurerm_resource_group.maintenance_rg.name
  maintenance_config_name = var.maintenance_config_name
  location              = var.location
  maintenance_scope_type = var.maintenance_scope_type
  maintenance_scope_ids  = var.maintenance_scope_ids
  
  # Updated maintenance window - Changed from original schedule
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
    Example = "Schedule-update"
    Updated = timestamp()
  })
}

# Output the results
output "maintenance_configuration_id" {
  description = "The ID of the updated maintenance configuration"
  value       = module.schedule_update_maintenance_config.maintenance_configuration_id
}

output "maintenance_configuration_name" {
  description = "The name of the updated maintenance configuration"
  value       = module.schedule_update_maintenance_config.maintenance_configuration_name
}

output "maintenance_window" {
  description = "The updated maintenance window configuration"
  value       = module.schedule_update_maintenance_config.maintenance_window
}

output "maintenance_recurrence" {
  description = "The updated recurrence configuration"
  value       = module.schedule_update_maintenance_config.maintenance_recurrence
}

output "update_timestamp" {
  description = "Timestamp when the configuration was last updated"
  value       = timestamp()
} 