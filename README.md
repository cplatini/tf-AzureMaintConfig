# Azure Maintenance Configuration Terraform Module

A comprehensive Terraform module for creating and managing Azure Maintenance Configurations (`Microsoft.Maintenance/maintenanceConfigs`) with flexible scheduling, scope management, and update configuration options.

## 🚀 Features

- **Flexible Scheduling**: Configure maintenance windows with custom start times, durations, and recurrence patterns
- **Multiple Scope Types**: Support for subscription-wide or resource group-specific maintenance configurations
- **OS-Specific Updates**: Separate configurations for Linux and Windows update classifications
- **Reboot Control**: Configurable reboot settings (IfRequired, Never, Always)
- **Resource Assignments**: Automatic creation of maintenance assignments for virtual machines
- **Comprehensive Validation**: Input validation for all parameters
- **State Management**: Lifecycle rules for safe updates and drift handling

## 📁 Project Structure

```
AzureMaintConfig/
├── modules/
│   └── azure_maintenance_config/
│       ├── main.tf              # Main resource configuration
│       ├── variables.tf         # Input variables with validation
│       ├── outputs.tf           # Output values
│       └── README.md            # Module documentation
├── examples/
│   ├── subscription-wide/       # Subscription-wide maintenance example
│   ├── resource-group-specific/ # Resource group-specific maintenance example
│   └── schedule-update/         # Schedule update example
└── README.md                    # This file
```

## 🛠️ Quick Start

### Prerequisites

1. **Azure CLI** installed and authenticated
2. **Terraform** >= 1.0 installed
3. **Azure Subscription** with appropriate permissions

### Authentication

```bash
# Login to Azure
az login

# Set your subscription
az account set --subscription "your-subscription-id"
```

### Basic Usage

1. **Clone or download this repository**

2. **Navigate to an example directory**
   ```bash
   cd examples/subscription-wide
   ```

3. **Copy and configure the variables file**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

4. **Initialize Terraform**
   ```bash
   terraform init
   ```

5. **Plan the deployment**
   ```bash
   terraform plan
   ```

6. **Apply the configuration**
   ```bash
   terraform apply
   ```

## 📋 Examples

### 1. Subscription-wide Maintenance

Creates a maintenance configuration that applies to the entire subscription.

```bash
cd examples/subscription-wide
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your subscription ID
terraform init
terraform plan
terraform apply
```

**Configuration:**
- Every Sunday at 2 AM UTC for 4 hours
- Critical and Security updates for both Linux and Windows
- Reboot if required

### 2. Resource Group-specific Maintenance

Creates a maintenance configuration for specific VMs in a resource group.

```bash
cd examples/resource-group-specific
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your subscription ID and VM IDs
terraform init
terraform plan
terraform apply
```

**Configuration:**
- Every Saturday at 10 PM UTC for 6 hours
- Critical, Security, and Other updates for Linux
- Critical, Security, and Definition updates for Windows
- Automatic VM assignments

### 3. Schedule Update Example

Demonstrates how to update an existing maintenance configuration.

```bash
cd examples/schedule-update
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your subscription ID
terraform init
terraform plan
terraform apply
```

**Changes Applied:**
- Start time: 2 AM → 4 AM UTC
- Duration: 4 → 6 hours
- Recurrence: Weekly → Daily
- Days: Sunday → Weekdays
- Updates: Critical+Security → Security only

## 🔧 Module Usage

### Basic Module Call

```hcl
module "maintenance_config" {
  source = "./modules/azure_maintenance_config"

  subscription_id         = "your-subscription-id"
  resource_group_name    = "maintenance-rg"
  maintenance_config_name = "prod-maintenance-config"
  location              = "East US"
  maintenance_scope_type = "Subscription"
  
  # Maintenance window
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

### Advanced Module Call

```hcl
module "maintenance_config" {
  source = "./modules/azure_maintenance_config"

  subscription_id         = "your-subscription-id"
  resource_group_name    = "maintenance-rg"
  maintenance_config_name = "dev-maintenance-config"
  location              = "West US 2"
  maintenance_scope_type = "ResourceGroup"
  maintenance_scope_ids  = [
    "/subscriptions/.../virtualMachines/vm1",
    "/subscriptions/.../virtualMachines/vm2"
  ]
  
  # Custom maintenance window
  window_start_time_utc    = "2023-01-01T22:00:00Z"
  window_duration_in_hours = 6
  time_zone               = "UTC"
  recurrence_type         = "Weekly"
  recurrence_days         = ["Saturday"]
  
  # Custom update configuration
  reboot_setting = "IfRequired"
  linux_classifications_to_include = ["Critical", "Security", "Other"]
  windows_classifications_to_include = ["Critical", "Security", "Definition"]
  
  # Advanced settings
  visibility = "Custom"
  tags = {
    Environment = "Development"
    Purpose     = "Maintenance"
    Owner       = "DevOps Team"
  }
}
```

## 🔄 Updating Configurations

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

## 🛡️ Best Practices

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

## 🔍 Troubleshooting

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

### Validation Errors

The module includes comprehensive validation for all inputs. Common validation errors:

- **Invalid scope type**: Must be "Subscription" or "ResourceGroup"
- **Invalid duration**: Must be between 1 and 24 hours
- **Invalid recurrence days**: Must be valid day names
- **Invalid classifications**: Must be valid update classifications

## 📊 Monitoring and Management

### Azure Monitor Integration

```hcl
# Add monitoring tags
tags = {
  Environment = "Production"
  Purpose     = "Maintenance"
  Monitor     = "true"
  AlertGroup  = "maintenance-alerts"
}
```

### Cost Tracking

```hcl
# Add cost tracking tags
tags = {
  Environment = "Production"
  Purpose     = "Maintenance"
  CostCenter  = "IT-Operations"
  Project     = "Infrastructure-Maintenance"
}
```

## 📚 API Reference

### Input Variables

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
| reboot_setting | Reboot setting (IfRequired, Never, Always) | `string` | `"IfRequired"` | no |
| linux_classifications_to_include | Linux update classifications | `list(string)` | `["Critical", "Security"]` | no |
| windows_classifications_to_include | Windows update classifications | `list(string)` | `["Critical", "Security"]` | no |
| visibility | Visibility setting (Custom, Public) | `string` | `"Custom"` | no |
| tags | Tags to assign | `map(string)` | `{}` | no |

### Output Values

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

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For issues and questions:

1. Check the troubleshooting section above
2. Review the examples in the `examples/` directory
3. Check the module documentation in `modules/azure_maintenance_config/README.md`
4. Open an issue on GitHub

## 📈 Roadmap

- [ ] Support for additional resource types (VMSS, AKS, etc.)
- [ ] Integration with Azure Policy for compliance
- [ ] Advanced scheduling options (monthly, custom patterns)
- [ ] Pre-maintenance health checks
- [ ] Post-maintenance validation
- [ ] Integration with Azure DevOps pipelines 