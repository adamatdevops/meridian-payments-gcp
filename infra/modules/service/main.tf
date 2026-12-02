locals {
  common_environment = {
    CANDIDATE_NAME           = var.candidate_name
    GIT_COMMIT               = var.git_commit
    REGION                   = var.region
    GOOGLE_CLOUD_PROJECT     = var.project_id
    DB_NAME                  = var.database_name
    DB_USER                  = var.database_user
    INSTANCE_CONNECTION_NAME = var.instance_connection_name
    DB_PASSWORD_SECRET       = var.database_password_secret
    THIRD_PARTY_TOKEN_SECRET = var.third_party_token_secret
  }
  labels = {
    application = "meridian-poc"
    environment = "assessment"
    managed_by  = "terraform"
  }
}

resource "google_cloud_run_v2_service" "api" {
  name                = "${var.name_prefix}-api"
  project             = var.project_id
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false
  labels              = local.labels

  template {
    service_account                  = var.app_service_account
    max_instance_request_concurrency = 40

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    containers {
      image = var.image

      ports {
        container_port = 8080
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
        cpu_idle = true
      }

      dynamic "env" {
        for_each = local.common_environment
        content {
          name  = env.key
          value = env.value
        }
      }

      startup_probe {
        initial_delay_seconds = 0
        timeout_seconds       = 2
        period_seconds        = 3
        failure_threshold     = 10

        tcp_socket {
          port = 8080
        }
      }
    }

    vpc_access {
      egress = "PRIVATE_RANGES_ONLY"

      network_interfaces {
        network    = var.network_name
        subnetwork = var.subnetwork_name
        tags       = ["${var.name_prefix}-run"]
      }
    }
  }
}

resource "google_cloud_run_v2_service_iam_member" "public" {
  project  = var.project_id
  location = google_cloud_run_v2_service.api.location
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_job" "migration" {
  name                = "${var.name_prefix}-migration"
  project             = var.project_id
  location            = var.region
  deletion_protection = false
  labels              = local.labels

  template {
    task_count  = 1
    parallelism = 1

    template {
      service_account = var.migration_service_account
      timeout         = "600s"
      max_retries     = 1

      containers {
        image   = var.image
        command = ["/app/migrate"]

        resources {
          limits = {
            cpu    = "1"
            memory = "512Mi"
          }
        }

        dynamic "env" {
          for_each = local.common_environment
          content {
            name  = env.key
            value = env.value
          }
        }
      }

      vpc_access {
        egress = "PRIVATE_RANGES_ONLY"

        network_interfaces {
          network    = var.network_name
          subnetwork = var.subnetwork_name
          tags       = ["${var.name_prefix}-migration"]
        }
      }
    }
  }
}
