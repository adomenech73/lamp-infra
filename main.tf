# main.tf - Updated version

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # For LocalStack development
  endpoints {
    s3       = var.use_localstack ? "http://localhost:4566" : null
    dynamodb = var.use_localstack ? "http://localhost:4566" : null
    kms      = var.use_localstack ? "http://localhost:4566" : null
    ec2      = var.use_localstack ? "http://localhost:4566" : null
    rds      = var.use_localstack ? "http://localhost:4566" : null
    elbv2    = var.use_localstack ? "http://localhost:4566" : null
  }

  skip_credentials_validation = var.use_localstack
  skip_metadata_api_check     = var.use_localstack
  skip_requesting_account_id  = var.use_localstack
}

# Generate random password if not provided
resource "random_password" "db_password" {
  count   = var.db_password == "" ? 1 : 0
  length  = 16
  special = false
}

# Local variables for common configuration
locals {
  common_tags = merge({
    Project     = "lamp-stack"
    Environment = var.environment
    ManagedBy   = "terraform"
  }, var.additional_tags)

  # Use provided password or generate random one
  db_password_final = var.db_password != "" ? var.db_password : random_password.db_password[0].result
}

# Module calls in correct order to avoid circular dependencies
module "networking" {
  source = "./modules/networking"

  environment         = var.environment
  vpc_cidr            = var.vpc_cidr
  availability_zones  = var.availability_zones
  enable_nat_gateway  = true
  single_nat_gateway  = var.environment == "prod" ? false : true
  enable_vpn_endpoint = var.enable_vpn
  vpn_cidr            = var.vpn_cidr
  common_tags         = local.common_tags
}

module "security" {
  source = "./modules/security"

  environment             = var.environment
  vpc_id                  = module.networking.vpc_id
  common_tags             = local.common_tags
  enable_https            = var.enable_https
  certificate_arn         = var.certificate_arn
  allowed_ssh_cidr_blocks = [var.vpc_cidr]
}

module "database" {
  source = "./modules/database"

  environment          = var.environment
  vpc_id               = module.networking.vpc_id
  private_subnet_ids   = module.networking.private_subnet_ids
  db_security_group_id = module.security.db_security_group_id
  kms_key_id           = module.security.kms_key_id
  common_tags          = local.common_tags

  # Database configuration
  db_name                 = var.db_name
  db_username             = var.db_username
  db_password             = local.db_password_final
  db_instance_class       = var.db_instance_class
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_days
  deletion_protection     = var.environment == "prod"
  skip_final_snapshot     = var.environment != "prod"
}

module "storage" {
  source = "./modules/storage"

  environment       = var.environment
  kms_key_id        = module.security.kms_key_id
  common_tags       = local.common_tags
  enable_versioning = var.enable_s3_versioning
}

module "compute" {
  source = "./modules/compute"

  environment           = var.environment
  vpc_id                = module.networking.vpc_id
  public_subnet_ids     = module.networking.public_subnet_ids
  private_subnet_ids    = module.networking.private_subnet_ids
  web_security_group_id = module.security.web_security_group_id
  alb_security_group_id = module.security.alb_security_group_id
  common_tags           = local.common_tags

  # Compute configuration
  instance_count = var.instance_count
  instance_type  = var.instance_type
  key_name       = var.key_name
  php_version    = var.php_version

  # Database connection info (now available after database module)
  db_endpoint = module.database.db_endpoint
  db_name     = var.db_name
  db_username = var.db_username
  db_password = local.db_password_final

  # Auto Scaling configuration
  min_size         = var.environment == "prod" ? 2 : 1
  max_size         = var.environment == "prod" ? 6 : 3
  desired_capacity = var.instance_count
}

module "backup" {
  source = "./modules/backup"

  environment              = var.environment
  kms_key_arn              = module.security.kms_key_arn
  region                   = var.aws_region
  common_tags              = local.common_tags
  backup_retention_days    = var.backup_retention_days
  enable_continuous_backup = var.enable_continuous_backup
  cold_storage_after_days  = var.environment == "prod" ? 90 : 30
  delete_after_days        = var.environment == "prod" ? 365 : 30
}
