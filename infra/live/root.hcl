locals {
  project_id   = get_env("GCP_PROJECT_ID")
  region       = get_env("GCP_REGION", "europe-west1")
  state_bucket = get_env("TF_STATE_BUCKET")
}

terraform_binary = "terraform"

remote_state {
  backend = "gcs"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket = local.state_bucket
    prefix = "meridian/${path_relative_to_include()}"
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "google" {
  project = "${local.project_id}"
  region  = "${local.region}"
}
EOF
}

inputs = {
  project_id  = local.project_id
  region      = local.region
  name_prefix = "meridian-poc"
}
