locals {
  env_lines = [for line in split("\n", replace(var.env_vars, "\r", "")) : trimspace(line)]
  parsed_env_vars = {
    for line in local.env_lines :
    trimspace(split("=", line)[0]) => trimspace(substr(line, length(split("=", line)[0]) + 1, -1))
    if length(line) > 0 && !startswith(line, "#") && length(split("=", line)) > 1
  }
}

resource "kubernetes_deployment_v1" "app" {
  metadata {
    name      = var.app_name
    namespace = var.namespace
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = var.app_name
      }
    }
    template {
      metadata {
        labels = {
          app = var.app_name
        }
      }
      spec {
        image_pull_secrets {
          name = kubernetes_secret_v1.image_pull_secret.metadata[0].name
        }
        container {
          name  = var.app_name
          image = var.image

          port {
            container_port = var.targetport
          }

          readiness_probe {
            http_get {
              path = "/"
              port = var.targetport
            }
            initial_delay_seconds = 5 
            period_seconds        = 10 
            timeout_seconds       = 5
            failure_threshold     = 6
          }

          liveness_probe {
            http_get {
              path = "/"
              port = var.targetport
            }
            initial_delay_seconds = 5 
            period_seconds        = 10 
            timeout_seconds       = 5
            failure_threshold     = 3
          }

          dynamic "env" {
            for_each = local.parsed_env_vars
            content {
              name  = env.key
              value = env.value
            }
          }
        }
      }
    }
  }
}
