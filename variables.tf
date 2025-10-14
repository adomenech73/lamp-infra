# Environment Configuration
variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "Backup retention days must be between 1 and 35."
  }
}

variable "enable_continuous_backup" {
  description = "Enable continuous backup for RDS"
  type        = bool
  default     = false
}

variable "backup_schedule" {
  description = "Backup schedule in cron format"
  type        = string
  default     = "cron(0 2 * * ? *)"
}

variable "environment" {
  description = "Environment name (prod/test)"
  type        = string
  validation {
    condition     = contains(["prod", "test"], var.environment)
    error_message = "Environment must be either 'prod' or 'test'."
  }
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

# Network Configuration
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

# Database Configuration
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

# Compute Configuration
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
  default     = "7.4"
  validation {
    condition     = contains(["7.4", "8.0", "8.1", "8.2"], var.php_version)
    error_message = "PHP version must be one of: 7.4, 8.0, 8.1, 8.2."
  }
}

# Storage Configuration
variable "enable_s3_versioning" {
  description = "Enable S3 bucket versioning"
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35
    error_message = "Backup retention days must be between 1 and 35."
  }
}

# Development Configuration
variable "use_localstack" {
  description = "Whether to use LocalStack for local development"
  type        = bool
  default     = false
}

variable "enable_vpn" {
  description = "Enable VPN access for management"
  type        = bool
  default     = false
}

variable "vpn_cidr" {
  description = "CIDR block for VPN access"
  type        = string
  default     = "10.0.0.0/16"
}

# Tags
variable "additional_tags" {
  description = "Additional tags to apply to all resources"
  type        = map(string)
  default     = {}
}

# SSL/TLS Configuration
variable "enable_https" {
  description = "Enable HTTPS on ALB"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = ""
}

# VPN Configuration
variable "enable_vpn" {
  description = "Enable VPN access for management"
  type        = bool
  default     = false
}

variable "vpn_cidr" {
  description = "CIDR block for VPN access"
  type        = string
  default     = "10.0.0.0/16"
}

# SSH Key Configuration
variable "key_name" {
  description = "SSH key pair name for EC2 instances"
  type        = string
  default     = ""
}
