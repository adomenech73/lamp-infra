module "lamp_stack" {
  source = "../.."

  # ============ Environment Configuration ============
  environment = "test"
  aws_region  = "us-west-2"

  # ============ Networking Configuration ============
  vpc_cidr           = "10.2.0.0/16"
  availability_zones = ["us-west-2a", "us-west-2b"]
  enable_vpn         = false
  vpn_cidr           = var.vpn_cidr

  # ============ Database Configuration ============
  db_name           = "lamp_test"
  db_username       = "lamp_test"
  db_password       = var.db_password
  db_instance_class = "db.t3.medium"
  multi_az          = false

  # Database module specific
  # backup_retention_period = 7
  # deletion_protection     = false
  # skip_final_snapshot     = true

  # ============ Compute Configuration ============
  instance_count = 2
  instance_type  = "t3.medium"
  key_name       = var.key_name
  php_version    = "8.1"

  # Compute module specific
  # min_size         = 1
  # max_size         = 3
  # desired_capacity = 2
  enable_https    = false
  certificate_arn = ""

  # ============ Storage Configuration ============
  enable_s3_versioning = true

  # ============ Backup Configuration ============
  backup_retention_days    = 7
  enable_continuous_backup = false
  backup_schedule          = "cron(0 3 * * ? *)"

  # Backup module specific
  # cold_storage_after_days = 30
  # delete_after_days       = 30

  # ============ Security Configuration ============
  # Security module specific
  # allowed_ssh_cidr_blocks = [var.vpc_cidr] # Allow from VPC only
  # enable_key_rotation     = true

  # ============ Development Configuration ============
  use_localstack = false

  # ============ Tags ============
  additional_tags = {
    CostCenter   = "LAMP-Testing"
    DataClass    = "Internal"
    Environment  = "Testing"
    BusinessUnit = "Development"
    Backup       = "true" # Required for backup module resource selection
  }
}
