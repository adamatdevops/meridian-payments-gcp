output "service_url" {
  description = "Public Cloud Run service URL."
  value       = google_cloud_run_v2_service.api.uri
}

output "migration_job_name" {
  description = "Cloud Run migration job name."
  value       = google_cloud_run_v2_job.migration.name
}
