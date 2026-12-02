output "artifact_repository" {
  description = "Artifact Registry repository path without an image name."
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.app.repository_id}"
}

output "app_service_account" {
  description = "Application service account email."
  value       = google_service_account.app.email
}

output "migration_service_account" {
  description = "Migration service account email."
  value       = google_service_account.migration.email
}

output "network_name" {
  description = "Custom VPC network name."
  value       = google_compute_network.main.name
}

output "subnetwork_name" {
  description = "Cloud Run subnetwork name."
  value       = google_compute_subnetwork.run.name
}

output "instance_connection_name" {
  description = "Cloud SQL instance connection name."
  value       = google_sql_database_instance.main.connection_name
}

output "database_name" {
  description = "Application database name."
  value       = google_sql_database.app.name
}

output "database_user" {
  description = "Application database user."
  value       = google_sql_user.app.name
}

output "database_password_secret" {
  description = "Database password Secret Manager ID."
  value       = google_secret_manager_secret.database_password.secret_id
}

output "third_party_token_secret" {
  description = "Third-party token Secret Manager ID."
  value       = google_secret_manager_secret.third_party_token.secret_id
}
