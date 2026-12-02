output "state_bucket_name" {
  description = "Name of the Terraform state bucket."
  value       = google_storage_bucket.terraform_state.name
}
