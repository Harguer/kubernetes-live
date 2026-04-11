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
  control_plane_ip               = "192.0.2.10" # k8s-pi-master1
  control_plane_user             = "pi"
  control_plane_private_key_path = "/path/to/id_rsa"

  # Kubernetes versions
  kubernetes_version             = "1.35.1-1.1"
  crio_version                   = "1.35"
  os_name                        = "Debian_12"
  manage_control_plane           = false

  # This node's configuration
  nodes = [
    {
      node_ip              = "192.0.2.11" # k8s-pi-node1
      ssh_user             = "pi"
      ssh_private_key_path = "/path/to/id_rsa"
    }
  ]
}
