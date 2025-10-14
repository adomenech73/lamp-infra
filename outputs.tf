# Backup Outputs
output "backup_vault_arn" {
  description = "Backup vault ARN"
  value       = module.backup.backup_vault_arn
}

output "backup_plan_arn" {
  description = "Backup plan ARN"
  value       = module.backup.backup_plan_arn
}

output "backup_role_arn" {
  description = "Backup IAM role ARN"
  value       = module.backup.backup_role_arn
}

output "backup_configuration_summary" {
  description = "Backup configuration summary"
  value = {
    vault_name     = module.backup.backup_vault_name
    plan_id        = module.backup.backup_plan_id
    retention_days = var.backup_retention_days
    schedule       = var.backup_schedule
  }
}

# Networking Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "List of public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "List of private subnet IDs"
  value       = module.networking.private_subnet_ids
}

# Security Outputs
output "kms_key_id" {
  description = "KMS Key ID for encryption"
  value       = module.security.kms_key_id
  sensitive   = true
}

output "kms_key_arn" {
  description = "KMS Key ARN for encryption"
  value       = module.security.kms_key_arn
}

# Database Outputs
output "db_endpoint" {
  description = "RDS cluster endpoint"
  value       = module.database.db_endpoint
  sensitive   = true
}

output "db_reader_endpoint" {
  description = "RDS cluster reader endpoint"
  value       = module.database.db_reader_endpoint
}

output "db_port" {
  description = "RDS cluster port"
  value       = module.database.db_port
}

# Compute Outputs
output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.compute.alb_dns_name
}

output "alb_zone_id" {
  description = "ALB zone ID"
  value       = module.compute.alb_zone_id
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.compute.asg_name
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = module.compute.launch_template_id
}

# Storage Outputs
output "s3_bucket_name" {
  description = "S3 bucket name for documents"
  value       = module.storage.bucket_name
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = module.storage.bucket_arn
}

output "s3_bucket_domain_name" {
  description = "S3 bucket domain name"
  value       = module.storage.bucket_domain_name
}

# Combined Outputs
output "web_url" {
  description = "Web application URL"
  value       = "http://${module.compute.alb_dns_name}"
}

output "database_connection_string" {
  description = "Database connection string (without password)"
  value       = "mysql://${module.database.db_username}@${module.database.db_endpoint}:${module.database.db_port}/${module.database.db_name}"
  sensitive   = true
}

output "environment_summary" {
  description = "Environment deployment summary"
  value = {
    environment    = var.environment
    region         = var.aws_region
    vpc_id         = module.networking.vpc_id
    alb_dns        = module.compute.alb_dns_name
    db_endpoint    = module.database.db_endpoint
    s3_bucket      = module.storage.bucket_name
    instance_count = var.instance_count
    multi_az       = var.multi_az
  }
}
