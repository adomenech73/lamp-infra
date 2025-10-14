output "kms_key_id" {
  description = "KMS Key ID"
  value       = aws_kms_key.main.key_id
}

output "kms_key_arn" {
  description = "KMS Key ARN"
  value       = aws_kms_key.main.arn
}

output "kms_alias_name" {
  description = "KMS Key Alias Name"
  value       = aws_kms_alias.main.name
}

output "alb_security_group_id" {
  description = "ALB Security Group ID"
  value       = aws_security_group.alb.id
}

output "web_security_group_id" {
  description = "Web Security Group ID"
  value       = aws_security_group.web.id
}

output "db_security_group_id" {
  description = "Database Security Group ID"
  value       = aws_security_group.db.id
}

output "security_group_ids" {
  description = "Map of all security group IDs"
  value = {
    alb = aws_security_group.alb.id
    web = aws_security_group.web.id
    db  = aws_security_group.db.id
  }
}
