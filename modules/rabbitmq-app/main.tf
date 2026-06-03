# ==============================================================================
# MÓDULO: rabbitmq-app
# ==============================================================================
# Este módulo gerencia a implantação de uma instância do RabbitMQ no Kubernetes.
#
# Recursos provisionados:
# - Deployment com container principal (RabbitMQ) e sidecar opcional (Rclone/MinIO).
# - Service (ClusterIP consolidado e LoadBalancer opcional para IP virtual).
# - Ingress opcional com higienização de hosts.
# - Secret do GitLab Registry e Secret opcional para certificados TLS (AMQPS).
#
# Funcionalidades Principais:
# - Criptografia em Trânsito (AMQPS na porta 5671) com injeção automática de TLS.
# - Persistência robusta de filas/bancos (Mnesia) em buckets S3.
# - Desmontagem automática e limpa do volume FUSE (fusermount3) ao encerrar Pods.
# ==============================================================================

locals {
  env_lines = [for line in split("\n", replace(var.env_vars, "\r", "")) : trimspace(line)]
  user_env_vars = {
    for line in local.env_lines :
    trimspace(split("=", line)[0]) => trimspace(substr(line, length(split("=", line)[0]) + 1, -1))
    if length(line) > 0 && !startswith(line, "#") && length(split("=", line)) > 1
  }
  
  ssl_enabled = var.ssl_cert_pem != "" && var.ssl_key_pem != ""

  default_env_vars = {
    RABBITMQ_NODENAME = "rabbit@localhost"
  }

  parsed_env_vars = merge(local.default_env_vars, local.user_env_vars)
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
            name           = "amqp"
            container_port = 5672
          }
          port {
            name           = "http"
            container_port = 15672
          }
          port {
            name           = "amqps"
            container_port = 5671
          }

          readiness_probe {
            exec {
              command = ["rabbitmq-diagnostics", "-q", "ping"]
            }
            initial_delay_seconds = 10
            period_seconds        = 10
            timeout_seconds       = 5
            failure_threshold     = 6
          }

          liveness_probe {
            exec {
              command = ["rabbitmq-diagnostics", "-q", "ping"]
            }
            initial_delay_seconds = 20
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

          dynamic "volume_mount" {
            for_each = var.storage_s3 ? [1] : []
            content {
              name              = module.minio_sidecar[0].volume_name
              mount_path        = var.storage_mount_path
              mount_propagation = "HostToContainer"
            }
          }

          dynamic "volume_mount" {
            for_each = local.ssl_enabled ? [1] : []
            content {
              name       = "ssl-certs"
              mount_path = "/etc/rabbitmq/certs"
              read_only  = true
            }
          }

          dynamic "volume_mount" {
            for_each = local.ssl_enabled ? [1] : []
            content {
              name       = "ssl-certs"
              mount_path = "/etc/rabbitmq/rabbitmq.conf"
              sub_path   = "rabbitmq.conf"
              read_only  = true
            }
          }
        }

        dynamic "container" {
          for_each = var.storage_s3 ? [1] : []
          content {
            name  = module.minio_sidecar[0].sidecar_name
            image = module.minio_sidecar[0].sidecar_image
            args  = module.minio_sidecar[0].sidecar_args

            security_context {
              privileged = true
            }

            env_from {
              secret_ref {
                name = module.minio_sidecar[0].secret_name
              }
            }

            volume_mount {
              name              = module.minio_sidecar[0].volume_name
              mount_path        = module.minio_sidecar[0].sidecar_mount_path
              mount_propagation = "Bidirectional"
            }

            lifecycle {
              pre_stop {
                exec {
                  command = ["/bin/sh", "-c", "fusermount3 -uz ${module.minio_sidecar[0].sidecar_mount_path}"]
                }
              }
            }
          }
        }

        dynamic "volume" {
          for_each = var.storage_s3 ? [1] : []
          content {
            name = module.minio_sidecar[0].volume_name
            empty_dir {}
          }
        }

        dynamic "volume" {
          for_each = local.ssl_enabled ? [1] : []
          content {
            name = "ssl-certs"
            secret {
              secret_name = kubernetes_secret_v1.ssl_certs[0].metadata[0].name
            }
          }
        }
      }
    }
  }
}

module "minio_sidecar" {
  source  = "git.ufes.br/devops/minio-sidecar/local"
  version = ">= 1.0.0"
  count   = var.storage_s3 ? 1 : 0

  namespace       = var.namespace
  deployment_name = var.app_name
  s3_url          = var.s3_url
  s3_user         = var.s3_user
  s3_pwd          = var.s3_pwd
  s3_bucket_name  = "${var.s3_bucket_name}/mnesia"
}
