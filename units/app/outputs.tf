output "instance_name" {
  value = var.instance_name
}

output "summary" {
  value = "App '${var.instance_name}' (${var.instance_size}) déployée sur ${var.network_id}, données dans ${var.bucket_name}"
}
