output "keycloak_url" {
  description = "Keycloak admin console URL"
  value       = "http://keycloak.${var.domain}"
}

output "keycloak_admin_username" {
  description = "Keycloak admin username"
  value       = var.keycloak_admin_username
  sensitive   = true
}

output "keycloak_admin_password" {
  description = "Keycloak admin password"
  value       = var.keycloak_admin_password
  sensitive   = true
}

output "minio_console_url" {
  description = "MinIO console URL"
  value       = "http://minio-console.${var.domain}"
}

output "minio_api_url" {
  description = "MinIO API URL"
  value       = "http://minio-api.${var.domain}"
}

output "vault_url" {
  description = "Vault UI URL"
  value       = "http://vault.${var.domain}"
}

output "sample_app_url" {
  description = "Sample application URL"
  value       = "http://app.${var.domain}"
}

output "access_instructions" {
  sensitive = true
  description = "Instructions for accessing the services"
  value       = <<-EOT
    
    ========================================
    DevOps Stack Deployment Complete!
    ========================================
    
    Service URLs:
    - Keycloak:      http://keycloak.${var.domain}
    - MinIO Console: http://minio-console.${var.domain}
    - MinIO API:     http://minio-api.${var.domain}
    - Vault:         http://vault.${var.domain}
    - Sample App:    http://app.${var.domain}
    
    Credentials:
    - Keycloak Admin: ${var.keycloak_admin_username} / ${var.keycloak_admin_password}
    - MinIO Root:     ${var.minio_root_user} / ${var.minio_root_password}
    
    Note: If using nip.io, make sure to access via the ingress controller's external IP.
    Run: kubectl get svc -n ${var.namespace_ingress} ingress-nginx-controller
    
    For SSO testing:
    1. Login to Keycloak and create test users in the 'master' realm
    2. Access any service (MinIO, Vault, Sample App)
    3. You should be redirected to Keycloak for authentication
    
    ========================================
  EOT
}
