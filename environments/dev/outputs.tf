# VPC outputs
output "vpc_id" {
  description = "ID de la VPC"
  value       = module.vpc.vpc_id
}

output "public_subnets" {
  description = "Lista de subnets publicas"
  value       = module.vpc.public_subnets
}

output "private_subnets" {
  description = "Lista de subnets privadas"
  value       = module.vpc.private_subnets
}

# Security Groups outputs
output "sg_alb_id" {
  description = "ID del Security Group del ALB"
  value       = module.security_groups.sg_alb_id
}

output "sg_ec2_id" {
  description = "ID del Security Group de las instancias EC2"
  value       = module.security_groups.sg_ec2_id
}

output "sg_rds_id" {
  description = "ID del Security Group de la Base de Datos RDS"
  value       = module.security_groups.sg_rds_id
}

# ECR outputs
output "ecr_repository_urls" {
  description = "URLs de los repositorios de ECR para Frontend y Backend"
  value       = module.ecr.repository_urls
}

# ALB outputs
output "alb_dns_name" {
  description = "URL DNS pública del Balanceador de Carga (ALB) para probar la app"
  value       = module.alb.alb_dns_name
}

output "tg_frontend_arn" {
  value = module.alb.tg_frontend_arn
}

output "tg_backend_arn" {
  value = module.alb.tg_backend_arn
}

# RDS outputs
output "db_endpoint" {
  description = "Endpoint de conexión para la Base de Datos RDS MySQL"
  value       = module.rds.db_endpoint
}

# 🚀 AGREGADO EP2: Output para identificar rápido el grupo de Auto Scaling en las pruebas
output "asg_name" {
  description = "Nombre del Auto Scaling Group desplegado"
  value       = module.ec2_asg.asg_name
}
