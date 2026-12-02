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
}

variable "image" {
  description = "Immutable application container image reference."
  type        = string

  validation {
    condition     = can(regex("^.+(@sha256:[0-9a-f]{64}|:[A-Za-z0-9_.-]+)$", var.image))
    error_message = "The image must use an explicit tag or SHA-256 digest."
  }
}

variable "git_commit" {
  description = "Short Git commit SHA embedded in the health response."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{7,12}$", var.git_commit))
    error_message = "The Git commit must be a lowercase short SHA containing 7 to 12 hexadecimal characters."
  }
}

variable "candidate_name" {
  description = "Exact submitted candidate name."
  type        = string
}

variable "app_service_account" {
  description = "Application service account email."
  type        = string
}

variable "migration_service_account" {
  description = "Migration service account email."
  type        = string
}

variable "network_name" {
  description = "Custom VPC network name."
  type        = string
}

variable "subnetwork_name" {
  description = "Cloud Run subnetwork name."
  type        = string
}

variable "instance_connection_name" {
  description = "Cloud SQL instance connection name."
  type        = string
}

variable "database_name" {
  description = "Application database name."
  type        = string
}

variable "database_user" {
  description = "Application database user."
  type        = string
}

variable "database_password_secret" {
  description = "Database password Secret Manager ID."
  type        = string
}

variable "third_party_token_secret" {
  description = "Third-party token Secret Manager ID."
  type        = string
}
