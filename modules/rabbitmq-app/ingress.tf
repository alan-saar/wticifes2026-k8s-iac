locals {
  # Remove https:// ou http:// do ingress (o ingress espera só o nome do dominio)
  ingresses = [for s in split("\n", var.ingresses_raw) : trimspace(replace(replace(s, "https://", ""), "http://", "")) if trimspace(s) != ""]
}

resource "kubernetes_ingress_v1" "app" {
  count = length(local.ingresses) > 0 ? 1 : 0
  metadata {
    name      = "${var.app_name}-ingress"
    namespace = var.namespace
  }
  spec {
    dynamic "rule" {
      for_each = local.ingresses
      content {
        host = rule.value
        http {
          path {
            path      = "/"
            path_type = "Prefix"
            backend {
              service {
                name = kubernetes_service_v1.cluster_service.metadata[0].name
                port {
                  number = 15672
                }
              }
            }
          }
        }
      }
    }
  }
}
