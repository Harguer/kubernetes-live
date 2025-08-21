terraform {
  source = "git@gitpi.davidsghome.com:harguer/terraform-modules.git//kubernetes-addons/crds?ref=main"
}

include "root" {
  path = find_in_parent_folders()
}

inputs = {
  enable_external_secrets   = false # moved to argocd
  enable_cert_manager       = false
  enable_argocd             = true
  enable_istio              = true
  kubernetes_api_server     = "https://kubernetes.default.svc"
    root_application_repo_url = "https://gitpi.example.com/harguer/argo-cd.git"
  root_application_path     = "root/"
  root_application_branch   = "HEAD"
  argo_oidc_issuer          = "https://keycloak.davidsghome.duckdns.org/realms/master"
    argo_oidc_issuer          = "https://keycloak.example.com/realms/master"

  metallb_pool_name         = "first-pool"
  metallb_namespace         = "metallb-system"
  metallb_pool_addresses    = "10.0.0.128/25"
  metallb_l2adv_name        = "example"
}


generate "helm_provider" {
  path      = "helm-provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}
EOF
}

generate "kubernetes_provider" {
  path      = "kubernetes-provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "kubernetes" {
  config_path = "~/.kube/config"
}
EOF
}
