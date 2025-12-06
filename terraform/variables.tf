variable "kubeconfig_path" {
  description = "Path to kubeconfig file"
  type        = string
  default     = "~/.kube/config"
}

variable "domain" {
  description = "Base domain for all services (use nip.io for local development)"
  type        = string
  default     = "127.0.0.1.nip.io"
}

variable "enable_tls" {
  description = "Enable TLS/SSL with cert-manager"
  type        = bool
  default     = false
}

variable "keycloak_admin_username" {
  description = "Keycloak admin username"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "keycloak_admin_password" {
  description = "Keycloak admin password"
  type        = string
  default     = "admin123"
  sensitive   = true
}

variable "minio_root_user" {
  description = "MinIO root user"
  type        = string
  default     = "admin"
  sensitive   = true
}

variable "minio_root_password" {
  description = "MinIO root password"
  type        = string
  default     = "admin123"
  sensitive   = true
}

variable "storage_class" {
  description = "Storage class for persistent volumes"
  type        = string
  default     = "standard"
}

variable "ingress_class" {
  description = "Ingress class name"
  type        = string
  default     = "nginx"
}

# Namespace names
variable "namespace_ingress" {
  description = "Namespace for ingress-nginx"
  type        = string
  default     = "ingress-nginx"
}

variable "namespace_keycloak" {
  description = "Namespace for Keycloak"
  type        = string
  default     = "keycloak"
}

variable "namespace_minio" {
  description = "Namespace for MinIO"
  type        = string
  default     = "minio"
}

variable "namespace_vault" {
  description = "Namespace for Vault"
  type        = string
  default     = "vault"
}

variable "namespace_sample_app" {
  description = "Namespace for sample application"
  type        = string
  default     = "sample-app"
}
