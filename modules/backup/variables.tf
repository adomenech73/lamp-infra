variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "use_localstack" {
  description = "Whether to use LocalStack for local development"
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption"
  type        = string
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "backup_retention_days" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 365
    error_message = "Backup retention days must be between 1 and 365."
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

variable "force_vault_destroy" {
  description = "Force destroy backup vault even if it contains recovery points"
  type        = bool
  default     = false
}

variable "backup_resources" {
  description = "List of resource ARNs to backup"
  type        = list(string)
  default = [
    "arn:aws:ec2:*:*:instance/*",
    "arn:aws:rds:*:*:cluster:*",
    "arn:aws:rds:*:*:db:*",
    "arn:aws:s3:::*-lamp-documents-*",
    "arn:aws:efs:*:*:file-system/*"
  ]
}

variable "selection_tags" {
  description = "Tags for backup selection"
  type        = map(string)
  default = {
    Backup = "true"
  }
}
