resource "helm_release" "minio" {
  name       = "minio"
  repository = "https://charts.min.io/"
  chart      = "minio"
  version    = "5.0.14"
  namespace  = kubernetes_namespace.minio.metadata[0].name

  depends_on = [helm_release.keycloak, helm_release.ingress_nginx]

  values = [
    file("${path.module}/../helm-values/minio-values.yaml")
  ]

  set {
    name  = "rootUser"
    value = var.minio_root_user
  }

  set {
    name  = "rootPassword"
    value = var.minio_root_password
  }

  set {
    name  = "persistence.storageClass"
    value = var.storage_class
  }

  set {
    name  = "persistence.size"
    value = "10Gi"
  }

  # OIDC Configuration for Keycloak
  set {
    name  = "environment.MINIO_IDENTITY_OPENID_CONFIG_URL"
    value = "${local.keycloak_issuer_url}/.well-known/openid-configuration"
  }

  set {
    name  = "environment.MINIO_IDENTITY_OPENID_CLIENT_ID"
    value = "minio"
  }

  set {
    name  = "environment.MINIO_IDENTITY_OPENID_CLIENT_SECRET"
    value = "minio-client-secret"
  }

  set {
    name  = "environment.MINIO_IDENTITY_OPENID_CLAIM_NAME"
    value = "policy"
  }

  set {
    name  = "environment.MINIO_IDENTITY_OPENID_SCOPES"
    value = "openid profile email"
  }

  set {
    name  = "environment.MINIO_IDENTITY_OPENID_REDIRECT_URI"
    value = "http://minio-console.${var.domain}/oauth_callback"
  }
}

# Ingress for MinIO Console
resource "kubernetes_ingress_v1" "minio_console" {
  metadata {
    name      = "minio-console"
    namespace = kubernetes_namespace.minio.metadata[0].name
    annotations = {
      "nginx.ingress.kubernetes.io/proxy-body-size" = "0"
    }
  }

  spec {
    ingress_class_name = var.ingress_class

    rule {
      host = "minio-console.${var.domain}"

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = "minio-console"
              port {
                number = 9001
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.minio]
}

# Ingress for MinIO API
resource "kubernetes_ingress_v1" "minio_api" {
  metadata {
    name      = "minio-api"
    namespace = kubernetes_namespace.minio.metadata[0].name
    annotations = {
      "nginx.ingress.kubernetes.io/proxy-body-size" = "0"
    }
  }

  spec {
    ingress_class_name = var.ingress_class

    rule {
      host = "minio-api.${var.domain}"

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = "minio"
              port {
                number = 9000
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.minio]
}
