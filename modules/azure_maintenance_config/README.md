# Azure Maintenance Configuration Terraform Module

This Terraform module creates and manages Azure Maintenance Configurations (`Microsoft.Maintenance/maintenanceConfigs`) with comprehensive scheduling, scope management, and update configuration options.

## Features

- **Flexible Scheduling**: Configure maintenance windows with custom start times, durations, and recurrence patterns
- **Multiple Scope Types**: Support for subscription-wide or resource group-specific maintenance configurations
- **OS-Specific Updates**: Separate configurations for Linux and Windows update classifications
- **Reboot Control**: Configurable reboot settings (IfRequired, Never, Always)
- **Resource Assignments**: Automatic creation of maintenance assignments for virtual machines
- **Validation**: Comprehensive input validation for all parameters

## Usage

### Basic Example - Subscription-wide Maintenance

```hcl
module "maintenance_config" {
  source = "./modules/azure_maintenance_config"

  subscription_id         = "your-subscription-id"
  resource_group_name    = "maintenance-rg"
  maintenance_config_name = "prod-maintenance-config"
  location              = "East US"
  maintenance_scope_type = "Subscription"
  
  # Maintenance window - Every Sunday at 2 AM UTC for 4 hours
  window_start_time_utc    = "2023-01-01T02:00:00Z"
  window_duration_in_hours = 4
  time_zone               = "UTC"
  recurrence_type         = "Weekly"
  recurrence_days         = ["Sunday"]
  
  # Update configuration
  reboot_setting = "IfRequired"
  linux_classifications_to_include = ["Critical", "Security"]
  windows_classifications_to_include = ["Critical", "Security"]
  
  tags = {
    Environment = "Production"
    Purpose     = "Maintenance"
  }
}
```

### Resource Group-specific Maintenance

```hcl
module "maintenance_config" {
  source = "./modules/azure_maintenance_config"

  subscription_id         = "your-subscription-id"
  resource_group_name    = "maintenance-rg"
  maintenance_config_name = "dev-maintenance-config"
  location              = "West US 2"
  maintenance_scope_type = "ResourceGroup"
  maintenance_scope_ids  = [
    "/subscriptions/your-subscription-id/resourceGroups/dev-rg/providers/Microsoft.Compute/virtualMachines/vm1",
    "/subscriptions/your-subscription-id/resourceGroups/dev-rg/providers/Microsoft.Compute/virtualMachines/vm2"
  ]
  
  # Maintenance window - Every Saturday at 10 PM UTC for 6 hours
  window_start_time_utc    = "2023-01-01T22:00:00Z"
  window_duration_in_hours = 6
  time_zone               = "UTC"
  recurrence_type         = "Weekly"
  recurrence_days         = ["Saturday"]
  
  # Update configuration
  reboot_setting = "IfRequired"
  linux_classifications_to_include = ["Critical", "Security", "Other"]
  windows_classifications_to_include = ["Critical", "Security", "Definition"]
  
  tags = {
    Environment = "Development"
    Purpose     = "Maintenance"
  }
}
```

### Daily Maintenance Window

