include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "."
}

locals {
  values = read_terragrunt_config("terragrunt.values.hcl")
}

# L'unit "app" est générée comme sibling de "network" et "storage" dans
# .terragrunt-stack/<env>/.terragrunt-stack/, donc les chemins relatifs
# "../network" et "../storage" sont valides après génération du stack.
dependency "network" {
  config_path = "../network"

  # Permet `terragrunt stack run plan` / `validate` même si network
  # n'a pas encore été appliqué (mais "apply" exigera le vrai output).
  mock_outputs                       = { network_id = "mock-network-id" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

dependency "storage" {
  config_path = "../storage"

  mock_outputs                       = { bucket_name = "mock-bucket" }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

inputs = {
  environment   = local.values.environment
  instance_name = local.values.instance_name
  instance_size = local.values.instance_size
  network_id    = dependency.network.outputs.network_id
  bucket_name   = dependency.storage.outputs.bucket_name
}
