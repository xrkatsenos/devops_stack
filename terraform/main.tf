locals {
  common_labels = {
    managed_by = "terraform"
    project    = "devops-stack"
  }

  keycloak_realm        = "master"
  keycloak_issuer_url   = "http://keycloak.${var.domain}/realms/${local.keycloak_realm}"
  keycloak_auth_url     = "http://keycloak.${var.domain}/realms/${local.keycloak_realm}/protocol/openid-connect/auth"
  keycloak_token_url    = "http://keycloak.${var.domain}/realms/${local.keycloak_realm}/protocol/openid-connect/token"
  keycloak_userinfo_url = "http://keycloak.${var.domain}/realms/${local.keycloak_realm}/protocol/openid-connect/userinfo"
  keycloak_jwks_url     = "http://keycloak.${var.domain}/realms/${local.keycloak_realm}/protocol/openid-connect/certs"
}
