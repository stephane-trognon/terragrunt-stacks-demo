# root.hcl
#
# Configuration racine, incluse par chaque unit via `find_in_parent_folders("root.hcl")`.
#
# Elle fait 2 choses :
#  1. Configure un backend "local" dont le chemin est calculé pour rester STABLE
#     même quand `terragrunt stack generate` régénère le dossier .terragrunt-stack
#     (cf. doc officielle "Using Local State with Stacks").
#  2. Génère automatiquement le provider "local" (hashicorp/local) pour chaque unit,
#     afin de ne JAMAIS dépendre d'un cloud provider (AWS/GCP/Azure) ni de credentials.

remote_state {
  backend = "local"

  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }

  config = {
    # get_parent_terragrunt_dir() = dossier de ce root.hcl (racine du repo)
    # path_relative_to_include()  = chemin relatif de l'unit par rapport à root.hcl
    # => chaque unit / chaque stack (dev, staging, prod) obtient un state unique et stable,
    #    stocké HORS de .terragrunt-stack pour survivre à un `terragrunt stack clean`.
    path = "${get_parent_terragrunt_dir()}/.terragrunt-local-state/${path_relative_to_include()}/tofu.tfstate"
  }
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.7"

  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "local" {}
EOF
}
