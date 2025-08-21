terraform {
  #source = "/home/harguer/git/terraform-modules/kubernetes-addons"
  source = "git@gitpi.davidsghome.com:harguer/terraform-modules.git//kubernetes-addons?ref=main"
}

include "root" {
  path = find_in_parent_folders()
}

#include "cluster" {
#  path = find_in_parent_folders("cluster.hcl")
#  expose = true
#  merge_strategy = "no_merge"
#}

inputs = {
  istio_ingress_values = <<-EOT
    labels:
      istio: ingressgateway
    service:
      annotations:
  EOT

  kubernetes_api_server     = "https://kubernetes.default.svc"

  enable_cert_manager        = false # this was moved to argocd
  cert_manager_helm_version  = "1.14.5"
  enable_argocd              = true
  argocd_helm_version        = "8.3.0"
  argocd_domain              = "argocd.example.com"
  argo_oidc_issuer           = "https://keycloak.example.com/realms/master"
  argocd_certificate_issuer_name = "cert-manager-webhook-duckdns-production"
  enable_istio               = true
  istio_helm_version         = "1.23"
  enable_metallb             = true
  metallb_helm_version       = "0.14.9"
  enable_external_secrets    = true
  external_secrets_helm_version = "0.18.0"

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
