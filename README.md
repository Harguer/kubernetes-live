# Kubernetes Live

Production and staging configuration for Kubernetes clusters using reusable Terraform modules.

## Purpose

This repository contains environment-specific configurations for:
- Kubernetes cluster provisioning (nodes only)
- Kubernetes add-on installation and configuration
- Bootstrap CRDs/resources used by Argo CD

## Structure

```
kubernetes-live/
├── kubernetes-cluster/    # Cluster provisioning (nodes)
├── kubernetes-addons/     # Add-on installation and configuration
├── kubernetes-crds/       # Custom Resource Definitions
└── terragrunt.hcl         # Root Terragrunt configuration
```

## Remote State & MinIO Bucket

The root `terragrunt.hcl` configures remote state storage using a MinIO S3-compatible bucket. This is essential for safely storing Terraform state files and enabling collaboration.

- **MinIO Endpoint:** `http://minio.example.com:9000` (see `endpoint` in `terragrunt.hcl`)
- **Bucket Name:** Automatically generated as `${local.state_prefix}-${local.environment}` (e.g., `k8s-terraform-state-kubernetes-live`)
- **State File Location:** Each subdirectory stores its state at `<subdir>/terraform.tfstate` within the bucket.
- **Credentials:** AWS access/secret keys are read from environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`).
- **DynamoDB Table:** Uses the same name as the bucket for state locking (if enabled).

### Why MinIO?
MinIO is a self-hosted, S3-compatible object storage solution. Using it for Terraform state allows you to:
- Store state files securely on-premises
- Avoid cloud vendor lock-in
- Use familiar S3 APIs and tooling

### How to Use
1. Ensure MinIO is running and accessible at the configured endpoint.
2. Set your AWS credentials in the environment:
   ```sh
   export AWS_ACCESS_KEY_ID="<your-access-key>"
   export AWS_SECRET_ACCESS_KEY="<your-secret-key>"
   ```
3. Run Terragrunt as usual. State files will be stored in the MinIO bucket.

**Note:** The configuration disables some S3 checks and enforces path-style access for compatibility with MinIO.

## Usage

1. Clone this repository and the terraform-modules repository:
   ```sh
   git clone git@github.com:harguer/kubernetes-live.git
   git clone git@github.com:harguer/terraform-modules.git
   ```

2. Configure your environment by editing the `terragrunt.hcl` files in each subdirectory.

3. Apply configurations:
   ```sh
   # For cluster provisioning
   cd kubernetes-cluster
   terragrunt apply --auto-approve

   # For platform add-ons (Argo CD, MetalLB, Istio, etc.)
   cd kubernetes-addons
   terragrunt apply --auto-approve

   # For Argo bootstrap CRDs/resources (root app + repo secret/known-hosts)
   cd kubernetes-crds
   terragrunt apply --auto-approve
   ```

4. Verify deployments:
   ```sh
   kubectl get pods -A
   ```

## Argo CD SSH Repository Bootstrap

Use this pattern to avoid expiring PAT tokens and let Argo CD access Git over SSH.

1. Create a dedicated SSH key for Argo CD and add the public key as a Git deploy key (read-only).
2. Configure `kubernetes-crds/terragrunt.hcl` with SSH mode:
   ```hcl
   root_application_repo_url = "git@github.com:harguer/argo-cd.git"

   manage_argocd_repository_secret = true
   argocd_repo_auth_mode           = "ssh"
   argocd_repo_ssh_private_key     = file("${get_env("HOME")}/.ssh/argocd-gitlab")
   argocd_ssh_known_hosts          = run_cmd("bash", "-lc", "ssh-keyscan -t rsa,ecdsa,ed25519 github.com 2>/dev/null | sort -u")
   ```

## Ownership Notes

- `kubernetes-addons` should keep `enable_cert_manager = false` when cert-manager is managed by Argo (`root/app/cert-manager` in `argo-cd` repo).
- Avoid managing the same component from both Terraform and Argo CD at the same time.
- If ownership changes, remove old Terraform state entries first to avoid drift/conflicts.

### One-time import (if ConfigMap already exists)

If `argocd-ssh-known-hosts-cm` was created previously (for example by Helm), import it before apply:

```sh
cd kubernetes-crds
terragrunt import 'kubernetes_config_map_v1.argocd_ssh_known_hosts[0]' 'argocd/argocd-ssh-known-hosts-cm'
terragrunt apply --auto-approve
```

### Why no `-H` in `ssh-keyscan`

Do not use `ssh-keyscan -H` in Terraform inputs. Hashed hostnames change each run and cause perpetual Terraform drift.

## Notes

- All configurations use Terragrunt for DRY principles
- Variables are environment-specific - adjust in each folder's terragrunt.hcl
- Module sources can be local paths or git URLs (current configs use local paths during development)
