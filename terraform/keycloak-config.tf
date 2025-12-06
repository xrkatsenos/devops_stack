# Kubernetes Job to configure Keycloak clients
resource "kubectl_manifest" "keycloak_client_config" {
  yaml_body = <<-YAML
    apiVersion: batch/v1
    kind: Job
    metadata:
      name: keycloak-client-config
      namespace: ${kubernetes_namespace.keycloak.metadata[0].name}
    spec:
      ttlSecondsAfterFinished: 300
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: keycloak-config
            image: curlimages/curl:8.4.0
            command:
            - /bin/sh
            - -c
            - |
              set -e
              
              # Wait for Keycloak to be ready
              echo "Waiting for Keycloak to be ready..."
              until curl -sf http://keycloak:80/health/ready; do
                echo "Keycloak not ready yet, waiting..."
                sleep 5
              done
              
              echo "Keycloak is ready!"
              
              # Get admin access token
              echo "Getting admin access token..."
              TOKEN=$(curl -sf -X POST \
                "http://keycloak:80/realms/master/protocol/openid-connect/token" \
                -H "Content-Type: application/x-www-form-urlencoded" \
                -d "username=${var.keycloak_admin_username}" \
                -d "password=${var.keycloak_admin_password}" \
                -d "grant_type=password" \
                -d "client_id=admin-cli" | grep -o '"access_token":"[^"]*' | cut -d'"' -f4)
              
              if [ -z "$TOKEN" ]; then
                echo "Failed to get access token"
                exit 1
              fi
              
              echo "Access token obtained successfully"
              
              # Function to create or update client
              create_client() {
                CLIENT_ID=$1
                CLIENT_SECRET=$2
                REDIRECT_URIS=$3
                
                echo "Configuring client: $CLIENT_ID"
                
                # Check if client exists
                EXISTING_CLIENT=$(curl -sf -X GET \
                  "http://keycloak:80/admin/realms/master/clients?clientId=$CLIENT_ID" \
                  -H "Authorization: Bearer $TOKEN" \
                  -H "Content-Type: application/json")
                
                if echo "$EXISTING_CLIENT" | grep -q "\"clientId\":\"$CLIENT_ID\""; then
                  echo "Client $CLIENT_ID already exists, skipping creation"
                else
                  # Create client
                  curl -sf -X POST \
                    "http://keycloak:80/admin/realms/master/clients" \
                    -H "Authorization: Bearer $TOKEN" \
                    -H "Content-Type: application/json" \
                    -d "{
                      \"clientId\": \"$CLIENT_ID\",
                      \"secret\": \"$CLIENT_SECRET\",
                      \"enabled\": true,
                      \"clientAuthenticatorType\": \"client-secret\",
                      \"redirectUris\": $REDIRECT_URIS,
                      \"webOrigins\": [\"*\"],
                      \"protocol\": \"openid-connect\",
                      \"publicClient\": false,
                      \"standardFlowEnabled\": true,
                      \"directAccessGrantsEnabled\": true,
                      \"serviceAccountsEnabled\": true,
                      \"attributes\": {
                        \"access.token.lifespan\": \"3600\"
                      }
                    }"
                  
                  echo "Client $CLIENT_ID created successfully"
                fi
              }
              
              # Create MinIO client
              create_client "minio" "minio-client-secret" \
                '["http://minio-console.${var.domain}/*", "http://minio-console.${var.domain}/oauth_callback"]'
              
              # Create Vault client
              create_client "vault" "vault-client-secret" \
                '["http://vault.${var.domain}/*", "http://vault.${var.domain}/ui/vault/auth/oidc/oidc/callback", "http://vault.${var.domain}/oidc/callback"]'
              
              # Create Sample App client
              create_client "sample-app" "sample-app-client-secret" \
                '["http://app.${var.domain}/*", "http://app.${var.domain}/auth/callback"]'
              
              echo "All Keycloak clients configured successfully!"
  YAML

  depends_on = [helm_release.keycloak]
}
