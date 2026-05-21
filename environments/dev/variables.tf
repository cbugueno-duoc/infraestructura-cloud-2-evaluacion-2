variable "project_name" {
  description = "Nombre del proyecto"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR de la VPC"
  type        = string
}

variable "azs" {
  description = "Availability Zones"
  type        = list(string)
}

variable "ecr_repository_names" {
  description = "Repositorios ECR"
  type        = list(string)
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

# 🚀 AGREGADO EP2: Variable para habilitar la Alta Disponibilidad en RDS
variable "multi_az" {
  description = "Habilitar Multi-AZ para la base de datos RDS"
  type        = bool
  default     = true
}
