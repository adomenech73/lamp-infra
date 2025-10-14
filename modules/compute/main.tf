# ALB
resource "aws_lb" "main" {
  name               = "${var.environment}-lamp-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_security_group_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = var.environment == "prod" ? true : false

  tags = var.common_tags
}

# Target Group
resource "aws_lb_target_group" "main" {
  name     = "${var.environment}-lamp-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  tags = var.common_tags
}

# ALB Listener - HTTP (always)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  # Only create HTTP→HTTPS redirect if HTTPS is enabled
  count = var.enable_https ? 1 : 0
}

# ALB Listener - HTTP (fallback when no HTTPS)
resource "aws_lb_listener" "http_fallback" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }

  # Only create direct HTTP listener if HTTPS is disabled
  count = var.enable_https ? 0 : 1
}

# ALB Listener - HTTPS (conditional)
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }

  # Only create HTTPS listener if enabled and certificate provided
  count = var.enable_https && var.certificate_arn != "" ? 1 : 0
}

# Launch Template with conditional user data
resource "aws_launch_template" "main" {
  name_prefix   = "${var.environment}-lamp-"
  image_id      = data.aws_ami.php_ami.id
  instance_type = var.instance_type
  key_name      = var.key_name

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [var.web_security_group_id]
  }

  # Only include database config in user data if all required values are provided
  user_data = base64encode(
    var.db_endpoint != "" && var.db_username != "" && var.db_password != "" ?
    templatefile("${path.module}/user_data.sh", {
      db_endpoint = var.db_endpoint
      db_name     = var.db_name
      db_username = var.db_username
      db_password = var.db_password
      php_version = var.php_version
    }) :
    templatefile("${path.module}/user_data_init.sh", {
      php_version = var.php_version
    })
  )

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.common_tags, {
      Name = "${var.environment}-lamp-instance"
    })
  }

  tags = var.common_tags
}

# Initial user data script without database configuration
data "template_file" "user_data_init" {
  template = file("${path.module}/user_data_init.sh")
  vars = {
    php_version = var.php_version
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "main" {
  name_prefix         = "${var.environment}-lamp-asg-"
  vpc_zone_identifier = var.private_subnet_ids
  desired_capacity    = var.instance_count
  min_size            = var.environment == "prod" ? 2 : 1
  max_size            = var.environment == "prod" ? 6 : 3

  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.main.arn]

  instance_refresh {
    strategy = "Rolling"
  }

  tag {
    key                 = "Name"
    value               = "${var.environment}-lamp-instance"
    propagate_at_launch = true
  }

  dynamic "tag" {
    for_each = var.common_tags
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}

# AMI Data Source for PHP
data "aws_ami" "php_ami" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-2.0.*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}
