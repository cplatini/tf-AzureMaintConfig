# Required Variables
variable "subscription_id" {
  description = "The Azure subscription ID"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the maintenance configuration will be created"
  type        = string
}

variable "maintenance_config_name" {
  description = "The name of the maintenance configuration"
  type        = string
}

variable "location" {
  description = "The Azure region where the maintenance configuration will be created"
  type        = string
}

variable "maintenance_scope_type" {
  description = "The scope type for the maintenance configuration. Valid values are 'Subscription' or 'ResourceGroup'"
  type        = string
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

# Maintenance Window Variables
variable "window_start_time_utc" {
  description = "The start time of the maintenance window in RFC3339 format (e.g., '2023-01-01T02:00:00Z')"
  type        = string
}

variable "window_duration_in_hours" {
  description = "The duration of the maintenance window in hours"
  type        = number
  validation {
    condition     = var.window_duration_in_hours >= 1 && var.window_duration_in_hours <= 24
    error_message = "window_duration_in_hours must be between 1 and 24 hours."
  }
}

variable "time_zone" {
  description = "The time zone for the maintenance window (e.g., 'UTC', 'America/New_York')"
  type        = string
  default     = "UTC"
}

# Recurrence Variables
variable "recurrence_type" {
  description = "The type of recurrence. Valid values are 'Daily', 'Weekly', or null for one-time"
  type        = string
  default     = "Weekly"
  validation {
    condition     = contains(["Daily", "Weekly", null], var.recurrence_type)
    error_message = "recurrence_type must be 'Daily', 'Weekly', or null."
  }
}

variable "recurrence_days" {
  description = "List of days for recurrence. For Weekly: ['Monday', 'Tuesday', etc.]. For Daily: ['Monday', 'Tuesday', etc.]"
  type        = list(string)
  default     = ["Sunday"]
  validation {
    condition = alltrue([
      for day in var.recurrence_days : contains([
        "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
      ], day)
    ])
    error_message = "recurrence_days must contain valid day names: Monday, Tuesday, Wednesday, Thursday, Friday, Saturday, Sunday."
  }
}

# Update Configuration Variables
variable "update_type" {
  description = "The type of updates to apply. Valid values are 'Image', 'Software', or 'All'"
  type        = string
  default     = "All"
  validation {
    condition     = contains(["Image", "Software", "All"], var.update_type)
    error_message = "update_type must be 'Image', 'Software', or 'All'."
  }
}

variable "reboot_setting" {
  description = "The reboot setting for the maintenance configuration. Valid values are 'IfRequired', 'Never', 'Always'"
  type        = string
  default     = "IfRequired"
  validation {
    condition     = contains(["IfRequired", "Never", "Always"], var.reboot_setting)
    error_message = "reboot_setting must be 'IfRequired', 'Never', or 'Always'."
  }
}

# Linux Update Variables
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
    error_message = "linux_classifications_to_include must contain valid classifications: Critical, Security, Other."
  }
}

variable "linux_package_names_mask_to_exclude" {
  description = "List of Linux package names to exclude from updates"
  type        = list(string)
  default     = []
}

variable "linux_package_names_mask_to_include" {
  description = "List of Linux package names to include in updates"
  type        = list(string)
  default     = []
}

# Windows Update Variables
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
    error_message = "windows_classifications_to_include must contain valid classifications: Critical, Security, Definition, FeaturePack, ServicePack, Tools, UpdateRollup, Updates."
  }
}

variable "windows_kb_numbers_to_exclude" {
  description = "List of Windows KB numbers to exclude from updates"
  type        = list(string)
  default     = []
}

variable "windows_kb_numbers_to_include" {
  description = "List of Windows KB numbers to include in updates"
  type        = list(string)
  default     = []
}

# Visibility and Tags
variable "visibility" {
  description = "The visibility of the maintenance configuration. Valid values are 'Custom' or 'Public'"
  type        = string
  default     = "Custom"
  validation {
    condition     = contains(["Custom", "Public"], var.visibility)
    error_message = "visibility must be 'Custom' or 'Public'."
  }
}

variable "tags" {
  description = "A mapping of tags to assign to the maintenance configuration"
  type        = map(string)
  default     = {}
} 