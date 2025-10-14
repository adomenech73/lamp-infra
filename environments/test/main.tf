module "lamp_stack" {
  source = "../.."

  # Environment Configuration
  environment = "test"
  aws_region  = "us-west-2"

  # Network Configuration
  vpc_cidr           = "10.2.0.0/16"
  availability_zones = ["us-west-2a", "us-west-2b"]

  # Database Configuration
  db_name               = "lamp_test"
  db_username           = "lamp_test"
  db_password           = var.db_password
  db_instance_class     = "db.t3.medium"
  multi_az              = false
  backup_retention_days = 7

  # Compute Configuration
  instance_count = 2
  instance_type  = "t3.medium"
  php_version    = "8.1"
  key_name       = var.key_name

  # Storage Configuration
  enable_s3_versioning = true

  # Security Configuration
  enable_https    = false
  certificate_arn = ""

  # VPN Configuration
  enable_vpn = false
  vpn_cidr   = "10.0.0.0/16"

  # Development Configuration
  use_localstack = false

  # Additional Tags
  additional_tags = {
    CostCenter   = "LAMP-Testing"
    DataClass    = "Internal"
    Environment  = "Testing"
    BusinessUnit = "Development"
  }
}
