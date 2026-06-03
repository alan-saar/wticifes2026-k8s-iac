locals {
  # remove https:// ou http:// do ingress (o ingress expera só o nome do dominio)
  ingresses = [for s in split("\n", var.ingresses_raw) : trimspace(replace(replace(s, "https://", ""), "http://", "")) if trimspace(s) != ""]
}

resource "kubernetes_ingress_v1" "app" {
  count = length(local.ingresses) > 0 ? 1 : 0
  metadata {
    name      = var.app_name
    namespace = var.namespace
    annotations = var.ingress_big_cookies ? {
      "nginx.ingress.kubernetes.io/proxy-buffer-size"           = "16k"
      "nginx.ingress.kubernetes.io/proxy-buffers-number"        = "8"
      "nginx.ingress.kubernetes.io/large-client-header-buffers" = "4 16k"
    } : null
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
                name = kubernetes_service_v1.app.metadata[0].name
                port {
                  number = 80
                }
              }
            }
          }
        }
      }
    }
  }
}
