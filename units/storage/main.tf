# Simule un "bucket" de stockage objet, toujours via le provider "local" uniquement.

locals {
  bucket_id = "bkt-${var.environment}-${substr(md5(var.bucket_name), 0, 8)}"
}

resource "local_file" "storage" {
  filename = "${path.module}/.output/storage.json"

  content = jsonencode({
    type        = "storage"
    environment = var.environment
    bucket_name = var.bucket_name
    bucket_id   = local.bucket_id
  })
}
