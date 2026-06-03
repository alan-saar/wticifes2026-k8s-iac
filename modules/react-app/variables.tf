variable "image" {
  type        = string
  description = "Docker image to deploy"
}

variable "namespace" {
  type        = string
  description = "Kubernetes namespace for deployment"
}


variable "environment" {
  type        = string
  description = "Deployment branch environment (main or dev)"
}

variable "ingresses_raw" {
  type        = string
  description = "List of ingresses separated by newline"
  default     = ""
}

variable "registry_server" {
  type        = string
  description = "Docker registry server"
}

variable "registry_username" {
  type        = string
  description = "Docker registry username"
}

variable "registry_password" {
  type        = string
  description = "Docker registry password"
  sensitive   = true
}
variable "env_vars" {
  type        = string
  description = "Environment variables string block"
  default     = ""
}

variable "app_name" {
  type        = string
  description = "Application name"
}

variable "targetport" {
  type        = number
  description = "Container port targeted by the Kubernetes Service"
  default     = 3000
}

variable "ingress_big_cookies" {
  type        = bool
  description = "Enable larger ingress buffers for big cookies"
  default     = false
}
