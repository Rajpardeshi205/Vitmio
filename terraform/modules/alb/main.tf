resource "aws_lb" "main" {
  name = "${var.project_name}-ecs-alb"

  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"

  security_groups = [
    var.alb_sg_id
  ]

  subnets = var.public_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection

  drop_invalid_header_fields = true

  tags = {
    Name    = "${var.project_name}-ecs-alb"
    Project = var.project_name
  }
}

resource "aws_lb_target_group" "main" {
  for_each = toset(["blue", "green"])

  name = "${var.project_name}-${each.key}-tg"

  port        = var.target_port
  protocol    = "HTTP"
  target_type = "ip"

  vpc_id = var.vpc_id

  deregistration_delay = 60

  health_check {
    enabled = true

    path     = var.health_check_path
    protocol = "HTTP"
    port     = "traffic-port"

    interval = 30
    timeout  = 5

    healthy_threshold   = 2
    unhealthy_threshold = 3

    matcher = "200"
  }

  tags = {
    Name        = "${var.project_name}-${each.key}-tg"
    Project     = var.project_name
    Environment = each.key
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type = "forward"

    target_group_arn = aws_lb_target_group.main["blue"].arn
  }

  lifecycle {
    ignore_changes = [
      default_action
    ]
  }

  tags = {
    Name = "${var.project_name}-http-listener"
  }
}

# Blue-Green Test Listener

resource "aws_lb_listener" "test" {
  load_balancer_arn = aws_lb.main.arn

  port     = 8080
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main["green"].arn
  }

  lifecycle {
    ignore_changes = [
      default_action
    ]
  }

  tags = {
    Name        = "${var.project_name}-test-listener"
    Project     = var.project_name
    Environment = "Testing"
  }
}
