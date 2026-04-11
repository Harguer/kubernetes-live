terraform {
  #source = "../../terraform-modules/kubernetes-addons"
  source = "../../terraform-modules/kubernetes-addons"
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
  traefik_values = <<-EOT
    deployment:
      replicas: 2
    affinity:
      nodeAffinity:
        requiredDuringSchedulingIgnoredDuringExecution:
          nodeSelectorTerms:
            - matchExpressions:
                - key: kubernetes.io/hostname
                  operator: In
                  values:
                    - k8s-pi-master1
                    - k8s-pi-node3
    providers:
      kubernetesCRD:
        enabled: false
      kubernetesIngress:
        enabled: false
  EOT

  kubernetes_api_server     = "https://kubernetes.default.svc"

  enable_cert_manager        = false # managed by Argo CD (root/app/cert-manager)
  cert_manager_helm_version  = "1.17.4"
  enable_argocd              = true
  argocd_helm_version        = "8.3.0"
  argocd_domain              = "argocd.example.com"
  argo_oidc_issuer           = "https://keycloak.example.com/realms/master"
  argocd_certificate_issuer_name = "duckdns-letsencrypt-prod"
  argocd_ssh_known_hosts      = run_cmd("bash", "-lc", "ssh-keyscan -t rsa,ecdsa,ed25519 github.com 2>/dev/null | sort -u")
  enable_istio               = false
  enable_traefik             = true
  traefik_helm_version       = "38.0.2"
  enable_metallb             = true
  metallb_helm_version       = "0.15.3"
  metallb_chart_local_path   = "/tmp/metallb" # Using local chart due to repository access issues
  enable_external_secrets    = true
  external_secrets_helm_version = "2.0.1"

  metallb_pool_name         = "first-pool"
  metallb_namespace         = "metallb-system"
  metallb_pool_addresses    = "198.51.100.128/25"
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
  repository_cache = "${pathexpand("~")}/.cache/helm/repository"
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
