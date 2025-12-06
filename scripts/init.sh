#!/bin/bash

set -e

echo "========================================="
echo "DevOps Stack Initialization"
echo "========================================="
echo ""

# Check prerequisites
echo "Checking prerequisites..."

# Check kubectl
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl not found. Please install kubectl."
    exit 1
fi
echo "✅ kubectl found"

# Check terraform
if ! command -v terraform &> /dev/null; then
    echo "❌ terraform not found. Please install terraform."
    exit 1
fi
echo "✅ terraform found"

# Check helm
if ! command -v helm &> /dev/null; then
    echo "❌ helm not found. Please install helm."
    exit 1
fi
echo "✅ helm found"

# Check Kubernetes connectivity
echo ""
echo "Checking Kubernetes connectivity..."
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ Cannot connect to Kubernetes cluster."
    echo "Please ensure your kubeconfig is properly configured."
    exit 1
fi
echo "✅ Connected to Kubernetes cluster"

# Display cluster info
echo ""
echo "Cluster Information:"
kubectl cluster-info | head -n 1

echo ""
echo "========================================="
echo "Prerequisites check complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Review terraform/variables.tf and customize as needed"
echo "2. cd terraform"
echo "3. terraform init"
echo "4. terraform plan"
echo "5. terraform apply"
echo ""
echo "For local development with minikube/kind:"
echo "- Update helm-values/ingress-nginx-values.yaml to use NodePort"
echo "- Use nip.io domain (default: 127.0.0.1.nip.io)"
echo ""
