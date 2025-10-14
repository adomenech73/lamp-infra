output "backup_vault_arn" {
  description = "Backup vault ARN"
  value       = aws_backup_vault.main.arn
}

output "backup_vault_name" {
  description = "Backup vault name"
  value       = aws_backup_vault.main.name
}

output "backup_plan_arn" {
  description = "Backup plan ARN"
  value       = aws_backup_plan.main.arn
}

output "backup_plan_id" {
  description = "Backup plan ID"
  value       = aws_backup_plan.main.id
}

output "backup_role_arn" {
  description = "Backup IAM role ARN"
  value       = aws_iam_role.backup.arn
}

output "backup_role_name" {
  description = "Backup IAM role name"
  value       = aws_iam_role.backup.name
}

output "backup_selection_id" {
  description = "Backup selection ID"
  value       = aws_backup_selection.main.id
}

output "vault_lock_configuration" {
  description = "Vault lock configuration (only for prod)"
  value       = var.environment == "prod" ? aws_backup_vault_lock_configuration.main[0] : null
}
