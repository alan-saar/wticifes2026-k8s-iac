resource "kubernetes_service_v1" "app" {
  metadata {
    name      = var.app_name
    namespace = var.namespace
  }
  spec {
    selector = {
      app = var.app_name
    }
    port {
      port        = 80
      target_port = var.targetport
    }
    type = "ClusterIP"
  }
}

