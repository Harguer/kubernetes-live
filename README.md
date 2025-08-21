# Kubernetes Live

This is a copy of my personal repo running on Gitlab:

Production and staging configuration for Kubernetes clusters using reusable Terraform modules.

## Purpose

This repository contains environment-specific configurations for:
- Kubernetes cluster provisioning (nodes only)
- Kubernetes add-on installation and configuration
- Custom Resource Definitions (CRDs) management

## Structure

```
kubernetes-live/
├── kubernetes-cluster/    # Cluster provisioning (nodes)
1. Clone this repository and the terraform-modules repository:
   ```sh
   git clone git@gitpi.example.com:harguer/kubernetes-live.git
   git clone git@gitpi.example.com:harguer/terraform-modules.git
└── terragrunt.hcl         # Root Terragrunt configuration
```

## Remote State & MinIO Bucket

The root `terragrunt.hcl` configures remote state storage using a MinIO S3-compatible bucket. This is essential for safely storing Terraform state files and enabling collaboration.

- **MinIO Endpoint:** `http://192.168.1.202:9000` (see `endpoint` in `terragrunt.hcl`)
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
   git clone git@gitpi.davidsghome.duckdns.org:harguer/kubernetes-live.git
   git clone git@gitpi.davidsghome.duckdns.org:harguer/terraform-modules.git
   ```

2. Configure your environment by editing the `terragrunt.hcl` files in each subdirectory.

3. Apply configurations:
   ```sh
   # For cluster provisioning
   cd kubernetes-cluster
   terragrunt apply

   # For add-ons
   cd kubernetes-addons
   terragrunt apply
   ```

4. Verify deployments:
   ```sh
   kubectl get pods -A
   ```

## Notes

- All configurations use Terragrunt for DRY principles
- Variables are environment-specific - adjust in each folder's terragrunt.hcl
- Module sources point to the terraform-modules repository
