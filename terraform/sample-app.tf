resource "helm_release" "sample_app" {
  name       = "sample-app"
  chart      = "${path.module}/../sample-app/helm/sample-app"
  namespace  = kubernetes_namespace.sample_app.metadata[0].name

  depends_on = [helm_release.keycloak, helm_release.ingress_nginx]

  set {
    name  = "image.repository"
    value = "sample-app"
  }

  set {
    name  = "image.tag"
    value = "latest"
  }

  set {
    name  = "ingress.hosts[0].host"
    value = "app.${var.domain}"
  }

  set {
    name  = "ingress.hosts[0].paths[0].path"
    value = "/"
  }

  set {
    name  = "ingress.hosts[0].paths[0].pathType"
    value = "Prefix"
  }

  set {
    name  = "ingress.className"
    value = var.ingress_class
  }

  set {
    name  = "oidc.clientId"
    value = "sample-app"
  }

  set {
    name  = "oidc.clientSecret"
    value = "sample-app-client-secret"
  }

  set {
    name  = "oidc.discoveryUrl"
    value = "http://keycloak.${kubernetes_namespace.keycloak.metadata[0].name}.svc.cluster.local/realms/master/.well-known/openid-configuration"
  }

  set {
    name  = "oidc.authUrl"
    value = "http://keycloak.${var.domain}/realms/master/protocol/openid-connect/auth"
  }

  set {
    name  = "oidc.tokenUrl"
    value = "http://keycloak.${var.domain}/realms/master/protocol/openid-connect/token"
  }
}
