# Variables for Resource Group-specific Maintenance Configuration Example

variable "subscription_id" {
  description = "The Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group for the maintenance configuration"
  type        = string
  default     = "maintenance-vm-rg"
}

variable "maintenance_config_name" {
  description = "The name of the maintenance configuration"
  type        = string
  default     = "vm-maintenance-config"
}

variable "location" {
  description = "The Azure region for the maintenance configuration"
  type        = string
  default     = "West US 2"
}

# VM Configuration
variable "vm_count" {
  description = "Number of VMs to create for the example"
  type        = number
  default     = 2
  validation {
    condition     = var.vm_count >= 1 && var.vm_count <= 10
    error_message = "vm_count must be between 1 and 10."
  }
}

variable "use_existing_vms" {
  description = "Whether to use existing VMs instead of creating new ones"
  type        = bool
  default     = false
}

variable "existing_vm_ids" {
  description = "List of existing VM IDs to include in maintenance scope"
  type        = list(string)
  default     = []
}

variable "ssh_public_key" {
  description = "SSH public key for VM access"
  type        = string
  default     = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQC..."
}

# Maintenance window variables
variable "window_start_time_utc" {
  description = "The start time of the maintenance window in RFC3339 format"
  type        = string
  default     = "2023-01-01T22:00:00Z"  # 10 PM UTC
}

variable "window_duration_in_hours" {
  description = "The duration of the maintenance window in hours"
  type        = number
  default     = 6
  validation {
    condition     = var.window_duration_in_hours >= 1 && var.window_duration_in_hours <= 24
    error_message = "window_duration_in_hours must be between 1 and 24 hours."
  }
}

variable "time_zone" {
  description = "The time zone for the maintenance window"
  type        = string
  default     = "UTC"
}

variable "recurrence_type" {
  description = "The type of recurrence"
  type        = string
  default     = "Weekly"
  validation {
    condition     = contains(["Daily", "Weekly", null], var.recurrence_type)
    error_message = "recurrence_type must be 'Daily', 'Weekly', or null."
  }
}

variable "recurrence_days" {
  description = "List of days for recurrence"
  type        = list(string)
  default     = ["Saturday"]
  validation {
    condition = alltrue([
      for day in var.recurrence_days : contains([
        "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
      ], day)
    ])
    error_message = "recurrence_days must contain valid day names."
  }
}

# Update configuration variables
variable "reboot_setting" {
  description = "The reboot setting for the maintenance configuration"
  type        = string
  default     = "IfRequired"
  validation {
    condition     = contains(["IfRequired", "Never", "Always"], var.reboot_setting)
    error_message = "reboot_setting must be 'IfRequired', 'Never', or 'Always'."
  }
}

variable "linux_classifications_to_include" {
  description = "List of Linux update classifications to include"
  type        = list(string)
  default     = ["Critical", "Security", "Other"]
  validation {
    condition = alltrue([
      for classification in var.linux_classifications_to_include : contains([
        "Critical", "Security", "Other"
      ], classification)
    ])
    error_message = "linux_classifications_to_include must contain valid classifications."
  }
}

variable "windows_classifications_to_include" {
  description = "List of Windows update classifications to include"
  type        = list(string)
  default     = ["Critical", "Security", "Definition"]
  validation {
    condition = alltrue([
      for classification in var.windows_classifications_to_include : contains([
        "Critical", "Security", "Definition", "FeaturePack", "ServicePack", "Tools", "UpdateRollup", "Updates"
      ], classification)
    ])
    error_message = "windows_classifications_to_include must contain valid classifications."
  }
}

variable "visibility" {
  description = "The visibility of the maintenance configuration"
  type        = string
  default     = "Custom"
  validation {
    condition     = contains(["Custom", "Public"], var.visibility)
    error_message = "visibility must be 'Custom' or 'Public'."
  }
}

variable "tags" {
  description = "Tags to assign to the resources"
  type        = map(string)
  default = {
    Environment = "Development"
    Purpose     = "Maintenance"
    Example     = "Resource-group-specific"
  }
} 