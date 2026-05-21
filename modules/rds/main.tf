# -----------------------------
# DB SUBNET GROUP (Grupo de Calles de la Base de Datos)
# -----------------------------
resource "aws_db_subnet_group" "this" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = var.private_subnets

  tags = {
    Name = "${var.project_name}-db-subnet-group"
  }
}

# -----------------------------
# RDS INSTANCE (La Base de Datos Principal)
# -----------------------------
resource "aws_db_instance" "this" {
  identifier = "${var.project_name}-mysql"

  engine         = "mysql"
  engine_version = "8.0" # Terraform buscará la versión 8.0 estable más reciente
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3" # 🚀 MEJORA: gp3 es más rápido y económico que gp2

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  # 🌟 REQUISITO EP2: Alta disponibilidad activa (Crea la réplica en otra Zona)
  multi_az = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.sg_rds_id]

  publicly_accessible = false # Por seguridad, nadie desde internet puede entrar directo
  skip_final_snapshot = true  # Al borrar con terraform destroy, no guarda una copia final (ahorra tiempo)

  backup_retention_period = 7 # Guarda respaldos automáticos de los últimos 7 días

  tags = {
    Name = "${var.project_name}-rds"
  }
}
