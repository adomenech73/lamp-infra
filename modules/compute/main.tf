# modules/compute/main.tf - Root module combining all components

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  user_data_vars = {
    db_endpoint = var.db_endpoint
    db_name     = var.db_name
    db_username = var.db_username
    db_password = var.db_password
    php_version = var.php_version
  }
}

# ALB using ELB module
module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 9.0"

  name = "${var.environment}-lamp"

  load_balancer_type = "application"
  internal           = false

  vpc_id          = var.vpc_id
  subnets         = var.public_subnet_ids
  security_groups = [var.alb_security_group_id]

  enable_deletion_protection = var.environment == "prod"

  # HTTP listeners - FIXED SYNTAX
  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      redirect = var.enable_https ? {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      } : null
    }
    https = var.enable_https && var.certificate_arn != "" ? {
      port            = 443
      protocol        = "HTTPS"
      certificate_arn = var.certificate_arn
      forward = {
        target_group_key = "lamp"
      }
    } : null
  }

  # Target groups - FIXED SYNTAX
  target_groups = {
    lamp = {
      name_prefix      = "lamp-"
      backend_protocol = "HTTP"
      backend_port     = 80
      target_type      = "instance"

      health_check = {
        enabled             = true
        interval            = 30
        path                = "/"
        port                = "traffic-port"
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 6
        protocol            = "HTTP"
        matcher             = "200-399"
      }

      tags = var.common_tags
    }
  }

  tags = var.common_tags
}

# Auto Scaling Group using ASG module - FIXED SYNTAX
module "asg" {
  source  = "terraform-aws-modules/autoscaling/aws"
  version = "~> 6.0"

  name = "${var.environment}-lamp"

  # Launch template
  launch_template_name        = "${var.environment}-lamp"
  launch_template_description = "Launch template for LAMP stack"
  update_default_version      = true

  image_id          = data.aws_ami.amazon_linux_2.id
  instance_type     = var.instance_type
  user_data         = base64encode(templatefile("${path.module}/user_data.sh", local.user_data_vars))
  ebs_optimized     = true
  enable_monitoring = true

  # Security groups
  security_groups = [var.web_security_group_id]

  # Key pair
  key_name = var.key_name

  # Block devices
  block_device_mappings = [
    {
      device_name = "/dev/xvda"
      ebs = {
        delete_on_termination = true
        encrypted             = true
        volume_size           = 20
        volume_type           = "gp3"
      }
    }
  ]

  # Auto Scaling Group
  vpc_zone_identifier = var.private_subnet_ids
  health_check_type   = "ELB"
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.desired_capacity

  target_group_arns = module.alb.target_group_arns

  tags = [
    {
      key                 = "Environment"
      value               = var.environment
      propagate_at_launch = true
    },
    {
      key                 = "Project"
      value               = "lamp-stack"
      propagate_at_launch = true
    }
  ]
}
