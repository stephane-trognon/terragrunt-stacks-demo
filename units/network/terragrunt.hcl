include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  # "." : le module Terraform vit dans le même dossier que ce terragrunt.hcl.
  # Quand `terragrunt stack generate` copie cette unit, le .tf et le terragrunt.hcl
  # voyagent ensemble dans .terragrunt-stack/<env>/.terragrunt-stack/network/.
  source = "."
}

# Les "values" passées depuis le stack (terragrunt.stack.hcl) sont matérialisées
# par Terragrunt dans un fichier terragrunt.values.hcl généré juste à côté de ce
# fichier. On les relit ici pour les transformer en inputs.
locals {
  values = read_terragrunt_config("terragrunt.values.hcl")
}

inputs = {
  environment  = local.values.environment
  network_name = local.values.network_name
  cidr         = local.values.cidr
}
