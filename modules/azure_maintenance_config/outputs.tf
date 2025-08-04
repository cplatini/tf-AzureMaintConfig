# Output the maintenance configuration ID
output "maintenance_configuration_id" {
  description = "The ID of the maintenance configuration"
  value       = azurerm_maintenance_configuration.maintenance_config.id
}

# Output the maintenance configuration name
output "maintenance_configuration_name" {
  description = "The name of the maintenance configuration"
  value       = azurerm_maintenance_configuration.maintenance_config.name
}

# Output the maintenance configuration resource group
output "maintenance_configuration_resource_group" {
  description = "The resource group name of the maintenance configuration"
  value       = azurerm_maintenance_configuration.maintenance_config.resource_group_name
}

# Output the maintenance configuration location
output "maintenance_configuration_location" {
  description = "The location of the maintenance configuration"
  value       = azurerm_maintenance_configuration.maintenance_config.location
}

# Output the maintenance configuration scope
output "maintenance_configuration_scope" {
  description = "The scope of the maintenance configuration"
  value       = azurerm_maintenance_configuration.maintenance_config.scope
}

# Output the maintenance window details
output "maintenance_window" {
  description = "The maintenance window configuration"
  value = {
    start_time = azurerm_maintenance_configuration.maintenance_config.window[0].start_time
    duration   = azurerm_maintenance_configuration.maintenance_config.window[0].duration
    time_zone  = azurerm_maintenance_configuration.maintenance_config.window[0].time_zone
  }
}

# Output the recurrence details
output "maintenance_recurrence" {
  description = "The recurrence configuration"
  value = {
    recur_every           = azurerm_maintenance_configuration.maintenance_config.window[0].recur_every
    recur_every_days      = azurerm_maintenance_configuration.maintenance_config.window[0].recur_every_days
    recur_every_weeks     = azurerm_maintenance_configuration.maintenance_config.window[0].recur_every_weeks
    recur_every_week_days = azurerm_maintenance_configuration.maintenance_config.window[0].recur_every_week_days
  }
}

# Output the install patches configuration
output "install_patches_config" {
  description = "The install patches configuration"
  value = {
    linux_classifications_to_include = azurerm_maintenance_configuration.maintenance_config.install_patches[0].linux[0].classifications_to_include
    windows_classifications_to_include = azurerm_maintenance_configuration.maintenance_config.install_patches[0].windows[0].classifications_to_include
    reboot = azurerm_maintenance_configuration.maintenance_config.install_patches[0].reboot
  }
}

# Output the visibility setting
output "maintenance_visibility" {
  description = "The visibility setting of the maintenance configuration"
  value       = azurerm_maintenance_configuration.maintenance_config.visibility
}

# Output the tags
output "maintenance_tags" {
  description = "The tags assigned to the maintenance configuration"
  value       = azurerm_maintenance_configuration.maintenance_config.tags
}

# Output the maintenance assignments (if any)
output "maintenance_assignments" {
  description = "The maintenance assignments created for virtual machines"
  value = {
    for k, v in azurerm_maintenance_assignment_virtual_machine.vm_assignments : k => {
      id                     = v.id
      virtual_machine_id     = v.virtual_machine_id
      maintenance_config_id  = v.maintenance_configuration_id
    }
  }
} 