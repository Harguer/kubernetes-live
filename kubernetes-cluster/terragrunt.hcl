# terragrunt.hcl
terraform {
  source = "git@gitpi.davidsghome.com:harguer/terraform-modules.git//kubernetes-cluster?ref=main"
  # source = "/home/pi/git/k8s-modules-terraform/terraform-modules/kubernetes-cluster"
}

include "root" {
  path = find_in_parent_folders()
}

locals {
  node_config = jsondecode(file("${get_terragrunt_dir()}/node-config.json"))
}

inputs = {
  nodes                          = local.node_config.nodes
  ssh_user                       = "pi"
  ssh_private_key_path            = "~/.ssh/id_rsa_node3.pub"
  control_plane_ip               = "k8-pi-master1"
  kubernetes_version             = "1.30.5-1.1"
  crio_version                   = "1.30"
  os_name                        = "Debian_12"
  control_plane_user             = "pi"
  control_plane_private_key_path = "~/.ssh/id_rsa"
}
