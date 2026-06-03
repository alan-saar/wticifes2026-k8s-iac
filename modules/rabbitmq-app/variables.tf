variable "image" {
  type        = string
  description = "Docker image to deploy"
  default     = "rabbitmq:3-management"
}

variable "app_name" {
  type        = string
  description = "Application name"
}

variable "namespace" {
  type        = string
  description = "Namespace where resources will be deployed (must already exist)"
}

variable "virtual_ip" {
  type        = string
  description = "Virtual IP allocated for MetalLB LoadBalancer service"
}

variable "registry_server" {
  type        = string
  description = "Docker registry server"
  default     = ""
}

variable "registry_username" {
  type        = string
  description = "Docker registry username"
  default     = ""
}

variable "registry_password" {
  type        = string
  description = "Docker registry password"
  sensitive   = true
  default     = ""
}

variable "env_vars" {
  type        = string
  description = "Environment variables string block"
  default     = ""
}

variable "storage_s3" {
  type        = bool
  description = "Enable S3 storage volume mount sidecar"
  default     = true
}

variable "s3_url" {
  type        = string
  description = "S3 Endpoint URL"
  default     = ""
}

variable "s3_user" {
  type        = string
  description = "S3 Users / Access Key"
  default     = ""
}

variable "s3_pwd" {
  type        = string
  description = "S3 Password / Secret Key"
  sensitive   = true
  default     = ""
}

variable "s3_bucket_name" {
  type        = string
  description = "S3 Bucket Name"
  default     = ""
}

variable "storage_mount_path" {
  type        = string
  description = "Caminho no container para montar o volume do S3"
  default     = "/var/lib/rabbitmq/mnesia"
}

variable "ingresses_raw" {
  type        = string
  description = "Lista de hosts do ingress separados por quebra de linha"
  default     = ""
}

variable "ssl_cert_pem" {
  type        = string
  description = "Content of the SSL certificate in PEM format"
  default     = ""
}

variable "ssl_key_pem" {
  type        = string
  description = "Content of the SSL private key in PEM format"
  sensitive   = true
  default     = ""
}