```hcl
module "maintenance_config" {
  source = "./modules/azure_maintenance_config"

  subscription_id         = "your-subscription-id"
  resource_group_name    = "maintenance-rg"
  maintenance_config_name = "daily-maintenance-config"
  location              = "Central US"
  maintenance_scope_type = "Subscription"
  
  # Daily maintenance window at 3 AM UTC for 2 hours
  window_start_time_utc    = "2023-01-01T03:00:00Z"
  window_duration_in_hours = 2
  time_zone               = "UTC"
  recurrence_type         = "Daily"
  recurrence_days         = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
  
  # Update configuration
  reboot_setting = "Never"
  linux_classifications_to_include = ["Security"]
  windows_classifications_to_include = ["Security"]
  
  tags = {
    Environment = "Production"
    Purpose     = "Daily Maintenance"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| subscription_id | The Azure subscription ID | `string` | n/a | yes |
| resource_group_name | The name of the resource group | `string` | n/a | yes |
| maintenance_config_name | The name of the maintenance configuration | `string` | n/a | yes |
| location | The Azure region | `string` | n/a | yes |
| maintenance_scope_type | The scope type (Subscription or ResourceGroup) | `string` | n/a | yes |
| maintenance_scope_ids | List of resource IDs for scope | `list(string)` | `[]` | no |
| window_start_time_utc | Start time in RFC3339 format | `string` | n/a | yes |
| window_duration_in_hours | Duration in hours (1-24) | `number` | n/a | yes |
| time_zone | Time zone for the window | `string` | `"UTC"` | no |
| recurrence_type | Recurrence type (Daily, Weekly, null) | `string` | `"Weekly"` | no |
| recurrence_days | List of days for recurrence | `list(string)` | `["Sunday"]` | no |
| update_type | Type of updates (Image, Software, All) | `string` | `"All"` | no |
| reboot_setting | Reboot setting (IfRequired, Never, Always) | `string` | `"IfRequired"` | no |
| linux_classifications_to_include | Linux update classifications | `list(string)` | `["Critical", "Security"]` | no |
| windows_classifications_to_include | Windows update classifications | `list(string)` | `["Critical", "Security"]` | no |
| visibility | Visibility setting (Custom, Public) | `string` | `"Custom"` | no |
| tags | Tags to assign | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| maintenance_configuration_id | The ID of the maintenance configuration |
| maintenance_configuration_name | The name of the maintenance configuration |
| maintenance_configuration_resource_group | The resource group name |
| maintenance_configuration_location | The location |
| maintenance_configuration_scope | The scope |
| maintenance_window | The maintenance window configuration |
| maintenance_recurrence | The recurrence configuration |
| install_patches_config | The install patches configuration |
| maintenance_visibility | The visibility setting |
| maintenance_tags | The assigned tags |
| maintenance_assignments | The maintenance assignments |

## Best Practices

### 1. State Management

- Use remote state storage (Azure Storage, Terraform Cloud, etc.)
- Implement state locking to prevent concurrent modifications
- Use workspaces for different environments

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "terraform-state-rg"
    storage_account_name = "tfstate12345"
    container_name      = "tfstate"
    key                 = "maintenance-config.terraform.tfstate"
  }
}
```

### 2. Testing

- Use `terraform plan` to validate changes before applying
- Test in a non-production environment first
- Use `terraform validate` to check syntax

```bash
# Validate the configuration
terraform validate

# Plan the changes
terraform plan -var-file="prod.tfvars"

# Apply the changes
terraform apply -var-file="prod.tfvars"
```

### 3. Maintenance Window Planning

- Schedule maintenance during low-traffic periods
- Consider time zones for global deployments
- Plan for sufficient duration to complete updates
- Test maintenance procedures in development first

### 4. Security Considerations

- Use least-privilege access for maintenance configurations
- Regularly review and update maintenance schedules
- Monitor maintenance activities through Azure Monitor
- Implement proper tagging for cost tracking

## Updating Existing Configurations

### 1. Modify Maintenance Window

```hcl
# Update the start time and duration
window_start_time_utc    = "2023-01-01T04:00:00Z"  # Changed from 2 AM to 4 AM
window_duration_in_hours = 6                        # Changed from 4 to 6 hours
```

### 2. Change Recurrence Pattern

```hcl
# Change from weekly to daily
recurrence_type = "Daily"
recurrence_days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
```

### 3. Update Scope

```hcl
# Add more VMs to the maintenance scope
maintenance_scope_ids = [
  "/subscriptions/.../virtualMachines/vm1",
  "/subscriptions/.../virtualMachines/vm2",
  "/subscriptions/.../virtualMachines/vm3"  # New VM
]
```

### 4. Handle Drift

If manual changes are made outside of Terraform:

```bash
# Refresh state to detect drift
terraform refresh

# Plan to see differences
terraform plan

# Apply to enforce desired state
terraform apply
```

## Troubleshooting

### Common Issues

1. **Invalid time format**: Ensure `window_start_time_utc` is in RFC3339 format
2. **Scope validation errors**: Verify resource IDs exist and are accessible
3. **Permission errors**: Ensure service principal has required permissions
4. **State conflicts**: Use `terraform refresh` and `terraform plan` to resolve

### Debugging

```bash
# Enable debug logging
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform.log

# Run terraform commands
terraform plan
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | ~> 3.0 |

## License

This module is licensed under the MIT License. 