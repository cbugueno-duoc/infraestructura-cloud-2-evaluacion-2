# -----------------------------
# ALB
# -----------------------------
resource "aws_lb" "this" {
  name               = "${var.project_name}-alb"
  load_balancer_type = "application"
  subnets            = var.public_subnets
  security_groups    = [var.sg_alb_id]
}

# -----------------------------
# TARGET GROUP FRONTEND (80)
# -----------------------------
resource "aws_lb_target_group" "frontend" {
  name     = "${var.project_name}-tg-frontend"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path     = "/"
    port     = "80"
    protocol = "HTTP"
  }
}

# -----------------------------
# TARGET GROUP BACKEND (3001)
# -----------------------------
resource "aws_lb_target_group" "backend" {
  name     = "${var.project_name}-tg-backend"
  port     = 3001
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path     = "/api/productos"
    port     = "3001"
    protocol = "HTTP"
  }
}

# -----------------------------
# LISTENER 80 → FRONTEND
# -----------------------------
resource "aws_lb_listener" "frontend" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }
}

# -----------------------------
# LISTENER 3001 → BACKEND
# -----------------------------
resource "aws_lb_listener" "backend" {
  load_balancer_arn = aws_lb.this.arn
  port              = 3001
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }
}