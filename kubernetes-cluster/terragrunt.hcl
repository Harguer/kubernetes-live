# Deprecated entrypoint.
#
# This stack is no longer used. The active Kubernetes Terragrunt stacks live under:
#   kubernetes-cluster/live-pi/k8s-pi-master1
#   kubernetes-cluster/live-pi/k8s-pi-node1
#   kubernetes-cluster/live-pi/k8s-pi-node2
#   kubernetes-cluster/live-pi/k8s-pi-node3
#
# Keep this file only as a guardrail so the old single-stack layout is not used by mistake.

terraform {
  source = "git@github.com:harguer/terraform-modules.git//kubernetes-cluster?ref=main"
  before_hook "abort_deprecated_stack" {
    commands = ["init", "plan", "apply", "destroy", "refresh", "import"]
    execute  = ["bash", "-lc", "cat >&2 <<'EOF'\n${local.deprecated_message}\nEOF\nexit 1"]
  }
}

include "root" {
  path = find_in_parent_folders()
}

locals {
  deprecated_message = <<-EOT
    Deprecated stack: do not run Terragrunt from kubernetes-cluster/.

    Use one of the active live-pi stacks instead:
      - kubernetes-cluster/live-pi/k8s-pi-master1
      - kubernetes-cluster/live-pi/k8s-pi-node1
      - kubernetes-cluster/live-pi/k8s-pi-node2
      - kubernetes-cluster/live-pi/k8s-pi-node3
  EOT
}
