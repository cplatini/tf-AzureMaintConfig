# Variables for Schedule Update Maintenance Configuration Example

variable "subscription_id" {
  description = "The Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group for the maintenance configuration"
  type        = string
  default     = "maintenance-update-rg"
}

variable "maintenance_config_name" {
  description = "The name of the maintenance configuration"
  type        = string
  default     = "updated-maintenance-config"
}

variable "location" {
  description = "The Azure region for the maintenance configuration"
  type        = string
  default     = "Central US"
}

variable "maintenance_scope_type" {
  description = "The scope type for the maintenance configuration"
  type        = string
  default     = "Subscription"
  validation {
    condition     = contains(["Subscription", "ResourceGroup"], var.maintenance_scope_type)
    error_message = "maintenance_scope_type must be either 'Subscription' or 'ResourceGroup'."
  }
}

variable "maintenance_scope_ids" {
  description = "List of resource IDs for maintenance scope (required when scope_type is 'ResourceGroup')"
  type        = list(string)
  default     = []
}

# Updated maintenance window variables
variable "window_start_time_utc" {
  description = "The updated start time of the maintenance window in RFC3339 format"
  type        = string
  default     = "2023-01-01T04:00:00Z"  # Changed from 2 AM to 4 AM
}

variable "window_duration_in_hours" {
  description = "The updated duration of the maintenance window in hours"
  type        = number
  default     = 6  # Changed from 4 to 6 hours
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
  description = "The updated type of recurrence"
  type        = string
  default     = "Daily"  # Changed from Weekly to Daily
  validation {
    condition     = contains(["Daily", "Weekly", null], var.recurrence_type)
    error_message = "recurrence_type must be 'Daily', 'Weekly', or null."
  }
}

variable "recurrence_days" {
  description = "The updated list of days for recurrence"
  type        = list(string)
  default     = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]  # Changed from Sunday to weekdays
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
  default     = ["Security"]  # Changed from ["Critical", "Security"] to ["Security"] only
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
  default     = ["Security"]  # Changed from ["Critical", "Security"] to ["Security"] only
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
    Environment = "Production"
    Purpose     = "Maintenance"
    Example     = "Schedule-update"
    Updated     = "true"
  }
} 