output "bucket_id" {
  value = local.bucket_id
}

output "bucket_name" {
  description = "Nom du bucket, consommé par l'unit app"
  value       = var.bucket_name
}
