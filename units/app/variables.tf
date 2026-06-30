variable "environment" {
  type = string
}

variable "instance_name" {
  type = string
}

variable "instance_size" {
  type = string
}

variable "network_id" {
  description = "Reçu via le dependency block sur l'unit network"
  type        = string
}

variable "bucket_name" {
  description = "Reçu via le dependency block sur l'unit storage"
  type        = string
}
