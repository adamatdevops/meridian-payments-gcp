variable "project_id" {
  description = "Google Cloud project ID."
  type        = string
}

variable "region" {
  description = "Primary Google Cloud region."
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to project resources."
  type        = string
  default     = "meridian-poc"
}

variable "reviewer_member" {
  description = "IAM member granted project Viewer access for assessment review."
  type        = string
  default     = "group:gcp-hr@comm-it.cloud"

  validation {
    condition     = can(regex("^(user|group):[^@\\s]+@[^@\\s]+$", var.reviewer_member))
    error_message = "The reviewer member must be a user: or group: principal with an email address."
  }
}

variable "database_name" {
  description = "PostgreSQL database name."
  type        = string
  default     = "meridian"
}

variable "database_user" {
  description = "PostgreSQL application user."
  type        = string
  default     = "meridian_app"
}

variable "database_password" {
  description = "Synthetic database password supplied only during Terraform execution."
  type        = string
  sensitive   = true
  ephemeral   = true

  validation {
    condition     = length(var.database_password) >= 16
    error_message = "The synthetic database password must contain at least 16 characters."
  }
}

variable "third_party_token" {
  description = "Synthetic third-party token supplied only during Terraform execution."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "database_password_version" {
  description = "Version counter used to rotate the write-only database password."
  type        = number
  default     = 1

  validation {
    condition     = var.database_password_version >= 1 && floor(var.database_password_version) == var.database_password_version
    error_message = "The database password version must be a positive integer."
  }
}

variable "third_party_token_version" {
  description = "Version counter used to rotate the write-only third-party token."
  type        = number
  default     = 1

  validation {
    condition     = var.third_party_token_version >= 1 && floor(var.third_party_token_version) == var.third_party_token_version
    error_message = "The third-party token version must be a positive integer."
  }
}

variable "deletion_protection" {
  description = "Protect the Cloud SQL instance from accidental deletion."
  type        = bool
  default     = true
}
