# KMS Key
module "kms" {
  source  = "terraform-aws-modules/kms/aws"
  version = "~> 2.0"

  description = "KMS key for ${var.environment} LAMP stack"
  key_usage   = "ENCRYPT_DECRYPT"

  # Policy
  key_administrators = []
  key_users          = []

  # Aliases
  aliases = ["${var.environment}-lamp-key"]

  tags = var.common_tags
}

# Security Groups using VPC module security group
module "security_groups" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name   = "${var.environment}-lamp"
  vpc_id = var.vpc_id

  tags = var.common_tags

  # ALB Security Group
  ingress_with_cidr_blocks = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      description = "HTTP"
      cidr_blocks = "0.0.0.0/0"
    },
    {
      rule        = var.enable_https ? "https-443-tcp" : null
      cidr_blocks = var.enable_https ? "0.0.0.0/0" : null
      description = var.enable_https ? "HTTPS" : null
    }
  ]

  egress_with_cidr_blocks = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      description = "All outbound"
      cidr_blocks = "0.0.0.0/0"
    }
  ]
}

# Web Security Group
module "web_security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name   = "${var.environment}-web"
  vpc_id = var.vpc_id

  tags = var.common_tags

  ingress_with_source_security_group_id = [
    {
      from_port                = 80
      to_port                  = 80
      protocol                 = "tcp"
      description              = "HTTP from ALB"
      source_security_group_id = module.security_groups.security_group_id
    }
  ]

  ingress_with_cidr_blocks = [
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      description = "SSH"
      cidr_blocks = join(",", var.allowed_ssh_cidr_blocks)
    }
  ]

  egress_with_cidr_blocks = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      description = "All outbound"
      cidr_blocks = "0.0.0.0/0"
    }
  ]
}

# Database Security Group
module "db_security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name   = "${var.environment}-db"
  vpc_id = var.vpc_id

  tags = var.common_tags

  ingress_with_source_security_group_id = [
    {
      from_port                = 3306
      to_port                  = 3306
      protocol                 = "tcp"
      description              = "MySQL from web servers"
      source_security_group_id = module.web_security_group.security_group_id
    }
  ]

  egress_with_cidr_blocks = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      description = "All outbound"
      cidr_blocks = "0.0.0.0/0"
    }
  ]
}
