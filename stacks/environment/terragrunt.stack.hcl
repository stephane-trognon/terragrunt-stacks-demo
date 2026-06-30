# stacks/environment/terragrunt.stack.hcl
#
# Pattern réutilisable "environnement" : assemble les 3 units (network, storage, app).
# Ce fichier est instancié 3 fois (dev / staging / prod) par live/terragrunt.stack.hcl.
#
# `values.xxx` fait référence aux valeurs passées par le bloc `stack "xxx" { values = {...} }`
# qui a instancié CE fichier.

unit "network" {
  source = "${find_in_parent_folders("units/network")}"
  path   = "network"

  values = {
    environment  = values.environment
    network_name = "${values.environment}-network"
    cidr         = values.cidr
  }
}

unit "storage" {
  source = "${find_in_parent_folders("units/storage")}"
  path   = "storage"

  values = {
    environment = values.environment
    bucket_name = "${values.environment}-data-bucket"
  }
}

unit "app" {
  source = "${find_in_parent_folders("units/app")}"
  path   = "app"

  values = {
    environment   = values.environment
    instance_name = "${values.environment}-app"
    instance_size = values.instance_size
  }
}
