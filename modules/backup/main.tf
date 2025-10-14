# IAM Role for AWS Backup
resource "aws_iam_role" "backup" {
  name = "${var.environment}-aws-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
      }
    ]
  })

  tags = var.common_tags
}

# IAM Role Policy for AWS Backup
resource "aws_iam_role_policy_attachment" "backup" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
  role       = aws_iam_role.backup.name
}

# IAM Role Policy for AWS Backup Restore
resource "aws_iam_role_policy_attachment" "restore" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
  role       = aws_iam_role.backup.name
}

# Additional policy for S3 backup permissions
resource "aws_iam_role_policy" "s3_backup" {
  name = "${var.environment}-s3-backup-policy"
  role = aws_iam_role.backup.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:ListBucket",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = [
          "arn:aws:s3:::*-lamp-documents-*",
          "arn:aws:s3:::*-lamp-documents-*/*"
        ]
      }
    ]
  })
}

# Backup Vault
resource "aws_backup_vault" "main" {
  name          = "${var.environment}-backup-vault"
  kms_key_arn   = var.kms_key_arn
  force_destroy = var.environment == "prod" ? false : true

  tags = var.common_tags
}

# Backup Plan
resource "aws_backup_plan" "main" {
  name = "${var.environment}-backup-plan"

  rule {
    rule_name         = "daily-backup"
    target_vault_name = aws_backup_vault.main.name
    schedule          = var.backup_schedule

    lifecycle {
      delete_after       = var.backup_retention_days
      cold_storage_after = var.cold_storage_after_days
    }

    recovery_point_tags = var.common_tags

    # Enable continuous backup for RDS if specified
    dynamic "enable_continuous_backup" {
      for_each = var.enable_continuous_backup ? [1] : []
      content {
        enabled = true
      }
    }
  }

  # Additional rule for monthly backups in production
  dynamic "rule" {
    for_each = var.environment == "prod" ? [1] : []
    content {
      rule_name         = "monthly-backup"
      target_vault_name = aws_backup_vault.main.name
      schedule          = "cron(0 1 1 * ? *)" # First day of every month at 1 AM

      lifecycle {
        delete_after = var.delete_after_days
      }

      recovery_point_tags = merge(var.common_tags, {
        BackupType = "Monthly"
      })
    }
  }

  tags = var.common_tags
}

# Backup Selection
resource "aws_backup_selection" "main" {
  name         = "${var.environment}-backup-selection"
  iam_role_arn = aws_iam_role.backup.arn
  plan_id      = aws_backup_plan.main.id

  resources = [
    "arn:aws:ec2:${var.region}:*:instance/*",
    "arn:aws:rds:${var.region}:*:cluster:*",
    "arn:aws:rds:${var.region}:*:db:*",
    "arn:aws:s3:::*-lamp-documents-*",
    "arn:aws:efs:${var.region}:*:file-system/*"
  ]

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "true"
  }

  # Additional selection by resource type
  dynamic "condition" {
    for_each = var.environment == "prod" ? [1] : []
    content {
      string_equals {
        key   = "aws:ResourceType"
        value = "AWS::RDS::DBCluster"
      }
    }
  }
}

# Vault Lock Configuration for production (optional)
resource "aws_backup_vault_lock_configuration" "main" {
  count = var.environment == "prod" ? 1 : 0

  backup_vault_name   = aws_backup_vault.main.name
  min_retention_days  = 7
  max_retention_days  = 365
  changeable_for_days = 3
}
