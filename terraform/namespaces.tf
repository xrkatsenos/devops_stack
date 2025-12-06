resource "kubernetes_namespace" "ingress_nginx" {
  metadata {
    name   = var.namespace_ingress
    labels = local.common_labels
  }
}

resource "kubernetes_namespace" "keycloak" {
  metadata {
    name   = var.namespace_keycloak
    labels = local.common_labels
  }
}

resource "kubernetes_namespace" "minio" {
  metadata {
    name   = var.namespace_minio
    labels = local.common_labels
  }
}

resource "kubernetes_namespace" "vault" {
  metadata {
    name   = var.namespace_vault
    labels = local.common_labels
  }
}

resource "kubernetes_namespace" "sample_app" {
  metadata {
    name   = var.namespace_sample_app
    labels = local.common_labels
  }
}
