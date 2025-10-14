# ============ Environment Configuration ============
environment = "prod"
aws_region  = "us-east-1"

# ============ Networking Configuration ============
vpc_cidr           = "10.1.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
enable_vpn         = true
vpn_cidr           = "192.168.1.0/24"

# ============ Database Configuration ============
db_name                 = "lamp_prod"
db_username             = "lamp_admin"
db_instance_class       = "db.r5.large"
multi_az                = true
backup_retention_period = 35
deletion_protection     = true
skip_final_snapshot     = false

# ============ Compute Configuration ============
instance_count   = 3
instance_type    = "m5.large"
key_name         = "prod-lamp-key"
php_version      = "8.1"
min_size         = 2
max_size         = 6
desired_capacity = 3
enable_https     = true
certificate_arn  = "arn:aws:acm:us-east-1:123456789012:certificate/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

# ============ Storage Configuration ============
enable_s3_versioning = true

# ============ Backup Configuration ============
backup_retention_days    = 35
enable_continuous_backup = true
backup_schedule          = "cron(0 2 * * ? *)"
cold_storage_after_days  = 90
delete_after_days        = 365

# ============ Security Configuration ============
enable_key_rotation     = true
allowed_ssh_cidr_blocks = ["192.168.1.0/24"]

# ============ Development Configuration ============
use_localstack = false

# ============ Tags ============
additional_tags = {
  CostCenter   = "LAMP-Production"
  DataClass    = "Confidential"
  Compliance   = "PCI-DSS"
  BusinessUnit = "E-Commerce"
  Backup       = "true"
}
