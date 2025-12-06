#!/bin/bash

# Troubleshooting script for common deployment issues

echo "========================================="
echo "DevOps Stack Troubleshooting"
echo "========================================="
echo ""

# Function to check pod status
check_pods() {
    echo "Checking pod status in all namespaces..."
    kubectl get pods -A | grep -E "keycloak|minio|vault|trino|sample-app|ingress-nginx"
    echo ""
}

# Function to check failed pods
check_failed_pods() {
    echo "Checking for failed/pending pods..."
    kubectl get pods -A | grep -E "Error|CrashLoopBackOff|ImagePullBackOff|Pending" || echo "No failed pods found"
    echo ""
}

# Function to check PVCs
check_pvcs() {
    echo "Checking PersistentVolumeClaims..."
    kubectl get pvc -A
    echo ""
}

# Function to check Helm releases
check_helm() {
    echo "Checking Helm releases..."
    helm list -A
    echo ""
}

# Function to get recent events
check_events() {
    NAMESPACE=$1
    echo "Recent events in namespace: $NAMESPACE"
    kubectl get events -n $NAMESPACE --sort-by='.lastTimestamp' | tail -20
    echo ""
}

# Main menu
case "$1" in
    pods)
        check_pods
        ;;
    failed)
        check_failed_pods
        ;;
    pvc)
        check_pvcs
        ;;
    helm)
        check_helm
        ;;
    events)
        if [ -z "$2" ]; then
            echo "Usage: $0 events <namespace>"
            exit 1
        fi
        check_events $2
        ;;
    all)
        check_pods
        check_failed_pods
        check_pvcs
        check_helm
        ;;
    *)
        echo "Usage: $0 {pods|failed|pvc|helm|events <namespace>|all}"
        echo ""
        echo "Commands:"
        echo "  pods   - Show all DevOps stack pods"
        echo "  failed - Show failed/pending pods"
        echo "  pvc    - Show PersistentVolumeClaims"
        echo "  helm   - Show Helm releases"
        echo "  events - Show recent events in a namespace"
        echo "  all    - Run all checks"
        exit 1
        ;;
esac
