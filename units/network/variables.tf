variable "environment" {
  description = "Nom de l'environnement (dev, staging, prod)"
  type        = string
}

variable "network_name" {
  description = "Nom du réseau simulé"
  type        = string
}

variable "cidr" {
  description = "Bloc CIDR simulé du réseau"
  type        = string
}
