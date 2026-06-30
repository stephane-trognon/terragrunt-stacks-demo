include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "."
}

locals {
  values = read_terragrunt_config("terragrunt.values.hcl")
}

inputs = {
  environment = local.values.environment
  bucket_name = local.values.bucket_name
}
