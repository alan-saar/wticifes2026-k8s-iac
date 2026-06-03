# Secrets and sensitive data resources

resource "kubernetes_secret_v1" "image_pull_secret" {
  metadata {
    name      = "${var.app_name}-gitlab-deploy-token"
    namespace = var.namespace
  }

  type = "kubernetes.io/dockerconfigjson"

  data = {
    ".dockerconfigjson" = jsonencode({
      auths = {
        "${var.registry_server}" = {
          auth = base64encode("${var.registry_username}:${var.registry_password}")
        }
      }
    })
  }
}

resource "kubernetes_secret_v1" "ssl_certs" {
  count = var.ssl_cert_pem != "" && var.ssl_key_pem != "" ? 1 : 0

  metadata {
    name      = "${var.app_name}-ssl-certs"
    namespace = var.namespace
  }

  type = "Opaque"

  data = {
    "tls.crt"       = var.ssl_cert_pem
    "tls.key"       = var.ssl_key_pem
    "rabbitmq.conf" = <<EOF
listeners.tcp.default = 5672
listeners.ssl.default = 5671
ssl_options.certfile = /etc/rabbitmq/certs/tls.crt
ssl_options.keyfile = /etc/rabbitmq/certs/tls.key
ssl_options.verify = verify_none
ssl_options.fail_if_no_peer_cert = false
EOF
  }
}
