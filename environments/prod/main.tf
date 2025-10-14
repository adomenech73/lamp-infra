module "lamp_stack" {
  source = "../.."

  # Environment Configuration
  environment = "prod"
  aws_region  = "us-east-1"

  # Network Configuration
  vpc_cidr           = "10.1.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]

  # Database Configuration
  db_name               = "lamp_prod"
  db_username           = "lamp_admin"
  db_password           = var.db_password
  db_instance_class     = "db.r5.large"
  multi_az              = true
  backup_retention_days = 35

  # Compute Configuration
  instance_count = 3
  instance_type  = "m5.large"
  php_version    = "8.1"
  key_name       = var.key_name

  # Storage Configuration
  enable_s3_versioning = true

  # Security Configuration
  enable_https    = true
  certificate_arn = var.certificate_arn

  # VPN Configuration
  enable_vpn = true
  vpn_cidr   = var.vpn_cidr

  # Development Configuration
  use_localstack = false

  # Additional Tags
  additional_tags = {
    CostCenter   = "LAMP-Production"
    DataClass    = "Confidential"
    Compliance   = "PCI-DSS"
    BusinessUnit = "E-Commerce"
  }
}
