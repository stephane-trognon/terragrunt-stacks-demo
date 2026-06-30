# Simule le déploiement d'une "instance applicative" qui consomme les sorties
# des units network et storage (preuve du graphe de dépendances Terragrunt).

resource "local_file" "app" {
  filename = "${path.module}/.output/app.json"

  content = jsonencode({
    type          = "app"
    environment   = var.environment
    instance_name = var.instance_name
    instance_size = var.instance_size
    network_id    = var.network_id
    bucket_name   = var.bucket_name
  })
}
