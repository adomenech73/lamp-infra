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
  version = "~> 4.0"

  name        = "${var.environment}-alb"
  description = "Security group for ALB"
  vpc_id      = var.vpc_id

  ingress_cidr_blocks = var.ingress_cidr_blocks
  ingress_rules       = var.enable_https ? ["http-80-tcp", "https-443-tcp"] : ["http-80-tcp"]
  egress_rules        = ["all-all"]

  tags = var.common_tags
}

# Web Security Group
module "web_security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 4.0"

  name        = "${var.environment}-web"
  description = "Security group for web servers"
  vpc_id      = var.vpc_id

  ingress_with_source_security_group_id = [
    {
      rule                     = "http-80-tcp"
      source_security_group_id = module.security_groups.security_group_id
    }
  ]

  ingress_with_cidr_blocks = [
    {
      rule        = "ssh-tcp"
      cidr_blocks = join(",", var.allowed_ssh_cidr_blocks)
    }
  ]

  egress_cidr_blocks = var.egress_cidr_blocks
  egress_rules       = ["all-all"]

  tags = var.common_tags
}

# Database Security Group
module "db_security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 4.0"

  name        = "${var.environment}-db"
  description = "Security group for database"
  vpc_id      = var.vpc_id

  ingress_with_source_security_group_id = [
    {
      rule                     = "mysql-tcp"
      source_security_group_id = module.web_security_group.security_group_id
    }
  ]

  egress_cidr_blocks = var.egress_cidr_blocks
  egress_rules       = ["all-all"]

  tags = var.common_tags
}
