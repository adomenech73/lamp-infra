# modules/lamp-stack/main.tf - Root module combining all components

# Generate random password if not provided
resource "random_password" "db_password" {
  count   = var.db_password == "" ? 1 : 0
  length  = 16
  special = false
}

locals {
  db_password_final = var.db_password != "" ? var.db_password : random_password.db_password[0].result
}

# In modules/lamp-stack/main.tf - Update module calls to pass use_localstack

module "networking" {
  source = "../networking"

  environment         = var.environment
  vpc_cidr            = var.vpc_cidr
  availability_zones  = var.availability_zones
  enable_nat_gateway  = var.enable_nat_gateway
  single_nat_gateway  = var.single_nat_gateway
  enable_vpn_endpoint = var.enable_vpn_endpoint
  common_tags         = var.common_tags
  use_localstack      = var.use_localstack # Add this line
}

module "security" {
  source = "../security"

  environment             = var.environment
  vpc_id                  = module.networking.vpc_id
  common_tags             = var.common_tags
  enable_https            = var.enable_https
  allowed_ssh_cidr_blocks = var.allowed_ssh_cidr_blocks
  enable_key_rotation     = var.enable_key_rotation
  use_localstack          = var.use_localstack # Add this line
}

module "database" {
  source = "../database"

  environment          = var.environment
  vpc_id               = module.networking.vpc_id
  private_subnet_ids   = module.networking.private_subnet_ids
  db_security_group_id = module.security.db_security_group_id
  kms_key_id           = module.security.kms_key_id
  common_tags          = var.common_tags
  use_localstack       = var.use_localstack # Add this line

  db_name                 = var.db_name
  db_username             = var.db_username
  db_password             = local.db_password_final
  db_instance_class       = var.db_instance_class
  multi_az                = var.multi_az
  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot
}

module "storage" {
  source = "../storage"

  environment       = var.environment
  kms_key_id        = module.security.kms_key_id
  common_tags       = var.common_tags
  enable_versioning = var.enable_s3_versioning
  use_localstack    = var.use_localstack # Add this line
}

module "compute" {
  source = "../compute"

  environment           = var.environment
  vpc_id                = module.networking.vpc_id
  public_subnet_ids     = module.networking.public_subnet_ids
  private_subnet_ids    = module.networking.private_subnet_ids
  web_security_group_id = module.security.web_security_group_id
  alb_security_group_id = module.security.alb_security_group_id
  common_tags           = var.common_tags
  use_localstack        = var.use_localstack # Add this line

  instance_count  = var.instance_count
  instance_type   = var.instance_type
  key_name        = var.key_name
  php_version     = var.php_version
  enable_https    = var.enable_https
  certificate_arn = var.certificate_arn

  db_endpoint = module.database.db_endpoint
  db_name     = var.db_name
  db_username = var.db_username
  db_password = local.db_password_final

  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity
}

module "backup" {
  source = "../backup"

  environment    = var.environment
  kms_key_arn    = module.security.kms_key_arn
  common_tags    = var.common_tags
  region         = var.aws_region
  use_localstack = var.use_localstack # Add this line

  backup_retention_days    = var.backup_retention_days
  backup_schedule          = var.backup_schedule
  enable_continuous_backup = var.enable_continuous_backup
  cold_storage_after_days  = var.cold_storage_after_days
  delete_after_days        = var.delete_after_days
}
