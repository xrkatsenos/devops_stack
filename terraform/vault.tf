resource "helm_release" "vault" {
  name       = "vault"
  repository = "https://helm.releases.hashicorp.com"
  chart      = "vault"
  version    = "0.27.0"
  namespace  = kubernetes_namespace.vault.metadata[0].name

  depends_on = [helm_release.keycloak, helm_release.ingress_nginx]

  values = [
    file("${path.module}/../helm-values/vault-values.yaml")
  ]
}

# Ingress for Vault
resource "kubernetes_ingress_v1" "vault" {
  metadata {
    name      = "vault"
    namespace = kubernetes_namespace.vault.metadata[0].name
  }

  spec {
    ingress_class_name = var.ingress_class

    rule {
      host = "vault.${var.domain}"

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = "vault"
              port {
                number = 8200
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.vault]
}

# Kubernetes Job to configure Vault OIDC after initialization
resource "kubectl_manifest" "vault_oidc_config" {
  yaml_body = <<-YAML
    apiVersion: batch/v1
    kind: Job
    metadata:
      name: vault-oidc-config
      namespace: ${kubernetes_namespace.vault.metadata[0].name}
    spec:
      template:
        spec:
          serviceAccountName: vault
          restartPolicy: OnFailure
          containers:
          - name: vault-config
            image: hashicorp/vault:1.15.4
            command:
            - /bin/sh
            - -c
            - |
              # Wait for Vault to be ready
              sleep 30
              
              # Note: In dev mode, Vault is auto-unsealed and root token is 'root'
              # For production, you need proper unsealing and token management
              export VAULT_ADDR=http://vault:8200
              export VAULT_TOKEN=root
              
              # Enable OIDC auth method
              vault auth enable oidc || true
              
              # Configure OIDC
              vault write auth/oidc/config \
                oidc_discovery_url="http://keycloak.${var.domain}/realms/master" \
                oidc_client_id="vault" \
                oidc_client_secret="vault-client-secret" \
                default_role="default"
              
              # Create a default role
              vault write auth/oidc/role/default \
                bound_audiences="vault" \
                allowed_redirect_uris="http://vault.${var.domain}/ui/vault/auth/oidc/oidc/callback" \
                allowed_redirect_uris="http://vault.${var.domain}/oidc/callback" \
                user_claim="sub" \
                policies="default"
              
              echo "Vault OIDC configuration completed"
  YAML

  depends_on = [helm_release.vault, helm_release.keycloak]
}
