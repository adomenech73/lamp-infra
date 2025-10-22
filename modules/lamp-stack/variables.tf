# modules/lamp-stack/variables.tf - Complete variables for root module

# ============ Environment Configuration ============
variable "environment" {
  description = "Environment name (prod/test)"
  type        = string
  validation {
    condition     = contains(["prod", "test", "local"], var.environment)
    error_message = "Environment must be either 'prod', 'test' or 'local'."
  }
}


variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}

# ============ Networking Configuration ============
variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway for private subnets"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Use single NAT Gateway for all AZs (cost optimization)"
  type        = bool
  default     = false
}

variable "enable_vpn_endpoint" {
  description = "Enable VPN endpoint for management"
  type        = bool
  default     = false
}

# ============ Security Configuration ============
variable "allowed_ssh_cidr_blocks" {
  description = "List of CIDR blocks allowed for SSH access"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "enable_key_rotation" {
  description = "Enable KMS key rotation"
  type        = bool
  default     = true
}

variable "enable_https" {
  description = "Enable HTTPS on ALB"
  type        = bool
  default     = false
}

# ============ Database Configuration ============
variable "db_name" {
  description = "Database name"
  type        = string
  default     = "lampdb"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "lampadmin"
  sensitive   = true
}

variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
  validation {
    condition     = length(var.db_password) >= 8
    error_message = "Database password must be at least 8 characters long."
  }
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.medium"
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment for RDS"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 35
    error_message = "Backup retention period must be between 1 and 35 days."
  }
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot when destroying"
  type        = bool
  default     = true
}

# ============ Compute Configuration ============
variable "instance_count" {
  description = "Number of EC2 instances in Auto Scaling Group"
  type        = number
  default     = 2
  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 10
    error_message = "Instance count must be between 1 and 10."
  }
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "SSH key pair name for EC2 instances"
  type        = string
  default     = ""
}

variable "php_version" {
  description = "PHP version to install"
  type        = string
  default     = "8.1"
  validation {
    condition     = contains(["7.4", "8.0", "8.1", "8.2"], var.php_version)
    error_message = "PHP version must be one of: 7.4, 8.0, 8.1, 8.2."
  }
}

variable "min_size" {
  description = "Minimum number of instances in ASG"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances in ASG"
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Desired number of instances in ASG"
  type        = number
  default     = 2
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = ""
}

# ============ Storage Configuration ============
variable "enable_s3_versioning" {
  description = "Enable S3 bucket versioning"
  type        = bool
  default     = true
}

# ============ Backup Configuration ============
variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "Backup retention days must be between 1 and 35."
  }
}

variable "backup_schedule" {
  description = "Backup schedule in cron format"
  type        = string
  default     = "cron(0 2 * * ? *)"
}

variable "enable_continuous_backup" {
  description = "Enable continuous backup for RDS"
  type        = bool
  default     = false
}

variable "cold_storage_after_days" {
  description = "Number of days before moving to cold storage"
  type        = number
  default     = 90
  validation {
    condition     = var.cold_storage_after_days >= 1 && var.cold_storage_after_days <= 180
    error_message = "Cold storage days must be between 1 and 180."
  }
}

variable "delete_after_days" {
  description = "Number of days before deleting backups"
  type        = number
  default     = 365
  validation {
    condition     = var.delete_after_days >= 1 && var.delete_after_days <= 3650
    error_message = "Delete after days must be between 1 and 3650."
  }
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# ============ Development Configuration ============
variable "use_localstack" {
  description = "Whether to use LocalStack for local development"
  type        = bool
  default     = false
}

# ============ VPN Configuration ============
variable "vpn_cidr" {
  description = "CIDR block for VPN access"
  type        = string
  default     = "10.0.0.0/16"
}
