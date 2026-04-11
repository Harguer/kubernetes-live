terraform {
  source = "../../terraform-modules/kubernetes-addons/crds"
}

include "root" {
  path = find_in_parent_folders()
}

inputs = {
  enable_external_secrets = false # moved to argocd
  enable_cert_manager     = false
  enable_argocd           = true
  enable_istio            = true
  kubernetes_api_server   = "https://kubernetes.default.svc"

  root_application_repo_url = "git@github.com:harguer/argo-cd.git"
  root_application_path     = "root/"
  root_application_branch   = "HEAD"

  manage_argocd_repository_secret = true
  argocd_repo_auth_mode           = "ssh"
  argocd_repo_ssh_private_key     = file("${get_env("HOME")}/.ssh/argocd-gitlab")
  argocd_ssh_known_hosts          = run_cmd("bash", "-lc", "ssh-keyscan -t rsa,ecdsa,ed25519 github.com 2>/dev/null | sort -u")

  argo_oidc_issuer       = "https://keycloak.example.com/realms/master"
  metallb_pool_name      = "first-pool"
  metallb_namespace      = "metallb-system"
  metallb_pool_addresses = "198.51.100.128/25"
  metallb_l2adv_name     = "example"
}

generate "helm_provider" {
  path      = "helm-provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF2
provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}
EOF2
}

generate "kubernetes_provider" {
  path      = "kubernetes-provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF2
provider "kubernetes" {
  config_path = "~/.kube/config"
}
EOF2
}
