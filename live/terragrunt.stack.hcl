# live/terragrunt.stack.hcl
#
# Définit les 3 STACKS demandés : dev, staging, prod.
# Chacun réutilise le même pattern (stacks/environment) avec des valeurs différentes.
# C'est l'exemple "Nested Stack with Reusable Patterns" de la doc officielle Terragrunt,
# mais avec des sources 100% locales (find_in_parent_folders) au lieu d'un dépôt Git distant.

stack "dev" {
  source = "${find_in_parent_folders("stacks/environment")}"
  path   = "dev"

  values = {
    environment   = "dev"
    cidr          = "10.0.0.0/16"
    instance_size = "small"
  }
}

stack "staging" {
  source = "${find_in_parent_folders("stacks/environment")}"
  path   = "staging"

  values = {
    environment   = "staging"
    cidr          = "10.1.0.0/16"
    instance_size = "medium"
  }
}

stack "prod" {
  source = "${find_in_parent_folders("stacks/environment")}"
  path   = "prod"

  values = {
    environment   = "prod"
    cidr          = "10.2.0.0/16"
    instance_size = "large"
  }
}
