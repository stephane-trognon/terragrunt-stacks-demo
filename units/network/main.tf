# Simule la création d'un "réseau" (VPC) en écrivant un fichier local décrivant
# la ressource. Aucun appel à un cloud provider : uniquement le provider "local".

locals {
  network_id = "net-${var.environment}-${substr(md5(var.network_name), 0, 8)}"
}

resource "local_file" "network" {
  filename = "${path.module}/.output/network.json"

  content = jsonencode({
    type         = "network"
    environment  = var.environment
    network_name = var.network_name
    cidr         = var.cidr
    network_id   = local.network_id
  })
}
