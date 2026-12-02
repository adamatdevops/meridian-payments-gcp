include "root" {
  path = find_in_parent_folders("root.hcl")
}

dependency "foundation" {
  config_path = "../foundation"

  mock_outputs_allowed_terraform_commands = ["validate"]
  mock_outputs = {
    app_service_account       = "app@example.iam.gserviceaccount.com"
    migration_service_account = "migration@example.iam.gserviceaccount.com"
    network_name              = "meridian-poc-vpc"
    subnetwork_name           = "meridian-poc-run"
    instance_connection_name  = "example:europe-west1:meridian-poc-postgres"
    database_name             = "meridian"
    database_user             = "meridian_app"
    database_password_secret  = "meridian-poc-db-password"
    third_party_token_secret  = "meridian-poc-third-party-token"
  }
}

terraform {
  source = "../../modules/service"
}

inputs = {
  image                     = get_env("MERIDIAN_IMAGE")
  git_commit                = get_env("GIT_COMMIT")
  candidate_name            = "Adam Keinan"
  app_service_account       = dependency.foundation.outputs.app_service_account
  migration_service_account = dependency.foundation.outputs.migration_service_account
  network_name              = dependency.foundation.outputs.network_name
  subnetwork_name           = dependency.foundation.outputs.subnetwork_name
  instance_connection_name  = dependency.foundation.outputs.instance_connection_name
  database_name             = dependency.foundation.outputs.database_name
  database_user             = dependency.foundation.outputs.database_user
  database_password_secret  = dependency.foundation.outputs.database_password_secret
  third_party_token_secret  = dependency.foundation.outputs.third_party_token_secret
}
