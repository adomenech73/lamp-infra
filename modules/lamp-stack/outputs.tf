# modules/lamp-stack/outputs.tf - Outputs for root module
output "web_url" {
  description = "Web application URL"
  value       = "http://${module.compute.alb_dns_name}"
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

output "vpc_cidr_block" {
  description = "VPC CIDR block"
  value       = module.networking.vpc_cidr_block
}

output "availability_zones" {
  description = "List of availability zones used"
  value       = module.networking.availability_zones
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

output "kms_alias_name" {
  description = "KMS Key Alias Name"
  value       = module.security.kms_alias_name
}

output "alb_security_group_id" {
  description = "ALB Security Group ID"
  value       = module.security.alb_security_group_id
}

output "web_security_group_id" {
  description = "Web Security Group ID"
  value       = module.security.web_security_group_id
}

output "db_security_group_id" {
  description = "Database Security Group ID"
  value       = module.security.db_security_group_id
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

output "db_name" {
  description = "Database name"
  value       = module.database.db_name
}

output "db_username" {
  description = "Database master username"
  value       = module.database.db_username
  sensitive   = true
}

output "db_cluster_identifier" {
  description = "RDS cluster identifier"
  value       = module.database.db_cluster_identifier
}

output "db_instance_ids" {
  description = "List of RDS instance IDs"
  value       = module.database.db_instance_ids
}

output "db_subnet_group_name" {
  description = "Database subnet group name"
  value       = module.database.db_subnet_group_name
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

output "alb_arn" {
  description = "ALB ARN"
  value       = module.compute.alb_arn
}

output "target_group_arn" {
  description = "Target group ARN"
  value       = module.compute.target_group_arn
}

output "asg_name" {
  description = "Auto Scaling Group name"
  value       = module.compute.asg_name
}

output "asg_arn" {
  description = "Auto Scaling Group ARN"
  value       = module.compute.asg_arn
}

output "launch_template_id" {
  description = "Launch Template ID"
  value       = module.compute.launch_template_id
}

output "launch_template_arn" {
  description = "Launch Template ARN"
  value       = module.compute.launch_template_arn
}

output "launch_template_latest_version" {
  description = "Launch Template latest version"
  value       = module.compute.launch_template_latest_version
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

output "s3_bucket_regional_domain_name" {
  description = "S3 bucket regional domain name"
  value       = module.storage.bucket_regional_domain_name
}

output "s3_bucket_id" {
  description = "S3 bucket ID"
  value       = module.storage.bucket_id
}

output "versioning_status" {
  description = "S3 bucket versioning status"
  value       = module.storage.versioning_status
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
