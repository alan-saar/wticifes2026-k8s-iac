resource "kubernetes_secret_v1" "rclone_config" {
  metadata {
    name      = "${var.deployment_name}-s3-config"
    namespace = var.namespace
  }

  data = {
    RCLONE_CONFIG_MINIO_TYPE              = "s3"
    RCLONE_CONFIG_MINIO_PROVIDER          = "Minio"
    RCLONE_CONFIG_MINIO_ENV_AUTH          = "false"
    RCLONE_CONFIG_MINIO_ACCESS_KEY_ID     = var.s3_user
    RCLONE_CONFIG_MINIO_SECRET_ACCESS_KEY = var.s3_pwd
    RCLONE_CONFIG_MINIO_ENDPOINT          = var.s3_url
  }
}
