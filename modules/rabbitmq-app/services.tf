resource "kubernetes_service_v1" "cluster_service" {
  metadata {
    name      = "${var.app_name}-svc"
    namespace = var.namespace
  }
  spec {
    selector = {
      app = var.app_name
    }
    port {
      name        = "amqp5672"
      port        = 5672
      target_port = 5672
      protocol    = "TCP"
    }
    port {
      name        = "http15672admin"
      port        = 15672
      target_port = 15672
      protocol    = "TCP"
    }
    port {
      name        = "ampqp5671tls"
      port        = 5671
      target_port = 5671
      protocol    = "TCP"
    }
    type = "ClusterIP"
  }
}

resource "kubernetes_service_v1" "loadbalancer" {
  metadata {
    name      = "${var.app_name}-lb"
    namespace = var.namespace
    annotations = {
      "metallb.universe.tf/loadBalancerIPs" = var.virtual_ip
    }
  }
  spec {
    selector = {
      app = var.app_name
    }
    port {
      name        = "amqp"
      port        = 5672
      target_port = 5672
      protocol    = "TCP"
    }
    port {
      name        = "http"
      port        = 15672
      target_port = 15672
      protocol    = "TCP"
    }
    port {
      name        = "amqps"
      port        = 5671
      target_port = 5671
      protocol    = "TCP"
    }
    type             = "LoadBalancer"
  }

  wait_for_load_balancer = false
}
