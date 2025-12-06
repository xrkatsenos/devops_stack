# DevOps Stack with Terraform & Helm

A complete infrastructure-as-code project that deploys a production-ready Kubernetes stack with Single Sign-On (SSO) integration via Keycloak.

## 🏗️ Architecture

This project deploys the following components to a Kubernetes cluster:

- **Ingress NGINX** - Ingress controller for routing external traffic
- **Keycloak** - Identity and access management with SSO
- **MinIO** - S3-compatible object storage
- **HashiCorp Vault** - Secrets management
- **Trino** - Distributed SQL query engine
- **Sample Python App** - FastAPI application demonstrating SSO integration

All services are configured with **Single Sign-On** via Keycloak OIDC clients, providing seamless authentication across the entire stack.

```mermaid
graph TB
    User[User] --> Ingress[Ingress NGINX]
    Ingress --> Keycloak[Keycloak<br/>Identity Provider]
    Ingress --> MinIO[MinIO Console]
    Ingress --> Vault[Vault UI]
    Ingress --> Trino[Trino UI]
    Ingress --> App[Sample App]
    
    MinIO -.OIDC.-> Keycloak
    Vault -.OIDC.-> Keycloak
    Trino -.OAuth2.-> Keycloak
    App -.OIDC.-> Keycloak
    
    Keycloak --> PostgreSQL[(PostgreSQL)]
    
    style Keycloak fill:#f9f,stroke:#333,stroke-width:4px
    style Ingress fill:#bbf,stroke:#333,stroke-width:2px
```

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **kubectl** (v1.24+) - [Install Guide](https://kubernetes.io/docs/tasks/tools/)
- **Terraform** (v1.0+) - [Install Guide](https://learn.hashicorp.com/tutorials/terraform/install-cli)
- **Helm** (v3.0+) - [Install Guide](https://helm.sh/docs/intro/install/)
- **Kubernetes Cluster** - One of:
  - Minikube
  - Kind
  - K3s
  - EKS, GKE, AKS (cloud providers)

### Verify Prerequisites

Run the initialization script to check your environment:

```bash
chmod +x scripts/init.sh
./scripts/init.sh
```

## 🚀 Quick Start

### 1. Clone and Navigate

```bash
cd /path/to/devops_stack
```

### 2. Configure Variables (Optional)

Edit `terraform/variables.tf` to customize:

- Domain name (default: `127.0.0.1.nip.io` for local development)
- Admin credentials
- Storage class
- Namespace names

Or create a `terraform.tfvars` file:

```hcl
domain = "example.com"
keycloak_admin_password = "your-secure-password"
minio_root_password = "your-secure-password"
```

### 3. Deploy the Stack

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

The deployment will take approximately 5-10 minutes.

### 4. Get Access Information

After deployment completes, Terraform will output all service URLs and credentials:

```bash
terraform output access_instructions
```

## 🔐 Accessing Services

### Service URLs

With the default domain (`127.0.0.1.nip.io`), services are accessible at:

| Service | URL | Purpose |
|---------|-----|---------|
| Keycloak | `http://keycloak.127.0.0.1.nip.io` | Identity management |
| MinIO Console | `http://minio-console.127.0.0.1.nip.io` | Object storage UI |
| MinIO API | `http://minio-api.127.0.0.1.nip.io` | S3-compatible API |
| Vault | `http://vault.127.0.0.1.nip.io` | Secrets management |
| Trino | `http://trino.127.0.0.1.nip.io` | SQL query engine |
| Sample App | `http://app.127.0.0.1.nip.io` | Demo application |

> **Note**: For local clusters (minikube/kind), you may need to use port-forwarding or configure your `/etc/hosts` file to point these domains to your ingress controller's IP.

### Default Credentials

**Keycloak Admin:**
- Username: `admin`
- Password: `admin123` (change in production!)

**MinIO Root:**
- Username: `admin`
- Password: `admin123` (change in production!)

**Vault (Dev Mode):**
- Root Token: `root`

## 🔑 SSO Configuration

### How SSO Works

1. User accesses any service (e.g., MinIO Console)
2. Service redirects to Keycloak for authentication
3. User logs in once with Keycloak credentials
4. Keycloak issues tokens and redirects back to the service
5. User can now access all other services without re-authenticating

### Creating Test Users

1. Access Keycloak Admin Console: `http://keycloak.127.0.0.1.nip.io`
2. Login with admin credentials
3. Navigate to **Users** → **Add User**
4. Fill in user details and click **Create**
5. Go to **Credentials** tab → Set password → Disable "Temporary"
6. Use this user to test SSO across all services

### OIDC Clients

The following OIDC clients are automatically configured:

| Client ID | Service | Redirect URIs |
|-----------|---------|---------------|
| `minio` | MinIO | `/oauth_callback` |
| `trino` | Trino | `/oauth2/callback` |
| `vault` | Vault | `/ui/vault/auth/oidc/oidc/callback` |
| `sample-app` | Sample App | `/auth/callback` |

All clients use the client secret pattern: `{client-id}-client-secret`

## 🛠️ Local Development

### Using Minikube

```bash
# Start minikube
minikube start --cpus=4 --memory=8192

# Get ingress IP
minikube ip

# Update /etc/hosts (replace <MINIKUBE_IP> with actual IP)
echo "<MINIKUBE_IP> keycloak.127.0.0.1.nip.io" | sudo tee -a /etc/hosts
echo "<MINIKUBE_IP> minio-console.127.0.0.1.nip.io" | sudo tee -a /etc/hosts
# ... add other services
```

### Using Kind

```bash
# Create cluster with ingress support
cat <<EOF | kind create cluster --config=-
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
  kubeadmConfigPatches:
  - |
    kind: InitConfiguration
    nodeRegistration:
      kubeletExtraArgs:
        node-labels: "ingress-ready=true"
  extraPortMappings:
  - containerPort: 80
    hostPort: 80
    protocol: TCP
  - containerPort: 443
    hostPort: 443
    protocol: TCP
EOF
```

## 🐳 Building the Sample App

To build and use your own sample app image:

```bash
cd sample-app

# Build the image
docker build -t sample-app:latest .

# For minikube, load into minikube's Docker daemon
minikube image load sample-app:latest

# For kind, load into kind
kind load docker-image sample-app:latest

# For cloud registries, tag and push
docker tag sample-app:latest your-registry/sample-app:latest
docker push your-registry/sample-app:latest
```

Then update `terraform/sample-app.tf` with your image repository.

## 📊 Monitoring & Troubleshooting

### Check Pod Status

```bash
kubectl get pods --all-namespaces
```

### View Logs

```bash
# Keycloak logs
kubectl logs -n keycloak -l app.kubernetes.io/name=keycloak

# MinIO logs
kubectl logs -n minio -l app=minio

# Sample app logs
kubectl logs -n sample-app -l app.kubernetes.io/name=sample-app
```

### Common Issues

**Issue: Pods stuck in Pending**
- Check storage class availability: `kubectl get sc`
- Ensure cluster has sufficient resources

**Issue: Cannot access services via domain**
- Verify ingress controller is running: `kubectl get pods -n ingress-nginx`
- Check ingress resources: `kubectl get ingress -A`
- For local development, ensure `/etc/hosts` is configured or use port-forwarding

**Issue: SSO not working**
- Verify Keycloak is accessible from within the cluster
- Check Keycloak client configuration job completed: `kubectl get jobs -n keycloak`
- Review service logs for OIDC errors

**Issue: Keycloak client configuration failed**
- Check job logs: `kubectl logs -n keycloak job/keycloak-client-config`
- Ensure Keycloak is fully started before the job runs
- Manually verify clients in Keycloak Admin Console

## 🔄 Updating the Stack

To update configurations:

```bash
cd terraform

# Make changes to .tf files or helm-values/*.yaml

# Preview changes
terraform plan

# Apply changes
terraform apply
```

## 🗑️ Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

> **Warning**: This will delete all data, including databases and object storage!

## 📁 Project Structure

```
devops_stack/
├── terraform/              # Terraform configurations
│   ├── main.tf            # Main configuration
│   ├── variables.tf       # Input variables
│   ├── outputs.tf         # Output values
│   ├── providers.tf       # Provider configs
│   ├── versions.tf        # Version constraints
│   ├── namespaces.tf      # Namespace definitions
│   ├── ingress-nginx.tf   # Ingress controller
│   ├── keycloak.tf        # Keycloak deployment
│   ├── keycloak-config.tf # Keycloak client setup
│   ├── minio.tf           # MinIO deployment
│   ├── vault.tf           # Vault deployment
│   ├── trino.tf           # Trino deployment
│   └── sample-app.tf      # Sample app deployment
├── helm-values/           # Helm chart values
│   ├── ingress-nginx-values.yaml
│   ├── keycloak-values.yaml
│   ├── minio-values.yaml
│   ├── vault-values.yaml
│   └── trino-values.yaml
├── sample-app/            # Sample Python application
│   ├── app/
│   │   ├── main.py
│   │   └── requirements.txt
│   ├── Dockerfile
│   └── helm/
│       └── sample-app/    # Helm chart
├── scripts/
│   └── init.sh           # Initialization script
├── .gitignore
└── README.md
```

## 🔒 Security Considerations

> [!WARNING]
> **This configuration is designed for development and testing purposes.**

For production deployments:

1. **Change default passwords** in `variables.tf`
2. **Enable TLS/SSL** with cert-manager
3. **Use external secret management** (AWS Secrets Manager, Azure Key Vault)
4. **Configure Vault in HA mode** (disable dev mode)
5. **Set up proper RBAC** for Kubernetes
6. **Enable audit logging** for all services
7. **Use private container registries**
8. **Implement network policies**
9. **Regular security updates** for all components
10. **Backup strategies** for databases and object storage

## 🤝 Contributing

This is a template project. Feel free to:

- Add more services
- Enhance security configurations
- Add monitoring (Prometheus, Grafana)
- Implement GitOps workflows
- Add CI/CD pipelines

## 📝 License

This project is provided as-is for educational and development purposes.

## 🆘 Support

For issues and questions:

1. Check the [Troubleshooting](#-monitoring--troubleshooting) section
2. Review Kubernetes and service logs
3. Consult official documentation:
   - [Terraform](https://www.terraform.io/docs)
   - [Helm](https://helm.sh/docs/)
   - [Keycloak](https://www.keycloak.org/documentation)
   - [MinIO](https://min.io/docs/minio/kubernetes/upstream/)
   - [Vault](https://www.vaultproject.io/docs)
   - [Trino](https://trino.io/docs/current/)

---

**Built with** ❤️ **using Terraform, Helm, and Kubernetes**
