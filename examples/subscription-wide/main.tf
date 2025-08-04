# Example: Subscription-wide Maintenance Configuration
# This example creates a maintenance configuration that applies to the entire subscription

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
module "subscription_maintenance_config" {
  source = "../../modules/azure_maintenance_config"

  # Basic configuration
  subscription_id         = var.subscription_id
  resource_group_name    = azurerm_resource_group.maintenance_rg.name
  maintenance_config_name = var.maintenance_config_name
  location              = var.location
  maintenance_scope_type = "Subscription"
  
  # Maintenance window - Every Sunday at 2 AM UTC for 4 hours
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
    Example = "Subscription-wide"
    Scope   = "Subscription"
  })
}

# Output the results
output "maintenance_configuration_id" {
  description = "The ID of the subscription-wide maintenance configuration"
  value       = module.subscription_maintenance_config.maintenance_configuration_id
}

output "maintenance_configuration_name" {
  description = "The name of the subscription-wide maintenance configuration"
  value       = module.subscription_maintenance_config.maintenance_configuration_name
}

output "maintenance_window" {
  description = "The maintenance window configuration"
  value       = module.subscription_maintenance_config.maintenance_window
}

output "maintenance_recurrence" {
  description = "The recurrence configuration"
  value       = module.subscription_maintenance_config.maintenance_recurrence
} 