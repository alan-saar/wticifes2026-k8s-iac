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
