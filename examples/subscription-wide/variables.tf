# Variables for Subscription-wide Maintenance Configuration Example

variable "subscription_id" {
  description = "The Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group for the maintenance configuration"
  type        = string
  default     = "maintenance-config-rg"
}

variable "maintenance_config_name" {
  description = "The name of the maintenance configuration"
  type        = string
  default     = "subscription-maintenance-config"
}

variable "location" {
  description = "The Azure region for the maintenance configuration"
  type        = string
  default     = "East US"
}

# Maintenance window variables
variable "window_start_time_utc" {
  description = "The start time of the maintenance window in RFC3339 format"
  type        = string
  default     = "2023-01-01T02:00:00Z"
}

variable "window_duration_in_hours" {
  description = "The duration of the maintenance window in hours"
  type        = number
  default     = 4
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
  default     = ["Sunday"]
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
  default     = ["Critical", "Security"]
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
  default     = ["Critical", "Security"]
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
    Example     = "Subscription-wide"
  }
} 