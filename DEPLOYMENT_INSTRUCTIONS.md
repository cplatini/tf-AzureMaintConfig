# Azure Maintenance Configuration - Deployment Instructions

This document provides step-by-step instructions for deploying the Azure Maintenance Configuration Terraform module.

## Prerequisites

### 1. Install Required Tools

```bash
# Install Azure CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Install Terraform
curl -fsSL https://apt.releases.hashicorp.com/gpg | sudo apt-key add -
sudo apt-add-repository "deb [arch=amd64] https://apt.releases.hashicorp.com $(lsb_release -cs) main"
sudo apt-get update && sudo apt-get install terraform

# Verify installations
az --version
terraform --version
```

### 2. Azure Authentication

```bash
# Login to Azure
az login

# List available subscriptions
az account list --output table

# Set your subscription
az account set --subscription "your-subscription-id"

# Verify current subscription
az account show
```

### 3. Required Permissions

Ensure your Azure account has the following permissions:
- **Contributor** or **Owner** role on the subscription
- **Contributor** role on the resource group (if using existing)
- **Maintenance Configuration Contributor** role (if available)

## Step-by-Step Deployment

### Step 1: Choose Your Example

Navigate to the appropriate example directory based on your needs:

```bash
# For subscription-wide maintenance
cd examples/subscription-wide

# For resource group-specific maintenance
cd examples/resource-group-specific

# For schedule updates
cd examples/schedule-update
```

### Step 2: Configure Variables

```bash
# Copy the example variables file
cp terraform.tfvars.example terraform.tfvars

# Edit the variables file with your values
nano terraform.tfvars
```

**Required Variables to Update:**

```hcl
# Required: Your Azure subscription ID
subscription_id = "your-actual-subscription-id"

# Optional: Override defaults as needed
resource_group_name    = "your-maintenance-rg"
maintenance_config_name = "your-maintenance-config"
location              = "East US"
```

### Step 3: Initialize Terraform

```bash
# Initialize Terraform and download providers
terraform init

# Verify initialization
terraform version
```

### Step 4: Validate Configuration

```bash
# Validate the configuration syntax
terraform validate

# Plan the deployment to see what will be created
terraform plan
```

**Expected Output:**
- Resource group creation
- Maintenance configuration creation
- VM assignments (if applicable)

### Step 5: Apply the Configuration

```bash
# Apply the configuration
terraform apply

# Confirm the deployment when prompted
# Type 'yes' to proceed
```

**Expected Output:**
```
Apply complete! Resources: X added, 0 changed, 0 destroyed.

Outputs:

maintenance_configuration_id = "/subscriptions/.../maintenanceConfigurations/..."
maintenance_configuration_name = "your-maintenance-config"
maintenance_window = {
  "duration" = "PT4H"
  "start_time" = "2023-01-01T02:00:00Z"
  "time_zone" = "UTC"
}
```

### Step 6: Verify Deployment

```bash
# Check the created resources in Azure
az maintenance configuration list --resource-group your-maintenance-rg

# Get details of the maintenance configuration
az maintenance configuration show \
  --resource-group your-maintenance-rg \
  --resource-name your-maintenance-config
```

## Updating Existing Configurations

### Scenario 1: Modify Maintenance Window

1. **Update the variables file:**

```hcl
# Change the start time and duration
window_start_time_utc    = "2023-01-01T04:00:00Z"  # Changed from 2 AM to 4 AM
window_duration_in_hours = 6                        # Changed from 4 to 6 hours
```

2. **Apply the changes:**

```bash
terraform plan
terraform apply
```

### Scenario 2: Change Recurrence Pattern

1. **Update the variables file:**

```hcl
# Change from weekly to daily
recurrence_type = "Daily"
recurrence_days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
```

2. **Apply the changes:**

```bash
terraform plan
terraform apply
```

### Scenario 3: Add VMs to Scope

1. **Update the variables file:**

```hcl
# Add more VMs to the maintenance scope
maintenance_scope_ids = [
  "/subscriptions/.../virtualMachines/vm1",
  "/subscriptions/.../virtualMachines/vm2",
  "/subscriptions/.../virtualMachines/vm3"  # New VM
]
```

2. **Apply the changes:**

```bash
terraform plan
terraform apply
```

## Handling Drift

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

### Common Issues and Solutions

