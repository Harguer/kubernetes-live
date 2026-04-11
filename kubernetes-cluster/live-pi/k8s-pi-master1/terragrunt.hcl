include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "git@github.com:harguer/terraform-modules.git//kubernetes-cluster?ref=main"
}

locals {
  root = get_terragrunt_dir()
}

inputs = {
  # Control plane configuration
  control_plane_ip              = "192.0.2.10"       # k8s-pi-master1
  control_plane_user            = "pi"
  control_plane_private_key_path = "/path/to/id_rsa"

  # Kubernetes versions
  kubernetes_version = "1.35.1-1.1"
  crio_version       = "1.35"
  os_name            = "Debian_12"
  cni_provider       = "calico"
  manage_control_plane = true
  # Multi-interface friendly node IP selection for Calico.
  calico_ip_autodetection_method = "can-reach=192.0.2.1"

  # Control plane only - no worker nodes configured here
  nodes = []
}
