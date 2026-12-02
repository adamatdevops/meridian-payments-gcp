include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules/foundation"
}

inputs = {
  deletion_protection = get_env("CLOUD_SQL_DELETION_PROTECTION", "true") == "true"
}
