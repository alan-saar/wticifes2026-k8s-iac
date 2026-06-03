variable "namespace" {
  description = "Namespace where the secret and sidecar will be deployed"
  type        = string
}

variable "deployment_name" {
  description = "Name of the deployment (used for naming the secret)"
  type        = string
}

variable "s3_url" {
  description = "Endpoint URL of the S3/MinIO server"
  type        = string
}

variable "s3_user" {
  description = "Access Key ID for S3/MinIO"
  type        = string
  sensitive   = true
}

variable "s3_pwd" {
  description = "Secret Access Key for S3/MinIO"
  type        = string
  sensitive   = true
}

variable "s3_bucket_name" {
  description = "Name of the bucket"
  type        = string
}