#### 1. Authentication Errors

```bash
# Re-authenticate with Azure
az login

# Check current subscription
az account show

# Set correct subscription
az account set --subscription "your-subscription-id"
```

#### 2. Permission Errors

```bash
# Check your role assignments
az role assignment list --assignee $(az account show --query user.name -o tsv)

# Request necessary permissions from your Azure administrator
```

#### 3. Resource Not Found Errors

```bash
# Verify resource IDs exist
az vm show --ids "/subscriptions/.../virtualMachines/vm1"

# Check resource group exists
az group show --name your-resource-group-name
```

#### 4. Validation Errors

```bash
# Check variable validation
terraform validate

# Review error messages and fix variable values
```

### Debug Mode

```bash
# Enable debug logging
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform.log

# Run terraform commands
terraform plan

# Check the log file
cat terraform.log
```

## Cleanup

### Destroy Resources

```bash
# Plan the destruction
terraform plan -destroy

# Destroy all resources
terraform destroy

# Confirm destruction when prompted
# Type 'yes' to proceed
```

### Manual Cleanup (if needed)

```bash
# Delete resource group manually
az group delete --name your-maintenance-rg --yes

# Delete maintenance configurations
az maintenance configuration delete \
  --resource-group your-maintenance-rg \
  --resource-name your-maintenance-config
```

## Best Practices

### 1. State Management

```bash
# Use remote state storage
terraform init \
  -backend-config="resource_group_name=terraform-state-rg" \
  -backend-config="storage_account_name=tfstate12345" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=maintenance-config.terraform.tfstate"
```

### 2. Environment Separation

```bash
# Use workspaces for different environments
terraform workspace new dev
terraform workspace new staging
terraform workspace new prod

# Switch between workspaces
terraform workspace select dev
```

### 3. Variable Files

```bash
# Use different variable files for different environments
terraform plan -var-file="dev.tfvars"
terraform plan -var-file="prod.tfvars"
```

### 4. Testing

```bash
# Always test in non-production first
cd examples/subscription-wide
terraform plan -var-file="test.tfvars"

# Use terraform validate before applying
terraform validate
```

## Monitoring and Maintenance

### 1. Check Maintenance Status

```bash
# List maintenance configurations
az maintenance configuration list --resource-group your-maintenance-rg

# Get maintenance assignments
az maintenance assignment list --resource-group your-maintenance-rg
```

### 2. Monitor Maintenance Activities

```bash
# Check maintenance history
az maintenance configuration show \
  --resource-group your-maintenance-rg \
  --resource-name your-maintenance-config \
  --query "properties"
```

### 3. Update Maintenance Schedules

```bash
# Modify the terraform.tfvars file
nano terraform.tfvars

# Apply changes
terraform plan
terraform apply
```

## Security Considerations

### 1. Access Control

```bash
# Use service principals for automation
az ad sp create-for-rbac --name "terraform-maintenance" --role contributor

# Store credentials securely
export ARM_CLIENT_ID="your-client-id"
export ARM_CLIENT_SECRET="your-client-secret"
export ARM_SUBSCRIPTION_ID="your-subscription-id"
export ARM_TENANT_ID="your-tenant-id"
```

### 2. Network Security

```bash
# Restrict access to maintenance configurations
az maintenance configuration update \
  --resource-group your-maintenance-rg \
  --resource-name your-maintenance-config \
  --visibility Custom
```

### 3. Audit Logging

```bash
# Enable diagnostic settings
az monitor diagnostic-settings create \
  --resource-group your-maintenance-rg \
  --resource-name your-maintenance-config \
  --name "maintenance-audit" \
  --storage-account "your-storage-account"
```

## Support and Resources

### Documentation
- [Azure Maintenance Documentation](https://docs.microsoft.com/en-us/azure/virtual-machines/maintenance-configurations)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure CLI Maintenance Commands](https://docs.microsoft.com/en-us/cli/azure/maintenance)

### Community Support
- [Terraform Community](https://discuss.hashicorp.com/)
- [Azure Community](https://techcommunity.microsoft.com/t5/azure/ct-p/Azure)
- [GitHub Issues](https://github.com/your-repo/issues)

### Emergency Contacts
- Azure Support: [portal.azure.com](https://portal.azure.com)
- Terraform Support: [hashicorp.com/support](https://hashicorp.com/support) 