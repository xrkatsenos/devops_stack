# PostgreSQL StatefulSet for Keycloak (using official postgres image)
resource "kubernetes_stateful_set" "keycloak_postgresql" {
  metadata {
    name      = "keycloak-postgresql"
    namespace = kubernetes_namespace.keycloak.metadata[0].name
    labels = {
      app = "postgresql"
    }
  }

  spec {
    service_name = "keycloak-postgresql"
    replicas     = 1

    selector {
      match_labels = {
        app = "postgresql"
      }
    }

    template {
      metadata {
        labels = {
          app = "postgresql"
        }
      }

      spec {
        container {
          name  = "postgresql"
          image = "postgres:16-alpine"

          env {
            name  = "POSTGRES_DB"
            value = "keycloak"
          }

          env {
            name  = "POSTGRES_USER"
            value = "keycloak"
          }

          env {
            name  = "POSTGRES_PASSWORD"
            value = "keycloak123"
          }

          env {
            name  = "PGDATA"
            value = "/var/lib/postgresql/data/pgdata"
          }

          port {
            container_port = 5432
            name           = "postgresql"
          }

          volume_mount {
            name       = "data"
            mount_path = "/var/lib/postgresql/data"
          }

          resources {
            requests = {
              cpu    = "250m"
              memory = "256Mi"
            }
            limits = {
              cpu    = "1000m"
              memory = "1Gi"
            }
          }

          liveness_probe {
            exec {
              command = ["pg_isready", "-U", "keycloak"]
            }
            initial_delay_seconds = 30
            period_seconds        = 10
          }

          readiness_probe {
            exec {
              command = ["pg_isready", "-U", "keycloak"]
            }
            initial_delay_seconds = 5
            period_seconds        = 5
          }
        }
      }
    }

    volume_claim_template {
      metadata {
        name = "data"
      }

      spec {
        access_modes       = ["ReadWriteOnce"]
        storage_class_name = var.storage_class

        resources {
          requests = {
            storage = "8Gi"
          }
        }
      }
    }
  }

  depends_on = [kubernetes_namespace.keycloak]
}

# PostgreSQL Service
resource "kubernetes_service" "keycloak_postgresql" {
  metadata {
    name      = "keycloak-postgresql"
    namespace = kubernetes_namespace.keycloak.metadata[0].name
    labels = {
      app = "postgresql"
    }
  }

  spec {
    type = "ClusterIP"

    port {
      port        = 5432
      target_port = 5432
      protocol    = "TCP"
      name        = "postgresql"
    }

    selector = {
      app = "postgresql"
    }

    cluster_ip = "None" # Headless service for StatefulSet
  }

  depends_on = [kubernetes_stateful_set.keycloak_postgresql]
}

# Keycloak
resource "helm_release" "keycloak" {
  name       = "keycloak"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "keycloak"
  version    = "17.3.6"
  namespace  = kubernetes_namespace.keycloak.metadata[0].name

  depends_on = [kubernetes_service.keycloak_postgresql, helm_release.ingress_nginx]

  values = [
    file("${path.module}/../helm-values/keycloak-values.yaml")
  ]

  set {
    name  = "auth.adminUser"
    value = var.keycloak_admin_username
  }

  set {
    name  = "auth.adminPassword"
    value = var.keycloak_admin_password
  }

  set {
    name  = "postgresql.enabled"
    value = "false"
  }

  set {
    name  = "externalDatabase.host"
    value = "keycloak-postgresql.${kubernetes_namespace.keycloak.metadata[0].name}.svc.cluster.local"
  }

  set {
    name  = "externalDatabase.port"
    value = "5432"
  }

  set {
    name  = "externalDatabase.user"
    value = "keycloak"
  }

  set {
    name  = "externalDatabase.password"
    value = "keycloak123"
  }

  set {
    name  = "externalDatabase.database"
    value = "keycloak"
  }

  set {
    name  = "ingress.enabled"
    value = "true"
  }

  set {
    name  = "ingress.ingressClassName"
    value = var.ingress_class
  }

  set {
    name  = "ingress.hostname"
    value = "keycloak.${var.domain}"
  }

  set {
    name  = "proxy"
    value = "edge"
  }

  # Use bitnamilegacy registry for older images
  set {
    name  = "image.registry"
    value = "docker.io"
  }

  set {
    name  = "image.repository"
    value = "bitnamilegacy/keycloak"
  }
}
