# terragrunt.hcl in the root directory

locals {
  environment    = "kubernetes-live"
  aws_region     = "us-east-1"
  project        = "KubernetesProject"
  state_prefix   = "k8s-terraform-state"
  bucket         = "${local.state_prefix}-${local.environment}"
  dynamodb_table = local.bucket
}

remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    bucket                      = local.bucket
    key                         = "${path_relative_to_include()}/terraform.tfstate"
    #use_lockfile                = true
    #region                      = local.aws_region
    access_key                  = "${get_env("AWS_ACCESS_KEY_ID", "")}"
    secret_key                  = "${get_env("AWS_SECRET_ACCESS_KEY", "")}"
    endpoint                    = "http://minio.example.com:9000"
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_s3_checksum            = true
    force_path_style            = true
    skip_bucket_root_access     = true
    skip_bucket_enforced_tls    = true
    disable_bucket_update       = true
    region = "main"                     # Region validation will be skipped
    }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "aws" {
  region                      = "${local.aws_region}"
  access_key                  = "${get_env("AWS_ACCESS_KEY_ID", "")}"
  secret_key                  = "${get_env("AWS_SECRET_ACCESS_KEY", "")}"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  use_path_style              = true
  endpoints {
    s3 = "http://minio.example.com:9000"
  }
}
EOF
}

