data "template_file" "user_data" {
  template = file("${path.module}/user_data.sh")

  vars = {
    db_host     = var.db_host
    db_user     = var.db_user
    db_password = var.db_password
    db_name     = var.db_name
  }
}

# -----------------------------
# LAUNCH TEMPLATE (Plantilla de Lanzamiento)
# -----------------------------
resource "aws_launch_template" "this" {
  name_prefix   = "${var.project_name}-lt-"
  image_id      = var.ami_id
  instance_type = var.instance_type

  iam_instance_profile {
    name = "LabInstanceProfile"
  }

  network_interfaces {
    security_groups = [var.sg_ec2_id]
  }

  user_data = base64encode(data.template_file.user_data.rendered)

  # Buenas prácticas al actualizar servidores
  lifecycle {
    create_before_destroy = true
  }
}

# -----------------------------
# AUTO SCALING GROUP (Grupo de Auto Escalamiento)
# -----------------------------
resource "aws_autoscaling_group" "this" {
  name = "${var.project_name}-asg"

  # 🚀 MODIFICACIÓN EP2: Forzamos la Alta Disponibilidad (Mínimo 2 servidores activos)
  desired_capacity = 2
  min_size         = 2
  max_size         = 4

  vpc_zone_identifier = var.private_subnets

  launch_template {
    id      = aws_launch_template.this.id
    version = "$Latest"
  }

  target_group_arns = var.target_group_arns

  # Cambiamos a ELB para que el ASG use los Health Checks del Balanceador
  health_check_type         = "ELB"
  health_check_grace_period = 300
}
