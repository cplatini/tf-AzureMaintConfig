# Azure Maintenance Configuration Module
# This module creates and manages Azure Maintenance Configurations

terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

# Main maintenance configuration resource
resource "azurerm_maintenance_configuration" "maintenance_config" {
  name                = var.maintenance_config_name
  resource_group_name = var.resource_group_name
  location            = var.location
  scope               = var.maintenance_scope_type

  # Maintenance window configuration
  window {
    start_time              = var.window_start_time_utc
    duration                = var.window_duration_in_hours
    time_zone               = var.time_zone
    recur_every             = var.recurrence_type == "Weekly" ? "Week" : null
    recur_every_days        = var.recurrence_type == "Daily" ? var.recurrence_days : null
    recur_every_weeks       = var.recurrence_type == "Weekly" ? 1 : null
    recur_every_week_days   = var.recurrence_type == "Weekly" ? var.recurrence_days : null
  }

  # Update configuration
  install_patches {
    linux {
      classifications_to_include = var.linux_classifications_to_include
      package_names_mask_to_exclude = var.linux_package_names_mask_to_exclude
      package_names_mask_to_include = var.linux_package_names_mask_to_include
    }
    windows {
      classifications_to_include = var.windows_classifications_to_include
      kb_numbers_to_exclude     = var.windows_kb_numbers_to_exclude
      kb_numbers_to_include     = var.windows_kb_numbers_to_include
    }
    reboot = var.reboot_setting
  }

  # Visibility settings
  visibility = var.visibility

  # Tags
  tags = var.tags

  # Lifecycle to handle updates
  lifecycle {
    create_before_destroy = true
  }
}

# Optional: Create maintenance assignments for specific resources
resource "azurerm_maintenance_assignment_virtual_machine" "vm_assignments" {
  for_each = var.maintenance_scope_type == "ResourceGroup" ? toset(var.maintenance_scope_ids) : toset([])

  location                     = var.location
  maintenance_configuration_id = azurerm_maintenance_configuration.maintenance_config.id
  virtual_machine_id           = each.value
} 