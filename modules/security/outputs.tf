output "kms_key_id" {
  description = "KMS Key ID"
  value       = module.kms.key_id
}

output "kms_key_arn" {
  description = "KMS Key ARN"
  value       = module.kms.key_arn
}

output "kms_alias_name" {
  description = "KMS Key Alias Name"
  value       = module.kms.aliases["${var.environment}-lamp-key"]
}

output "kms_key_policy" {
  description = "KMS Key policy"
  value       = module.kms.key_policy
  sensitive   = true
}

output "alb_security_group_id" {
  description = "ALB Security Group ID"
  value       = module.security_groups.security_group_id
}

output "web_security_group_id" {
  description = "Web Security Group ID"
  value       = module.web_security_group.security_group_id
}

output "db_security_group_id" {
  description = "Database Security Group ID"
  value       = module.db_security_group.security_group_id
}

output "security_group_ids" {
  description = "Map of all security group IDs"
  value = {
    alb = module.security_groups.security_group_id
    web = module.web_security_group.security_group_id
    db  = module.db_security_group.security_group_id
  }
}

output "security_group_names" {
  description = "Map of all security group names"
  value = {
    alb = module.security_groups.security_group_name
    web = module.web_security_group.security_group_name
    db  = module.db_security_group.security_group_name
  }
}
