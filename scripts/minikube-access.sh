#!/bin/bash

# Minikube Access Configuration Script

echo "========================================="
echo "Minikube DevOps Stack Access Setup"
echo "========================================="
echo ""

# Get Minikube IP
MINIKUBE_IP=$(minikube ip 2>/dev/null)

if [ -z "$MINIKUBE_IP" ]; then
    echo "❌ Error: Could not get Minikube IP. Is Minikube running?"
    exit 1
fi

echo "✅ Minikube IP: $MINIKUBE_IP"
echo ""

# Get NodePort
NODEPORT=$(kubectl get svc -n ingress-nginx ingress-nginx-controller -o jsonpath='{.spec.ports[?(@.name=="http")].nodePort}')

if [ -z "$NODEPORT" ]; then
    echo "❌ Error: Could not get ingress NodePort"
    exit 1
fi

echo "✅ Ingress HTTP NodePort: $NODEPORT"
echo ""

echo "========================================="
echo "Access Methods"
echo "========================================="
echo ""

echo "OPTION 1: Using nip.io domains (Recommended)"
echo "---------------------------------------------"
echo "Access services using these URLs:"
echo ""
echo "  Keycloak:      http://keycloak.${MINIKUBE_IP}.nip.io:${NODEPORT}"
echo "  MinIO Console: http://minio-console.${MINIKUBE_IP}.nip.io:${NODEPORT}"
echo "  MinIO API:     http://minio-api.${MINIKUBE_IP}.nip.io:${NODEPORT}"
echo "  Vault:         http://vault.${MINIKUBE_IP}.nip.io:${NODEPORT}"
echo "  Sample App:    http://app.${MINIKUBE_IP}.nip.io:${NODEPORT}"
echo ""
echo "Note: You need to include the NodePort (${NODEPORT}) in the URL"
echo ""

echo "OPTION 2: Using /etc/hosts (Alternative)"
echo "---------------------------------------------"
echo "Add these lines to your /etc/hosts file:"
echo ""
echo "${MINIKUBE_IP} keycloak.local"
echo "${MINIKUBE_IP} minio-console.local"
echo "${MINIKUBE_IP} minio-api.local"
echo "${MINIKUBE_IP} vault.local"
echo "${MINIKUBE_IP} app.local"
echo ""
echo "Then access services at:"
echo ""
echo "  Keycloak:      http://keycloak.local:${NODEPORT}"
echo "  MinIO Console: http://minio-console.local:${NODEPORT}"
echo "  MinIO API:     http://minio-api.local:${NODEPORT}"
echo "  Vault:         http://vault.local:${NODEPORT}"
echo "  Sample App:    http://app.local:${NODEPORT}"
echo ""

echo "OPTION 3: Port Forwarding (Easiest for testing)"
echo "---------------------------------------------"
echo "Run this command to forward port 80 to localhost:"
echo ""
echo "  kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8080:80"
echo ""
echo "Then add to /etc/hosts:"
echo "  127.0.0.1 keycloak.local minio-console.local minio-api.local vault.local app.local"
echo ""
echo "Access services at:"
echo "  http://keycloak.local:8080"
echo "  http://minio-console.local:8080"
echo "  etc..."
echo ""

echo "========================================="
echo "Quick Test"
echo "========================================="
echo ""
echo "Testing Keycloak access..."
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://keycloak.${MINIKUBE_IP}.nip.io:${NODEPORT} --max-time 5)

if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "302" ] || [ "$HTTP_CODE" = "301" ]; then
    echo "✅ Keycloak is accessible!"
else
    echo "⚠️  Could not reach Keycloak (HTTP $HTTP_CODE)"
    echo "   This might be normal if Keycloak is still starting up"
fi

echo ""
echo "========================================="
